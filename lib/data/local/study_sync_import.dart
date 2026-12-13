part of 'study_database.dart';

typedef StudyCloudSnapshot = Map<String, Map<String, Map<String, dynamic>>>;

extension StudyCloudImport on StudyDatabase {
  /// The caller supplies complete server results for all collections.
  Future<void> applyCloudSnapshot(
    StudyCloudSnapshot snapshot, {
    required bool Function() isCurrentAccount,
  }) async {
    if (!_tracksChanges || !studySyncCollections.every(snapshot.containsKey)) {
      throw StateError(
        'A scoped database and complete server snapshot are required.',
      );
    }
    await transaction(() async {
      if (!isCurrentAccount()) return;
      final pending = {
        for (final row in await select(syncChanges).get())
          (row.collection, row.documentId),
      };
      final tables = {
        for (final table in allTables) table.actualTableName: table,
      };
      final touched = <TableInfo>{};
      await customStatement('INSERT INTO sync_import_guard (id) VALUES (1)');

      for (final entry in _syncEntities.entries) {
        final collection = entry.key;
        final (tableName, fieldNames) = entry.value;
        final table = tables[tableName]!;
        for (final document in snapshot[collection]!.entries) {
          if (pending.contains((collection, document.key))) continue;
          final changed = await _importDocument(
            table,
            collection,
            fieldNames,
            document.key,
            document.value,
          );
          if (changed) touched.add(table);
        }
      }

      // Process child deletions first. A parent used by a pending local
      // child stays available until the next reconciliation.
      for (final entry in _syncEntities.entries.toList().reversed) {
        final collection = entry.key;
        final table = tables[entry.value.$1]!;
        final tableName = table.actualTableName;
        final existing = await customSelect(
          'SELECT CAST(id AS TEXT) AS document_id FROM $tableName',
        ).get();
        final protectChildren = switch (collection) {
          'subjects' =>
            'AND NOT EXISTS (SELECT 1 FROM local_notes WHERE subject_id = $tableName.id)',
          'quizzes' =>
            'AND NOT EXISTS (SELECT 1 FROM local_quiz_attempts WHERE quiz_id = $tableName.id)',
          _ => '',
        };
        for (final row in existing) {
          final id = row.read<String>('document_id');
          if (snapshot[collection]!.containsKey(id) ||
              pending.contains((collection, id))) {
            continue;
          }
          final changed = await customUpdate(
            'DELETE FROM $tableName WHERE id = ? $protectChildren',
            variables: [Variable(id)],
          );
          if (changed > 0) touched.add(table);
        }
      }
      if (!isCurrentAccount()) {
        throw StateError('Account changed during download.');
      }
      await customStatement('DELETE FROM sync_import_guard WHERE id = 1');
      markTablesUpdated(touched);
    });
  }

  Future<bool> _importDocument(
    TableInfo table,
    String collection,
    List<String> fields,
    String id,
    Map<String, dynamic> data,
  ) async {
    if (collection == 'profiles' && id != '1') return false;
    if (collection == 'quizzes' && !_validQuestions(data['questions_json'])) {
      return false;
    }
    if (collection == 'quizAttempts' && !_validAnswers(data['answers_json'])) {
      return false;
    }

    final names = [
      'id',
      ...fields,
      if (collection == 'notes') ...[
        'is_synced',
        'cloud_version',
        'conflict_of',
      ],
    ];
    final values = {
      ...data,
      'id': collection == 'profiles' ? 1 : id,
      if (collection == 'notes') ...{
        'is_synced': true,
        'cloud_version': noteCloudVersion(data),
        'conflict_of': data['conflict_of'] is String
            ? data['conflict_of']
            : null,
      },
    };
    final columns = {for (final column in table.$columns) column.$name: column};
    final variables = <Variable>[];
    for (final name in names) {
      final value = values[name];
      final column = columns[name]!;
      if (value == null && !column.$nullable) return false;
      final variable = switch (column.type) {
        DriftSqlType.string when value == null || value is String =>
          Variable<String>(value as String?),
        DriftSqlType.int when value is int => Variable<int>(value),
        DriftSqlType.double when value is num && value.isFinite =>
          Variable<double>(value.toDouble()),
        DriftSqlType.bool when value is bool => Variable<bool>(value),
        DriftSqlType.dateTime when value == null => const Variable<int>(null),
        DriftSqlType.dateTime when value is int => Variable<int>(value),
        DriftSqlType.dateTime when value is String => Variable<int>(
          DateTime.tryParse(value)?.millisecondsSinceEpoch == null
              ? null
              : DateTime.parse(value).millisecondsSinceEpoch ~/ 1000,
        ),
        _ => null,
      };
      if (variable == null) return false;
      variables.add(variable);
    }

    final tableName = table.actualTableName;
    final params = List.filled(names.length, '?').join(', ');
    final updatedNames = names.skip(1);
    final assignments = updatedNames
        .map((name) => '$name = excluded.$name')
        .join(', ');
    final differences = updatedNames
        .map((name) => '$tableName.$name IS NOT excluded.$name')
        .join(' OR ');
    final reference = switch (collection) {
      'notes' => ('local_subjects', 'subject_id'),
      'quizAttempts' => ('local_quizzes', 'quiz_id'),
      _ => null,
    };
    var condition = '1';
    if (reference != null) {
      final (parentTable, field) = reference;
      condition = 'EXISTS (SELECT 1 FROM $parentTable WHERE id = ?)';
      variables.add(Variable<String>(values[field] as String));
    }
    final changed = await customUpdate('''
      INSERT INTO $tableName (${names.join(', ')})
      SELECT $params WHERE $condition
      ON CONFLICT (id) DO UPDATE SET $assignments WHERE $differences
    ''', variables: variables);
    return changed > 0;
  }
}

bool _validQuestions(Object? payload) {
  if (payload is! String) return false;
  try {
    final rows = jsonDecode(payload);
    return rows is List &&
        rows.isNotEmpty &&
        rows.every((row) {
          if (row is! Map) return false;
          final options = row['options'];
          final correct = row['correctIndex'];
          return row['id'] is String &&
              row['text'] is String &&
              row['explanation'] is String &&
              options is List &&
              options.every((option) => option is String) &&
              correct is int &&
              correct >= 0 &&
              correct < options.length;
        });
  } on FormatException {
    return false;
  }
}

bool _validAnswers(Object? payload) {
  if (payload is! String) return false;
  try {
    final answers = jsonDecode(payload);
    return answers is List &&
        answers.every((answer) => answer == null || answer is int);
  } on FormatException {
    return false;
  }
}
