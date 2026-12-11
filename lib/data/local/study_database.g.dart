// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'study_database.dart';

// ignore_for_file: type=lint
class $LocalSubjectsTable extends LocalSubjects
    with TableInfo<$LocalSubjectsTable, LocalSubject> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalSubjectsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _progressTextMeta = const VerificationMeta(
    'progressText',
  );
  @override
  late final GeneratedColumn<String> progressText = GeneratedColumn<String>(
    'progress_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _masteryMeta = const VerificationMeta(
    'mastery',
  );
  @override
  late final GeneratedColumn<double> mastery = GeneratedColumn<double>(
    'mastery',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    description,
    progressText,
    mastery,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_subjects';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalSubject> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('progress_text')) {
      context.handle(
        _progressTextMeta,
        progressText.isAcceptableOrUnknown(
          data['progress_text']!,
          _progressTextMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_progressTextMeta);
    }
    if (data.containsKey('mastery')) {
      context.handle(
        _masteryMeta,
        mastery.isAcceptableOrUnknown(data['mastery']!, _masteryMeta),
      );
    } else if (isInserting) {
      context.missing(_masteryMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalSubject map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalSubject(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      progressText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}progress_text'],
      )!,
      mastery: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}mastery'],
      )!,
    );
  }

  @override
  $LocalSubjectsTable createAlias(String alias) {
    return $LocalSubjectsTable(attachedDatabase, alias);
  }
}

class LocalSubject extends DataClass implements Insertable<LocalSubject> {
  final String id;
  final String name;
  final String description;
  final String progressText;
  final double mastery;
  const LocalSubject({
    required this.id,
    required this.name,
    required this.description,
    required this.progressText,
    required this.mastery,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['description'] = Variable<String>(description);
    map['progress_text'] = Variable<String>(progressText);
    map['mastery'] = Variable<double>(mastery);
    return map;
  }

  LocalSubjectsCompanion toCompanion(bool nullToAbsent) {
    return LocalSubjectsCompanion(
      id: Value(id),
      name: Value(name),
      description: Value(description),
      progressText: Value(progressText),
      mastery: Value(mastery),
    );
  }

  factory LocalSubject.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalSubject(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String>(json['description']),
      progressText: serializer.fromJson<String>(json['progressText']),
      mastery: serializer.fromJson<double>(json['mastery']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String>(description),
      'progressText': serializer.toJson<String>(progressText),
      'mastery': serializer.toJson<double>(mastery),
    };
  }

  LocalSubject copyWith({
    String? id,
    String? name,
    String? description,
    String? progressText,
    double? mastery,
  }) => LocalSubject(
    id: id ?? this.id,
    name: name ?? this.name,
    description: description ?? this.description,
    progressText: progressText ?? this.progressText,
    mastery: mastery ?? this.mastery,
  );
  LocalSubject copyWithCompanion(LocalSubjectsCompanion data) {
    return LocalSubject(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      progressText: data.progressText.present
          ? data.progressText.value
          : this.progressText,
      mastery: data.mastery.present ? data.mastery.value : this.mastery,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalSubject(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('progressText: $progressText, ')
          ..write('mastery: $mastery')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, description, progressText, mastery);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalSubject &&
          other.id == this.id &&
          other.name == this.name &&
          other.description == this.description &&
          other.progressText == this.progressText &&
          other.mastery == this.mastery);
}

class LocalSubjectsCompanion extends UpdateCompanion<LocalSubject> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> description;
  final Value<String> progressText;
  final Value<double> mastery;
  final Value<int> rowid;
  const LocalSubjectsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.progressText = const Value.absent(),
    this.mastery = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalSubjectsCompanion.insert({
    required String id,
    required String name,
    required String description,
    required String progressText,
    required double mastery,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       description = Value(description),
       progressText = Value(progressText),
       mastery = Value(mastery);
  static Insertable<LocalSubject> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? progressText,
    Expression<double>? mastery,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (progressText != null) 'progress_text': progressText,
      if (mastery != null) 'mastery': mastery,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalSubjectsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? description,
    Value<String>? progressText,
    Value<double>? mastery,
    Value<int>? rowid,
  }) {
    return LocalSubjectsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      progressText: progressText ?? this.progressText,
      mastery: mastery ?? this.mastery,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (progressText.present) {
      map['progress_text'] = Variable<String>(progressText.value);
    }
    if (mastery.present) {
      map['mastery'] = Variable<double>(mastery.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalSubjectsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('progressText: $progressText, ')
          ..write('mastery: $mastery, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalNotesTable extends LocalNotes
    with TableInfo<$LocalNotesTable, LocalNote> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalNotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subjectIdMeta = const VerificationMeta(
    'subjectId',
  );
  @override
  late final GeneratedColumn<String> subjectId = GeneratedColumn<String>(
    'subject_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES local_subjects (id)',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _keyTakeawayMeta = const VerificationMeta(
    'keyTakeaway',
  );
  @override
  late final GeneratedColumn<String> keyTakeaway = GeneratedColumn<String>(
    'key_takeaway',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMicrosMeta = const VerificationMeta(
    'updatedAtMicros',
  );
  @override
  late final GeneratedColumn<int> updatedAtMicros = GeneratedColumn<int>(
    'updated_at_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isSyncedMeta = const VerificationMeta(
    'isSynced',
  );
  @override
  late final GeneratedColumn<bool> isSynced = GeneratedColumn<bool>(
    'is_synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _cloudVersionMeta = const VerificationMeta(
    'cloudVersion',
  );
  @override
  late final GeneratedColumn<String> cloudVersion = GeneratedColumn<String>(
    'cloud_version',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _conflictOfMeta = const VerificationMeta(
    'conflictOf',
  );
  @override
  late final GeneratedColumn<String> conflictOf = GeneratedColumn<String>(
    'conflict_of',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    subjectId,
    title,
    content,
    keyTakeaway,
    updatedAtMicros,
    isSynced,
    cloudVersion,
    conflictOf,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_notes';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalNote> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('subject_id')) {
      context.handle(
        _subjectIdMeta,
        subjectId.isAcceptableOrUnknown(data['subject_id']!, _subjectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_subjectIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('key_takeaway')) {
      context.handle(
        _keyTakeawayMeta,
        keyTakeaway.isAcceptableOrUnknown(
          data['key_takeaway']!,
          _keyTakeawayMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_keyTakeawayMeta);
    }
    if (data.containsKey('updated_at_micros')) {
      context.handle(
        _updatedAtMicrosMeta,
        updatedAtMicros.isAcceptableOrUnknown(
          data['updated_at_micros']!,
          _updatedAtMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMicrosMeta);
    }
    if (data.containsKey('is_synced')) {
      context.handle(
        _isSyncedMeta,
        isSynced.isAcceptableOrUnknown(data['is_synced']!, _isSyncedMeta),
      );
    }
    if (data.containsKey('cloud_version')) {
      context.handle(
        _cloudVersionMeta,
        cloudVersion.isAcceptableOrUnknown(
          data['cloud_version']!,
          _cloudVersionMeta,
        ),
      );
    }
    if (data.containsKey('conflict_of')) {
      context.handle(
        _conflictOfMeta,
        conflictOf.isAcceptableOrUnknown(data['conflict_of']!, _conflictOfMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalNote map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalNote(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      subjectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subject_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      keyTakeaway: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key_takeaway'],
      )!,
      updatedAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_micros'],
      )!,
      isSynced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_synced'],
      )!,
      cloudVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cloud_version'],
      ),
      conflictOf: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conflict_of'],
      ),
    );
  }

  @override
  $LocalNotesTable createAlias(String alias) {
    return $LocalNotesTable(attachedDatabase, alias);
  }
}

class LocalNote extends DataClass implements Insertable<LocalNote> {
  final String id;
  final String subjectId;
  final String title;
  final String content;
  final String keyTakeaway;
  final int updatedAtMicros;
  final bool isSynced;
  final String? cloudVersion;
  final String? conflictOf;
  const LocalNote({
    required this.id,
    required this.subjectId,
    required this.title,
    required this.content,
    required this.keyTakeaway,
    required this.updatedAtMicros,
    required this.isSynced,
    this.cloudVersion,
    this.conflictOf,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['subject_id'] = Variable<String>(subjectId);
    map['title'] = Variable<String>(title);
    map['content'] = Variable<String>(content);
    map['key_takeaway'] = Variable<String>(keyTakeaway);
    map['updated_at_micros'] = Variable<int>(updatedAtMicros);
    map['is_synced'] = Variable<bool>(isSynced);
    if (!nullToAbsent || cloudVersion != null) {
      map['cloud_version'] = Variable<String>(cloudVersion);
    }
    if (!nullToAbsent || conflictOf != null) {
      map['conflict_of'] = Variable<String>(conflictOf);
    }
    return map;
  }

  LocalNotesCompanion toCompanion(bool nullToAbsent) {
    return LocalNotesCompanion(
      id: Value(id),
      subjectId: Value(subjectId),
      title: Value(title),
      content: Value(content),
      keyTakeaway: Value(keyTakeaway),
      updatedAtMicros: Value(updatedAtMicros),
      isSynced: Value(isSynced),
      cloudVersion: cloudVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(cloudVersion),
      conflictOf: conflictOf == null && nullToAbsent
          ? const Value.absent()
          : Value(conflictOf),
    );
  }

  factory LocalNote.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalNote(
      id: serializer.fromJson<String>(json['id']),
      subjectId: serializer.fromJson<String>(json['subjectId']),
      title: serializer.fromJson<String>(json['title']),
      content: serializer.fromJson<String>(json['content']),
      keyTakeaway: serializer.fromJson<String>(json['keyTakeaway']),
      updatedAtMicros: serializer.fromJson<int>(json['updatedAtMicros']),
      isSynced: serializer.fromJson<bool>(json['isSynced']),
      cloudVersion: serializer.fromJson<String?>(json['cloudVersion']),
      conflictOf: serializer.fromJson<String?>(json['conflictOf']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'subjectId': serializer.toJson<String>(subjectId),
      'title': serializer.toJson<String>(title),
      'content': serializer.toJson<String>(content),
      'keyTakeaway': serializer.toJson<String>(keyTakeaway),
      'updatedAtMicros': serializer.toJson<int>(updatedAtMicros),
      'isSynced': serializer.toJson<bool>(isSynced),
      'cloudVersion': serializer.toJson<String?>(cloudVersion),
      'conflictOf': serializer.toJson<String?>(conflictOf),
    };
  }

  LocalNote copyWith({
    String? id,
    String? subjectId,
    String? title,
    String? content,
    String? keyTakeaway,
    int? updatedAtMicros,
    bool? isSynced,
    Value<String?> cloudVersion = const Value.absent(),
    Value<String?> conflictOf = const Value.absent(),
  }) => LocalNote(
    id: id ?? this.id,
    subjectId: subjectId ?? this.subjectId,
    title: title ?? this.title,
    content: content ?? this.content,
    keyTakeaway: keyTakeaway ?? this.keyTakeaway,
    updatedAtMicros: updatedAtMicros ?? this.updatedAtMicros,
    isSynced: isSynced ?? this.isSynced,
    cloudVersion: cloudVersion.present ? cloudVersion.value : this.cloudVersion,
    conflictOf: conflictOf.present ? conflictOf.value : this.conflictOf,
  );
  LocalNote copyWithCompanion(LocalNotesCompanion data) {
    return LocalNote(
      id: data.id.present ? data.id.value : this.id,
      subjectId: data.subjectId.present ? data.subjectId.value : this.subjectId,
      title: data.title.present ? data.title.value : this.title,
      content: data.content.present ? data.content.value : this.content,
      keyTakeaway: data.keyTakeaway.present
          ? data.keyTakeaway.value
          : this.keyTakeaway,
      updatedAtMicros: data.updatedAtMicros.present
          ? data.updatedAtMicros.value
          : this.updatedAtMicros,
      isSynced: data.isSynced.present ? data.isSynced.value : this.isSynced,
      cloudVersion: data.cloudVersion.present
          ? data.cloudVersion.value
          : this.cloudVersion,
      conflictOf: data.conflictOf.present
          ? data.conflictOf.value
          : this.conflictOf,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalNote(')
          ..write('id: $id, ')
          ..write('subjectId: $subjectId, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('keyTakeaway: $keyTakeaway, ')
          ..write('updatedAtMicros: $updatedAtMicros, ')
          ..write('isSynced: $isSynced, ')
          ..write('cloudVersion: $cloudVersion, ')
          ..write('conflictOf: $conflictOf')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    subjectId,
    title,
    content,
    keyTakeaway,
    updatedAtMicros,
    isSynced,
    cloudVersion,
    conflictOf,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalNote &&
          other.id == this.id &&
          other.subjectId == this.subjectId &&
          other.title == this.title &&
          other.content == this.content &&
          other.keyTakeaway == this.keyTakeaway &&
          other.updatedAtMicros == this.updatedAtMicros &&
          other.isSynced == this.isSynced &&
          other.cloudVersion == this.cloudVersion &&
          other.conflictOf == this.conflictOf);
}

class LocalNotesCompanion extends UpdateCompanion<LocalNote> {
  final Value<String> id;
  final Value<String> subjectId;
  final Value<String> title;
  final Value<String> content;
  final Value<String> keyTakeaway;
  final Value<int> updatedAtMicros;
  final Value<bool> isSynced;
  final Value<String?> cloudVersion;
  final Value<String?> conflictOf;
  final Value<int> rowid;
  const LocalNotesCompanion({
    this.id = const Value.absent(),
    this.subjectId = const Value.absent(),
    this.title = const Value.absent(),
    this.content = const Value.absent(),
    this.keyTakeaway = const Value.absent(),
    this.updatedAtMicros = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.cloudVersion = const Value.absent(),
    this.conflictOf = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalNotesCompanion.insert({
    required String id,
    required String subjectId,
    required String title,
    required String content,
    required String keyTakeaway,
    required int updatedAtMicros,
    this.isSynced = const Value.absent(),
    this.cloudVersion = const Value.absent(),
    this.conflictOf = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       subjectId = Value(subjectId),
       title = Value(title),
       content = Value(content),
       keyTakeaway = Value(keyTakeaway),
       updatedAtMicros = Value(updatedAtMicros);
  static Insertable<LocalNote> custom({
    Expression<String>? id,
    Expression<String>? subjectId,
    Expression<String>? title,
    Expression<String>? content,
    Expression<String>? keyTakeaway,
    Expression<int>? updatedAtMicros,
    Expression<bool>? isSynced,
    Expression<String>? cloudVersion,
    Expression<String>? conflictOf,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (subjectId != null) 'subject_id': subjectId,
      if (title != null) 'title': title,
      if (content != null) 'content': content,
      if (keyTakeaway != null) 'key_takeaway': keyTakeaway,
      if (updatedAtMicros != null) 'updated_at_micros': updatedAtMicros,
      if (isSynced != null) 'is_synced': isSynced,
      if (cloudVersion != null) 'cloud_version': cloudVersion,
      if (conflictOf != null) 'conflict_of': conflictOf,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalNotesCompanion copyWith({
    Value<String>? id,
    Value<String>? subjectId,
    Value<String>? title,
    Value<String>? content,
    Value<String>? keyTakeaway,
    Value<int>? updatedAtMicros,
    Value<bool>? isSynced,
    Value<String?>? cloudVersion,
    Value<String?>? conflictOf,
    Value<int>? rowid,
  }) {
    return LocalNotesCompanion(
      id: id ?? this.id,
      subjectId: subjectId ?? this.subjectId,
      title: title ?? this.title,
      content: content ?? this.content,
      keyTakeaway: keyTakeaway ?? this.keyTakeaway,
      updatedAtMicros: updatedAtMicros ?? this.updatedAtMicros,
      isSynced: isSynced ?? this.isSynced,
      cloudVersion: cloudVersion ?? this.cloudVersion,
      conflictOf: conflictOf ?? this.conflictOf,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (subjectId.present) {
      map['subject_id'] = Variable<String>(subjectId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (keyTakeaway.present) {
      map['key_takeaway'] = Variable<String>(keyTakeaway.value);
    }
    if (updatedAtMicros.present) {
      map['updated_at_micros'] = Variable<int>(updatedAtMicros.value);
    }
    if (isSynced.present) {
      map['is_synced'] = Variable<bool>(isSynced.value);
    }
    if (cloudVersion.present) {
      map['cloud_version'] = Variable<String>(cloudVersion.value);
    }
    if (conflictOf.present) {
      map['conflict_of'] = Variable<String>(conflictOf.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalNotesCompanion(')
          ..write('id: $id, ')
          ..write('subjectId: $subjectId, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('keyTakeaway: $keyTakeaway, ')
          ..write('updatedAtMicros: $updatedAtMicros, ')
          ..write('isSynced: $isSynced, ')
          ..write('cloudVersion: $cloudVersion, ')
          ..write('conflictOf: $conflictOf, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalQuizzesTable extends LocalQuizzes
    with TableInfo<$LocalQuizzesTable, LocalQuiz> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalQuizzesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subjectNameMeta = const VerificationMeta(
    'subjectName',
  );
  @override
  late final GeneratedColumn<String> subjectName = GeneratedColumn<String>(
    'subject_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subjectIdMeta = const VerificationMeta(
    'subjectId',
  );
  @override
  late final GeneratedColumn<String> subjectId = GeneratedColumn<String>(
    'subject_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _difficultyMeta = const VerificationMeta(
    'difficulty',
  );
  @override
  late final GeneratedColumn<String> difficulty = GeneratedColumn<String>(
    'difficulty',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _questionsJsonMeta = const VerificationMeta(
    'questionsJson',
  );
  @override
  late final GeneratedColumn<String> questionsJson = GeneratedColumn<String>(
    'questions_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMicrosMeta = const VerificationMeta(
    'createdAtMicros',
  );
  @override
  late final GeneratedColumn<int> createdAtMicros = GeneratedColumn<int>(
    'created_at_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    subjectName,
    subjectId,
    difficulty,
    questionsJson,
    createdAtMicros,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_quizzes';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalQuiz> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('subject_name')) {
      context.handle(
        _subjectNameMeta,
        subjectName.isAcceptableOrUnknown(
          data['subject_name']!,
          _subjectNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_subjectNameMeta);
    }
    if (data.containsKey('subject_id')) {
      context.handle(
        _subjectIdMeta,
        subjectId.isAcceptableOrUnknown(data['subject_id']!, _subjectIdMeta),
      );
    }
    if (data.containsKey('difficulty')) {
      context.handle(
        _difficultyMeta,
        difficulty.isAcceptableOrUnknown(data['difficulty']!, _difficultyMeta),
      );
    } else if (isInserting) {
      context.missing(_difficultyMeta);
    }
    if (data.containsKey('questions_json')) {
      context.handle(
        _questionsJsonMeta,
        questionsJson.isAcceptableOrUnknown(
          data['questions_json']!,
          _questionsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_questionsJsonMeta);
    }
    if (data.containsKey('created_at_micros')) {
      context.handle(
        _createdAtMicrosMeta,
        createdAtMicros.isAcceptableOrUnknown(
          data['created_at_micros']!,
          _createdAtMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMicrosMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalQuiz map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalQuiz(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      subjectName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subject_name'],
      )!,
      subjectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subject_id'],
      ),
      difficulty: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}difficulty'],
      )!,
      questionsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}questions_json'],
      )!,
      createdAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_micros'],
      )!,
    );
  }

  @override
  $LocalQuizzesTable createAlias(String alias) {
    return $LocalQuizzesTable(attachedDatabase, alias);
  }
}

class LocalQuiz extends DataClass implements Insertable<LocalQuiz> {
  final String id;
  final String title;
  final String subjectName;
  final String? subjectId;
  final String difficulty;
  final String questionsJson;
  final int createdAtMicros;
  const LocalQuiz({
    required this.id,
    required this.title,
    required this.subjectName,
    this.subjectId,
    required this.difficulty,
    required this.questionsJson,
    required this.createdAtMicros,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['subject_name'] = Variable<String>(subjectName);
    if (!nullToAbsent || subjectId != null) {
      map['subject_id'] = Variable<String>(subjectId);
    }
    map['difficulty'] = Variable<String>(difficulty);
    map['questions_json'] = Variable<String>(questionsJson);
    map['created_at_micros'] = Variable<int>(createdAtMicros);
    return map;
  }

  LocalQuizzesCompanion toCompanion(bool nullToAbsent) {
    return LocalQuizzesCompanion(
      id: Value(id),
      title: Value(title),
      subjectName: Value(subjectName),
      subjectId: subjectId == null && nullToAbsent
          ? const Value.absent()
          : Value(subjectId),
      difficulty: Value(difficulty),
      questionsJson: Value(questionsJson),
      createdAtMicros: Value(createdAtMicros),
    );
  }

  factory LocalQuiz.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalQuiz(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      subjectName: serializer.fromJson<String>(json['subjectName']),
      subjectId: serializer.fromJson<String?>(json['subjectId']),
      difficulty: serializer.fromJson<String>(json['difficulty']),
      questionsJson: serializer.fromJson<String>(json['questionsJson']),
      createdAtMicros: serializer.fromJson<int>(json['createdAtMicros']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'subjectName': serializer.toJson<String>(subjectName),
      'subjectId': serializer.toJson<String?>(subjectId),
      'difficulty': serializer.toJson<String>(difficulty),
      'questionsJson': serializer.toJson<String>(questionsJson),
      'createdAtMicros': serializer.toJson<int>(createdAtMicros),
    };
  }

  LocalQuiz copyWith({
    String? id,
    String? title,
    String? subjectName,
    Value<String?> subjectId = const Value.absent(),
    String? difficulty,
    String? questionsJson,
    int? createdAtMicros,
  }) => LocalQuiz(
    id: id ?? this.id,
    title: title ?? this.title,
    subjectName: subjectName ?? this.subjectName,
    subjectId: subjectId.present ? subjectId.value : this.subjectId,
    difficulty: difficulty ?? this.difficulty,
    questionsJson: questionsJson ?? this.questionsJson,
    createdAtMicros: createdAtMicros ?? this.createdAtMicros,
  );
  LocalQuiz copyWithCompanion(LocalQuizzesCompanion data) {
    return LocalQuiz(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      subjectName: data.subjectName.present
          ? data.subjectName.value
          : this.subjectName,
      subjectId: data.subjectId.present ? data.subjectId.value : this.subjectId,
      difficulty: data.difficulty.present
          ? data.difficulty.value
          : this.difficulty,
      questionsJson: data.questionsJson.present
          ? data.questionsJson.value
          : this.questionsJson,
      createdAtMicros: data.createdAtMicros.present
          ? data.createdAtMicros.value
          : this.createdAtMicros,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalQuiz(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('subjectName: $subjectName, ')
          ..write('subjectId: $subjectId, ')
          ..write('difficulty: $difficulty, ')
          ..write('questionsJson: $questionsJson, ')
          ..write('createdAtMicros: $createdAtMicros')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    subjectName,
    subjectId,
    difficulty,
    questionsJson,
    createdAtMicros,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalQuiz &&
          other.id == this.id &&
          other.title == this.title &&
          other.subjectName == this.subjectName &&
          other.subjectId == this.subjectId &&
          other.difficulty == this.difficulty &&
          other.questionsJson == this.questionsJson &&
          other.createdAtMicros == this.createdAtMicros);
}

class LocalQuizzesCompanion extends UpdateCompanion<LocalQuiz> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> subjectName;
  final Value<String?> subjectId;
  final Value<String> difficulty;
  final Value<String> questionsJson;
  final Value<int> createdAtMicros;
  final Value<int> rowid;
  const LocalQuizzesCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.subjectName = const Value.absent(),
    this.subjectId = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.questionsJson = const Value.absent(),
    this.createdAtMicros = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalQuizzesCompanion.insert({
    required String id,
    required String title,
    required String subjectName,
    this.subjectId = const Value.absent(),
    required String difficulty,
    required String questionsJson,
    required int createdAtMicros,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       subjectName = Value(subjectName),
       difficulty = Value(difficulty),
       questionsJson = Value(questionsJson),
       createdAtMicros = Value(createdAtMicros);
  static Insertable<LocalQuiz> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? subjectName,
    Expression<String>? subjectId,
    Expression<String>? difficulty,
    Expression<String>? questionsJson,
    Expression<int>? createdAtMicros,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (subjectName != null) 'subject_name': subjectName,
      if (subjectId != null) 'subject_id': subjectId,
      if (difficulty != null) 'difficulty': difficulty,
      if (questionsJson != null) 'questions_json': questionsJson,
      if (createdAtMicros != null) 'created_at_micros': createdAtMicros,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalQuizzesCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? subjectName,
    Value<String?>? subjectId,
    Value<String>? difficulty,
    Value<String>? questionsJson,
    Value<int>? createdAtMicros,
    Value<int>? rowid,
  }) {
    return LocalQuizzesCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      subjectName: subjectName ?? this.subjectName,
      subjectId: subjectId ?? this.subjectId,
      difficulty: difficulty ?? this.difficulty,
      questionsJson: questionsJson ?? this.questionsJson,
      createdAtMicros: createdAtMicros ?? this.createdAtMicros,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (subjectName.present) {
      map['subject_name'] = Variable<String>(subjectName.value);
    }
    if (subjectId.present) {
      map['subject_id'] = Variable<String>(subjectId.value);
    }
    if (difficulty.present) {
      map['difficulty'] = Variable<String>(difficulty.value);
    }
    if (questionsJson.present) {
      map['questions_json'] = Variable<String>(questionsJson.value);
    }
    if (createdAtMicros.present) {
      map['created_at_micros'] = Variable<int>(createdAtMicros.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalQuizzesCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('subjectName: $subjectName, ')
          ..write('subjectId: $subjectId, ')
          ..write('difficulty: $difficulty, ')
          ..write('questionsJson: $questionsJson, ')
          ..write('createdAtMicros: $createdAtMicros, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalQuizAttemptsTable extends LocalQuizAttempts
    with TableInfo<$LocalQuizAttemptsTable, LocalQuizAttempt> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalQuizAttemptsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quizIdMeta = const VerificationMeta('quizId');
  @override
  late final GeneratedColumn<String> quizId = GeneratedColumn<String>(
    'quiz_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES local_quizzes (id)',
    ),
  );
  static const VerificationMeta _scoreMeta = const VerificationMeta('score');
  @override
  late final GeneratedColumn<int> score = GeneratedColumn<int>(
    'score',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationSecondsMeta = const VerificationMeta(
    'durationSeconds',
  );
  @override
  late final GeneratedColumn<int> durationSeconds = GeneratedColumn<int>(
    'duration_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedAtMicrosMeta = const VerificationMeta(
    'completedAtMicros',
  );
  @override
  late final GeneratedColumn<int> completedAtMicros = GeneratedColumn<int>(
    'completed_at_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _answersJsonMeta = const VerificationMeta(
    'answersJson',
  );
  @override
  late final GeneratedColumn<String> answersJson = GeneratedColumn<String>(
    'answers_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    quizId,
    score,
    durationSeconds,
    completedAtMicros,
    answersJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_quiz_attempts';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalQuizAttempt> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('quiz_id')) {
      context.handle(
        _quizIdMeta,
        quizId.isAcceptableOrUnknown(data['quiz_id']!, _quizIdMeta),
      );
    } else if (isInserting) {
      context.missing(_quizIdMeta);
    }
    if (data.containsKey('score')) {
      context.handle(
        _scoreMeta,
        score.isAcceptableOrUnknown(data['score']!, _scoreMeta),
      );
    } else if (isInserting) {
      context.missing(_scoreMeta);
    }
    if (data.containsKey('duration_seconds')) {
      context.handle(
        _durationSecondsMeta,
        durationSeconds.isAcceptableOrUnknown(
          data['duration_seconds']!,
          _durationSecondsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_durationSecondsMeta);
    }
    if (data.containsKey('completed_at_micros')) {
      context.handle(
        _completedAtMicrosMeta,
        completedAtMicros.isAcceptableOrUnknown(
          data['completed_at_micros']!,
          _completedAtMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_completedAtMicrosMeta);
    }
    if (data.containsKey('answers_json')) {
      context.handle(
        _answersJsonMeta,
        answersJson.isAcceptableOrUnknown(
          data['answers_json']!,
          _answersJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_answersJsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalQuizAttempt map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalQuizAttempt(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      quizId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quiz_id'],
      )!,
      score: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}score'],
      )!,
      durationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_seconds'],
      )!,
      completedAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}completed_at_micros'],
      )!,
      answersJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}answers_json'],
      )!,
    );
  }

  @override
  $LocalQuizAttemptsTable createAlias(String alias) {
    return $LocalQuizAttemptsTable(attachedDatabase, alias);
  }
}

class LocalQuizAttempt extends DataClass
    implements Insertable<LocalQuizAttempt> {
  final String id;
  final String quizId;
  final int score;
  final int durationSeconds;
  final int completedAtMicros;
  final String answersJson;
  const LocalQuizAttempt({
    required this.id,
    required this.quizId,
    required this.score,
    required this.durationSeconds,
    required this.completedAtMicros,
    required this.answersJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['quiz_id'] = Variable<String>(quizId);
    map['score'] = Variable<int>(score);
    map['duration_seconds'] = Variable<int>(durationSeconds);
    map['completed_at_micros'] = Variable<int>(completedAtMicros);
    map['answers_json'] = Variable<String>(answersJson);
    return map;
  }

  LocalQuizAttemptsCompanion toCompanion(bool nullToAbsent) {
    return LocalQuizAttemptsCompanion(
      id: Value(id),
      quizId: Value(quizId),
      score: Value(score),
      durationSeconds: Value(durationSeconds),
      completedAtMicros: Value(completedAtMicros),
      answersJson: Value(answersJson),
    );
  }

  factory LocalQuizAttempt.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalQuizAttempt(
      id: serializer.fromJson<String>(json['id']),
      quizId: serializer.fromJson<String>(json['quizId']),
      score: serializer.fromJson<int>(json['score']),
      durationSeconds: serializer.fromJson<int>(json['durationSeconds']),
      completedAtMicros: serializer.fromJson<int>(json['completedAtMicros']),
      answersJson: serializer.fromJson<String>(json['answersJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'quizId': serializer.toJson<String>(quizId),
      'score': serializer.toJson<int>(score),
      'durationSeconds': serializer.toJson<int>(durationSeconds),
      'completedAtMicros': serializer.toJson<int>(completedAtMicros),
      'answersJson': serializer.toJson<String>(answersJson),
    };
  }

  LocalQuizAttempt copyWith({
    String? id,
    String? quizId,
    int? score,
    int? durationSeconds,
    int? completedAtMicros,
    String? answersJson,
  }) => LocalQuizAttempt(
    id: id ?? this.id,
    quizId: quizId ?? this.quizId,
    score: score ?? this.score,
    durationSeconds: durationSeconds ?? this.durationSeconds,
    completedAtMicros: completedAtMicros ?? this.completedAtMicros,
    answersJson: answersJson ?? this.answersJson,
  );
  LocalQuizAttempt copyWithCompanion(LocalQuizAttemptsCompanion data) {
    return LocalQuizAttempt(
      id: data.id.present ? data.id.value : this.id,
      quizId: data.quizId.present ? data.quizId.value : this.quizId,
      score: data.score.present ? data.score.value : this.score,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
      completedAtMicros: data.completedAtMicros.present
          ? data.completedAtMicros.value
          : this.completedAtMicros,
      answersJson: data.answersJson.present
          ? data.answersJson.value
          : this.answersJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalQuizAttempt(')
          ..write('id: $id, ')
          ..write('quizId: $quizId, ')
          ..write('score: $score, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('completedAtMicros: $completedAtMicros, ')
          ..write('answersJson: $answersJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    quizId,
    score,
    durationSeconds,
    completedAtMicros,
    answersJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalQuizAttempt &&
          other.id == this.id &&
          other.quizId == this.quizId &&
          other.score == this.score &&
          other.durationSeconds == this.durationSeconds &&
          other.completedAtMicros == this.completedAtMicros &&
          other.answersJson == this.answersJson);
}

class LocalQuizAttemptsCompanion extends UpdateCompanion<LocalQuizAttempt> {
  final Value<String> id;
  final Value<String> quizId;
  final Value<int> score;
  final Value<int> durationSeconds;
  final Value<int> completedAtMicros;
  final Value<String> answersJson;
  final Value<int> rowid;
  const LocalQuizAttemptsCompanion({
    this.id = const Value.absent(),
    this.quizId = const Value.absent(),
    this.score = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.completedAtMicros = const Value.absent(),
    this.answersJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalQuizAttemptsCompanion.insert({
    required String id,
    required String quizId,
    required int score,
    required int durationSeconds,
    required int completedAtMicros,
    required String answersJson,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       quizId = Value(quizId),
       score = Value(score),
       durationSeconds = Value(durationSeconds),
       completedAtMicros = Value(completedAtMicros),
       answersJson = Value(answersJson);
  static Insertable<LocalQuizAttempt> custom({
    Expression<String>? id,
    Expression<String>? quizId,
    Expression<int>? score,
    Expression<int>? durationSeconds,
    Expression<int>? completedAtMicros,
    Expression<String>? answersJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (quizId != null) 'quiz_id': quizId,
      if (score != null) 'score': score,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      if (completedAtMicros != null) 'completed_at_micros': completedAtMicros,
      if (answersJson != null) 'answers_json': answersJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalQuizAttemptsCompanion copyWith({
    Value<String>? id,
    Value<String>? quizId,
    Value<int>? score,
    Value<int>? durationSeconds,
    Value<int>? completedAtMicros,
    Value<String>? answersJson,
    Value<int>? rowid,
  }) {
    return LocalQuizAttemptsCompanion(
      id: id ?? this.id,
      quizId: quizId ?? this.quizId,
      score: score ?? this.score,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      completedAtMicros: completedAtMicros ?? this.completedAtMicros,
      answersJson: answersJson ?? this.answersJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (quizId.present) {
      map['quiz_id'] = Variable<String>(quizId.value);
    }
    if (score.present) {
      map['score'] = Variable<int>(score.value);
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<int>(durationSeconds.value);
    }
    if (completedAtMicros.present) {
      map['completed_at_micros'] = Variable<int>(completedAtMicros.value);
    }
    if (answersJson.present) {
      map['answers_json'] = Variable<String>(answersJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalQuizAttemptsCompanion(')
          ..write('id: $id, ')
          ..write('quizId: $quizId, ')
          ..write('score: $score, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('completedAtMicros: $completedAtMicros, ')
          ..write('answersJson: $answersJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalProfilesTable extends LocalProfiles
    with TableInfo<$LocalProfilesTable, LocalProfile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _goalMeta = const VerificationMeta('goal');
  @override
  late final GeneratedColumn<String> goal = GeneratedColumn<String>(
    'goal',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, goal];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalProfile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('goal')) {
      context.handle(
        _goalMeta,
        goal.isAcceptableOrUnknown(data['goal']!, _goalMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalProfile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalProfile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      ),
      goal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}goal'],
      ),
    );
  }

  @override
  $LocalProfilesTable createAlias(String alias) {
    return $LocalProfilesTable(attachedDatabase, alias);
  }
}

class LocalProfile extends DataClass implements Insertable<LocalProfile> {
  final int id;
  final String? name;
  final String? goal;
  const LocalProfile({required this.id, this.name, this.goal});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || name != null) {
      map['name'] = Variable<String>(name);
    }
    if (!nullToAbsent || goal != null) {
      map['goal'] = Variable<String>(goal);
    }
    return map;
  }

  LocalProfilesCompanion toCompanion(bool nullToAbsent) {
    return LocalProfilesCompanion(
      id: Value(id),
      name: name == null && nullToAbsent ? const Value.absent() : Value(name),
      goal: goal == null && nullToAbsent ? const Value.absent() : Value(goal),
    );
  }

  factory LocalProfile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalProfile(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String?>(json['name']),
      goal: serializer.fromJson<String?>(json['goal']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String?>(name),
      'goal': serializer.toJson<String?>(goal),
    };
  }

  LocalProfile copyWith({
    int? id,
    Value<String?> name = const Value.absent(),
    Value<String?> goal = const Value.absent(),
  }) => LocalProfile(
    id: id ?? this.id,
    name: name.present ? name.value : this.name,
    goal: goal.present ? goal.value : this.goal,
  );
  LocalProfile copyWithCompanion(LocalProfilesCompanion data) {
    return LocalProfile(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      goal: data.goal.present ? data.goal.value : this.goal,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalProfile(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('goal: $goal')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, goal);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalProfile &&
          other.id == this.id &&
          other.name == this.name &&
          other.goal == this.goal);
}

class LocalProfilesCompanion extends UpdateCompanion<LocalProfile> {
  final Value<int> id;
  final Value<String?> name;
  final Value<String?> goal;
  const LocalProfilesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.goal = const Value.absent(),
  });
  LocalProfilesCompanion.insert({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.goal = const Value.absent(),
  });
  static Insertable<LocalProfile> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? goal,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (goal != null) 'goal': goal,
    });
  }

  LocalProfilesCompanion copyWith({
    Value<int>? id,
    Value<String?>? name,
    Value<String?>? goal,
  }) {
    return LocalProfilesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      goal: goal ?? this.goal,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (goal.present) {
      map['goal'] = Variable<String>(goal.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalProfilesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('goal: $goal')
          ..write(')'))
        .toString();
  }
}

class $LocalFlashcardsTable extends LocalFlashcards
    with TableInfo<$LocalFlashcardsTable, LocalFlashcard> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalFlashcardsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deckNameMeta = const VerificationMeta(
    'deckName',
  );
  @override
  late final GeneratedColumn<String> deckName = GeneratedColumn<String>(
    'deck_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _frontMeta = const VerificationMeta('front');
  @override
  late final GeneratedColumn<String> front = GeneratedColumn<String>(
    'front',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _backMeta = const VerificationMeta('back');
  @override
  late final GeneratedColumn<String> back = GeneratedColumn<String>(
    'back',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _exampleMeta = const VerificationMeta(
    'example',
  );
  @override
  late final GeneratedColumn<String> example = GeneratedColumn<String>(
    'example',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _memoryRatingMeta = const VerificationMeta(
    'memoryRating',
  );
  @override
  late final GeneratedColumn<String> memoryRating = GeneratedColumn<String>(
    'memory_rating',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Chưa đánh giá'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    deckName,
    front,
    back,
    example,
    memoryRating,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_flashcards';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalFlashcard> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('deck_name')) {
      context.handle(
        _deckNameMeta,
        deckName.isAcceptableOrUnknown(data['deck_name']!, _deckNameMeta),
      );
    } else if (isInserting) {
      context.missing(_deckNameMeta);
    }
    if (data.containsKey('front')) {
      context.handle(
        _frontMeta,
        front.isAcceptableOrUnknown(data['front']!, _frontMeta),
      );
    } else if (isInserting) {
      context.missing(_frontMeta);
    }
    if (data.containsKey('back')) {
      context.handle(
        _backMeta,
        back.isAcceptableOrUnknown(data['back']!, _backMeta),
      );
    } else if (isInserting) {
      context.missing(_backMeta);
    }
    if (data.containsKey('example')) {
      context.handle(
        _exampleMeta,
        example.isAcceptableOrUnknown(data['example']!, _exampleMeta),
      );
    } else if (isInserting) {
      context.missing(_exampleMeta);
    }
    if (data.containsKey('memory_rating')) {
      context.handle(
        _memoryRatingMeta,
        memoryRating.isAcceptableOrUnknown(
          data['memory_rating']!,
          _memoryRatingMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalFlashcard map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalFlashcard(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      deckName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deck_name'],
      )!,
      front: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}front'],
      )!,
      back: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}back'],
      )!,
      example: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}example'],
      )!,
      memoryRating: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}memory_rating'],
      )!,
    );
  }

  @override
  $LocalFlashcardsTable createAlias(String alias) {
    return $LocalFlashcardsTable(attachedDatabase, alias);
  }
}

class LocalFlashcard extends DataClass implements Insertable<LocalFlashcard> {
  final String id;
  final String deckName;
  final String front;
  final String back;
  final String example;
  final String memoryRating;
  const LocalFlashcard({
    required this.id,
    required this.deckName,
    required this.front,
    required this.back,
    required this.example,
    required this.memoryRating,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['deck_name'] = Variable<String>(deckName);
    map['front'] = Variable<String>(front);
    map['back'] = Variable<String>(back);
    map['example'] = Variable<String>(example);
    map['memory_rating'] = Variable<String>(memoryRating);
    return map;
  }

  LocalFlashcardsCompanion toCompanion(bool nullToAbsent) {
    return LocalFlashcardsCompanion(
      id: Value(id),
      deckName: Value(deckName),
      front: Value(front),
      back: Value(back),
      example: Value(example),
      memoryRating: Value(memoryRating),
    );
  }

  factory LocalFlashcard.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalFlashcard(
      id: serializer.fromJson<String>(json['id']),
      deckName: serializer.fromJson<String>(json['deckName']),
      front: serializer.fromJson<String>(json['front']),
      back: serializer.fromJson<String>(json['back']),
      example: serializer.fromJson<String>(json['example']),
      memoryRating: serializer.fromJson<String>(json['memoryRating']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'deckName': serializer.toJson<String>(deckName),
      'front': serializer.toJson<String>(front),
      'back': serializer.toJson<String>(back),
      'example': serializer.toJson<String>(example),
      'memoryRating': serializer.toJson<String>(memoryRating),
    };
  }

  LocalFlashcard copyWith({
    String? id,
    String? deckName,
    String? front,
    String? back,
    String? example,
    String? memoryRating,
  }) => LocalFlashcard(
    id: id ?? this.id,
    deckName: deckName ?? this.deckName,
    front: front ?? this.front,
    back: back ?? this.back,
    example: example ?? this.example,
    memoryRating: memoryRating ?? this.memoryRating,
  );
  LocalFlashcard copyWithCompanion(LocalFlashcardsCompanion data) {
    return LocalFlashcard(
      id: data.id.present ? data.id.value : this.id,
      deckName: data.deckName.present ? data.deckName.value : this.deckName,
      front: data.front.present ? data.front.value : this.front,
      back: data.back.present ? data.back.value : this.back,
      example: data.example.present ? data.example.value : this.example,
      memoryRating: data.memoryRating.present
          ? data.memoryRating.value
          : this.memoryRating,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalFlashcard(')
          ..write('id: $id, ')
          ..write('deckName: $deckName, ')
          ..write('front: $front, ')
          ..write('back: $back, ')
          ..write('example: $example, ')
          ..write('memoryRating: $memoryRating')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, deckName, front, back, example, memoryRating);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalFlashcard &&
          other.id == this.id &&
          other.deckName == this.deckName &&
          other.front == this.front &&
          other.back == this.back &&
          other.example == this.example &&
          other.memoryRating == this.memoryRating);
}

class LocalFlashcardsCompanion extends UpdateCompanion<LocalFlashcard> {
  final Value<String> id;
  final Value<String> deckName;
  final Value<String> front;
  final Value<String> back;
  final Value<String> example;
  final Value<String> memoryRating;
  final Value<int> rowid;
  const LocalFlashcardsCompanion({
    this.id = const Value.absent(),
    this.deckName = const Value.absent(),
    this.front = const Value.absent(),
    this.back = const Value.absent(),
    this.example = const Value.absent(),
    this.memoryRating = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalFlashcardsCompanion.insert({
    required String id,
    required String deckName,
    required String front,
    required String back,
    required String example,
    this.memoryRating = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       deckName = Value(deckName),
       front = Value(front),
       back = Value(back),
       example = Value(example);
  static Insertable<LocalFlashcard> custom({
    Expression<String>? id,
    Expression<String>? deckName,
    Expression<String>? front,
    Expression<String>? back,
    Expression<String>? example,
    Expression<String>? memoryRating,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deckName != null) 'deck_name': deckName,
      if (front != null) 'front': front,
      if (back != null) 'back': back,
      if (example != null) 'example': example,
      if (memoryRating != null) 'memory_rating': memoryRating,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalFlashcardsCompanion copyWith({
    Value<String>? id,
    Value<String>? deckName,
    Value<String>? front,
    Value<String>? back,
    Value<String>? example,
    Value<String>? memoryRating,
    Value<int>? rowid,
  }) {
    return LocalFlashcardsCompanion(
      id: id ?? this.id,
      deckName: deckName ?? this.deckName,
      front: front ?? this.front,
      back: back ?? this.back,
      example: example ?? this.example,
      memoryRating: memoryRating ?? this.memoryRating,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (deckName.present) {
      map['deck_name'] = Variable<String>(deckName.value);
    }
    if (front.present) {
      map['front'] = Variable<String>(front.value);
    }
    if (back.present) {
      map['back'] = Variable<String>(back.value);
    }
    if (example.present) {
      map['example'] = Variable<String>(example.value);
    }
    if (memoryRating.present) {
      map['memory_rating'] = Variable<String>(memoryRating.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalFlashcardsCompanion(')
          ..write('id: $id, ')
          ..write('deckName: $deckName, ')
          ..write('front: $front, ')
          ..write('back: $back, ')
          ..write('example: $example, ')
          ..write('memoryRating: $memoryRating, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncChangesTable extends SyncChanges
    with TableInfo<$SyncChangesTable, SyncChange> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncChangesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _collectionMeta = const VerificationMeta(
    'collection',
  );
  @override
  late final GeneratedColumn<String> collection = GeneratedColumn<String>(
    'collection',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _documentIdMeta = const VerificationMeta(
    'documentId',
  );
  @override
  late final GeneratedColumn<String> documentId = GeneratedColumn<String>(
    'document_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _baseVersionMeta = const VerificationMeta(
    'baseVersion',
  );
  @override
  late final GeneratedColumn<String> baseVersion = GeneratedColumn<String>(
    'base_version',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mutationIdMeta = const VerificationMeta(
    'mutationId',
  );
  @override
  late final GeneratedColumn<String> mutationId = GeneratedColumn<String>(
    'mutation_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    revision,
    collection,
    documentId,
    payload,
    baseVersion,
    mutationId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_changes';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncChange> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    }
    if (data.containsKey('collection')) {
      context.handle(
        _collectionMeta,
        collection.isAcceptableOrUnknown(data['collection']!, _collectionMeta),
      );
    } else if (isInserting) {
      context.missing(_collectionMeta);
    }
    if (data.containsKey('document_id')) {
      context.handle(
        _documentIdMeta,
        documentId.isAcceptableOrUnknown(data['document_id']!, _documentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_documentIdMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    }
    if (data.containsKey('base_version')) {
      context.handle(
        _baseVersionMeta,
        baseVersion.isAcceptableOrUnknown(
          data['base_version']!,
          _baseVersionMeta,
        ),
      );
    }
    if (data.containsKey('mutation_id')) {
      context.handle(
        _mutationIdMeta,
        mutationId.isAcceptableOrUnknown(data['mutation_id']!, _mutationIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {revision};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {collection, documentId},
  ];
  @override
  SyncChange map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncChange(
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      collection: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}collection'],
      )!,
      documentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}document_id'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      ),
      baseVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}base_version'],
      ),
      mutationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mutation_id'],
      ),
    );
  }

  @override
  $SyncChangesTable createAlias(String alias) {
    return $SyncChangesTable(attachedDatabase, alias);
  }
}

class SyncChange extends DataClass implements Insertable<SyncChange> {
  final int revision;
  final String collection;
  final String documentId;
  final String? payload;
  final String? baseVersion;
  final String? mutationId;
  const SyncChange({
    required this.revision,
    required this.collection,
    required this.documentId,
    this.payload,
    this.baseVersion,
    this.mutationId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['revision'] = Variable<int>(revision);
    map['collection'] = Variable<String>(collection);
    map['document_id'] = Variable<String>(documentId);
    if (!nullToAbsent || payload != null) {
      map['payload'] = Variable<String>(payload);
    }
    if (!nullToAbsent || baseVersion != null) {
      map['base_version'] = Variable<String>(baseVersion);
    }
    if (!nullToAbsent || mutationId != null) {
      map['mutation_id'] = Variable<String>(mutationId);
    }
    return map;
  }

  SyncChangesCompanion toCompanion(bool nullToAbsent) {
    return SyncChangesCompanion(
      revision: Value(revision),
      collection: Value(collection),
      documentId: Value(documentId),
      payload: payload == null && nullToAbsent
          ? const Value.absent()
          : Value(payload),
      baseVersion: baseVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(baseVersion),
      mutationId: mutationId == null && nullToAbsent
          ? const Value.absent()
          : Value(mutationId),
    );
  }

  factory SyncChange.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncChange(
      revision: serializer.fromJson<int>(json['revision']),
      collection: serializer.fromJson<String>(json['collection']),
      documentId: serializer.fromJson<String>(json['documentId']),
      payload: serializer.fromJson<String?>(json['payload']),
      baseVersion: serializer.fromJson<String?>(json['baseVersion']),
      mutationId: serializer.fromJson<String?>(json['mutationId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'revision': serializer.toJson<int>(revision),
      'collection': serializer.toJson<String>(collection),
      'documentId': serializer.toJson<String>(documentId),
      'payload': serializer.toJson<String?>(payload),
      'baseVersion': serializer.toJson<String?>(baseVersion),
      'mutationId': serializer.toJson<String?>(mutationId),
    };
  }

  SyncChange copyWith({
    int? revision,
    String? collection,
    String? documentId,
    Value<String?> payload = const Value.absent(),
    Value<String?> baseVersion = const Value.absent(),
    Value<String?> mutationId = const Value.absent(),
  }) => SyncChange(
    revision: revision ?? this.revision,
    collection: collection ?? this.collection,
    documentId: documentId ?? this.documentId,
    payload: payload.present ? payload.value : this.payload,
    baseVersion: baseVersion.present ? baseVersion.value : this.baseVersion,
    mutationId: mutationId.present ? mutationId.value : this.mutationId,
  );
  SyncChange copyWithCompanion(SyncChangesCompanion data) {
    return SyncChange(
      revision: data.revision.present ? data.revision.value : this.revision,
      collection: data.collection.present
          ? data.collection.value
          : this.collection,
      documentId: data.documentId.present
          ? data.documentId.value
          : this.documentId,
      payload: data.payload.present ? data.payload.value : this.payload,
      baseVersion: data.baseVersion.present
          ? data.baseVersion.value
          : this.baseVersion,
      mutationId: data.mutationId.present
          ? data.mutationId.value
          : this.mutationId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncChange(')
          ..write('revision: $revision, ')
          ..write('collection: $collection, ')
          ..write('documentId: $documentId, ')
          ..write('payload: $payload, ')
          ..write('baseVersion: $baseVersion, ')
          ..write('mutationId: $mutationId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    revision,
    collection,
    documentId,
    payload,
    baseVersion,
    mutationId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncChange &&
          other.revision == this.revision &&
          other.collection == this.collection &&
          other.documentId == this.documentId &&
          other.payload == this.payload &&
          other.baseVersion == this.baseVersion &&
          other.mutationId == this.mutationId);
}

class SyncChangesCompanion extends UpdateCompanion<SyncChange> {
  final Value<int> revision;
  final Value<String> collection;
  final Value<String> documentId;
  final Value<String?> payload;
  final Value<String?> baseVersion;
  final Value<String?> mutationId;
  const SyncChangesCompanion({
    this.revision = const Value.absent(),
    this.collection = const Value.absent(),
    this.documentId = const Value.absent(),
    this.payload = const Value.absent(),
    this.baseVersion = const Value.absent(),
    this.mutationId = const Value.absent(),
  });
  SyncChangesCompanion.insert({
    this.revision = const Value.absent(),
    required String collection,
    required String documentId,
    this.payload = const Value.absent(),
    this.baseVersion = const Value.absent(),
    this.mutationId = const Value.absent(),
  }) : collection = Value(collection),
       documentId = Value(documentId);
  static Insertable<SyncChange> custom({
    Expression<int>? revision,
    Expression<String>? collection,
    Expression<String>? documentId,
    Expression<String>? payload,
    Expression<String>? baseVersion,
    Expression<String>? mutationId,
  }) {
    return RawValuesInsertable({
      if (revision != null) 'revision': revision,
      if (collection != null) 'collection': collection,
      if (documentId != null) 'document_id': documentId,
      if (payload != null) 'payload': payload,
      if (baseVersion != null) 'base_version': baseVersion,
      if (mutationId != null) 'mutation_id': mutationId,
    });
  }

  SyncChangesCompanion copyWith({
    Value<int>? revision,
    Value<String>? collection,
    Value<String>? documentId,
    Value<String?>? payload,
    Value<String?>? baseVersion,
    Value<String?>? mutationId,
  }) {
    return SyncChangesCompanion(
      revision: revision ?? this.revision,
      collection: collection ?? this.collection,
      documentId: documentId ?? this.documentId,
      payload: payload ?? this.payload,
      baseVersion: baseVersion ?? this.baseVersion,
      mutationId: mutationId ?? this.mutationId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (collection.present) {
      map['collection'] = Variable<String>(collection.value);
    }
    if (documentId.present) {
      map['document_id'] = Variable<String>(documentId.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (baseVersion.present) {
      map['base_version'] = Variable<String>(baseVersion.value);
    }
    if (mutationId.present) {
      map['mutation_id'] = Variable<String>(mutationId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncChangesCompanion(')
          ..write('revision: $revision, ')
          ..write('collection: $collection, ')
          ..write('documentId: $documentId, ')
          ..write('payload: $payload, ')
          ..write('baseVersion: $baseVersion, ')
          ..write('mutationId: $mutationId')
          ..write(')'))
        .toString();
  }
}

class $SyncImportGuardTable extends SyncImportGuard
    with TableInfo<$SyncImportGuardTable, SyncImportGuardData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncImportGuardTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_import_guard';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncImportGuardData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncImportGuardData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncImportGuardData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
    );
  }

  @override
  $SyncImportGuardTable createAlias(String alias) {
    return $SyncImportGuardTable(attachedDatabase, alias);
  }
}

class SyncImportGuardData extends DataClass
    implements Insertable<SyncImportGuardData> {
  final int id;
  const SyncImportGuardData({required this.id});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    return map;
  }

  SyncImportGuardCompanion toCompanion(bool nullToAbsent) {
    return SyncImportGuardCompanion(id: Value(id));
  }

  factory SyncImportGuardData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncImportGuardData(id: serializer.fromJson<int>(json['id']));
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'id': serializer.toJson<int>(id)};
  }

  SyncImportGuardData copyWith({int? id}) =>
      SyncImportGuardData(id: id ?? this.id);
  SyncImportGuardData copyWithCompanion(SyncImportGuardCompanion data) {
    return SyncImportGuardData(id: data.id.present ? data.id.value : this.id);
  }

  @override
  String toString() {
    return (StringBuffer('SyncImportGuardData(')
          ..write('id: $id')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => id.hashCode;
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncImportGuardData && other.id == this.id);
}

class SyncImportGuardCompanion extends UpdateCompanion<SyncImportGuardData> {
  final Value<int> id;
  const SyncImportGuardCompanion({this.id = const Value.absent()});
  SyncImportGuardCompanion.insert({this.id = const Value.absent()});
  static Insertable<SyncImportGuardData> custom({Expression<int>? id}) {
    return RawValuesInsertable({if (id != null) 'id': id});
  }

  SyncImportGuardCompanion copyWith({Value<int>? id}) {
    return SyncImportGuardCompanion(id: id ?? this.id);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncImportGuardCompanion(')
          ..write('id: $id')
          ..write(')'))
        .toString();
  }
}

class $LocalNoteResolutionsTable extends LocalNoteResolutions
    with TableInfo<$LocalNoteResolutionsTable, NoteResolution> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalNoteResolutionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _copyIdMeta = const VerificationMeta('copyId');
  @override
  late final GeneratedColumn<String> copyId = GeneratedColumn<String>(
    'copy_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originalIdMeta = const VerificationMeta(
    'originalId',
  );
  @override
  late final GeneratedColumn<String> originalId = GeneratedColumn<String>(
    'original_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _operationIdMeta = const VerificationMeta(
    'operationId',
  );
  @override
  late final GeneratedColumn<String> operationId = GeneratedColumn<String>(
    'operation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originalVersionMeta = const VerificationMeta(
    'originalVersion',
  );
  @override
  late final GeneratedColumn<String> originalVersion = GeneratedColumn<String>(
    'original_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _copyVersionMeta = const VerificationMeta(
    'copyVersion',
  );
  @override
  late final GeneratedColumn<String> copyVersion = GeneratedColumn<String>(
    'copy_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subjectIdMeta = const VerificationMeta(
    'subjectId',
  );
  @override
  late final GeneratedColumn<String> subjectId = GeneratedColumn<String>(
    'subject_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _keyTakeawayMeta = const VerificationMeta(
    'keyTakeaway',
  );
  @override
  late final GeneratedColumn<String> keyTakeaway = GeneratedColumn<String>(
    'key_takeaway',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _requestedAtMicrosMeta = const VerificationMeta(
    'requestedAtMicros',
  );
  @override
  late final GeneratedColumn<int> requestedAtMicros = GeneratedColumn<int>(
    'requested_at_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<NoteResolutionStatus, int>
  status =
      GeneratedColumn<int>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<NoteResolutionStatus>(
        $LocalNoteResolutionsTable.$converterstatus,
      );
  @override
  List<GeneratedColumn> get $columns => [
    copyId,
    originalId,
    operationId,
    originalVersion,
    copyVersion,
    subjectId,
    title,
    content,
    keyTakeaway,
    requestedAtMicros,
    status,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_note_resolutions';
  @override
  VerificationContext validateIntegrity(
    Insertable<NoteResolution> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('copy_id')) {
      context.handle(
        _copyIdMeta,
        copyId.isAcceptableOrUnknown(data['copy_id']!, _copyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_copyIdMeta);
    }
    if (data.containsKey('original_id')) {
      context.handle(
        _originalIdMeta,
        originalId.isAcceptableOrUnknown(data['original_id']!, _originalIdMeta),
      );
    } else if (isInserting) {
      context.missing(_originalIdMeta);
    }
    if (data.containsKey('operation_id')) {
      context.handle(
        _operationIdMeta,
        operationId.isAcceptableOrUnknown(
          data['operation_id']!,
          _operationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_operationIdMeta);
    }
    if (data.containsKey('original_version')) {
      context.handle(
        _originalVersionMeta,
        originalVersion.isAcceptableOrUnknown(
          data['original_version']!,
          _originalVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originalVersionMeta);
    }
    if (data.containsKey('copy_version')) {
      context.handle(
        _copyVersionMeta,
        copyVersion.isAcceptableOrUnknown(
          data['copy_version']!,
          _copyVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_copyVersionMeta);
    }
    if (data.containsKey('subject_id')) {
      context.handle(
        _subjectIdMeta,
        subjectId.isAcceptableOrUnknown(data['subject_id']!, _subjectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_subjectIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('key_takeaway')) {
      context.handle(
        _keyTakeawayMeta,
        keyTakeaway.isAcceptableOrUnknown(
          data['key_takeaway']!,
          _keyTakeawayMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_keyTakeawayMeta);
    }
    if (data.containsKey('requested_at_micros')) {
      context.handle(
        _requestedAtMicrosMeta,
        requestedAtMicros.isAcceptableOrUnknown(
          data['requested_at_micros']!,
          _requestedAtMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_requestedAtMicrosMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {copyId};
  @override
  NoteResolution map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NoteResolution(
      copyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}copy_id'],
      )!,
      originalId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}original_id'],
      )!,
      operationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation_id'],
      )!,
      originalVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}original_version'],
      )!,
      copyVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}copy_version'],
      )!,
      subjectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subject_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      keyTakeaway: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key_takeaway'],
      )!,
      requestedAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}requested_at_micros'],
      )!,
      status: $LocalNoteResolutionsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}status'],
        )!,
      ),
    );
  }

  @override
  $LocalNoteResolutionsTable createAlias(String alias) {
    return $LocalNoteResolutionsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<NoteResolutionStatus, int, int> $converterstatus =
      const EnumIndexConverter<NoteResolutionStatus>(
        NoteResolutionStatus.values,
      );
}

class NoteResolution extends DataClass implements Insertable<NoteResolution> {
  final String copyId;
  final String originalId;
  final String operationId;
  final String originalVersion;
  final String copyVersion;
  final String subjectId;
  final String title;
  final String content;
  final String keyTakeaway;
  final int requestedAtMicros;
  final NoteResolutionStatus status;
  const NoteResolution({
    required this.copyId,
    required this.originalId,
    required this.operationId,
    required this.originalVersion,
    required this.copyVersion,
    required this.subjectId,
    required this.title,
    required this.content,
    required this.keyTakeaway,
    required this.requestedAtMicros,
    required this.status,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['copy_id'] = Variable<String>(copyId);
    map['original_id'] = Variable<String>(originalId);
    map['operation_id'] = Variable<String>(operationId);
    map['original_version'] = Variable<String>(originalVersion);
    map['copy_version'] = Variable<String>(copyVersion);
    map['subject_id'] = Variable<String>(subjectId);
    map['title'] = Variable<String>(title);
    map['content'] = Variable<String>(content);
    map['key_takeaway'] = Variable<String>(keyTakeaway);
    map['requested_at_micros'] = Variable<int>(requestedAtMicros);
    {
      map['status'] = Variable<int>(
        $LocalNoteResolutionsTable.$converterstatus.toSql(status),
      );
    }
    return map;
  }

  LocalNoteResolutionsCompanion toCompanion(bool nullToAbsent) {
    return LocalNoteResolutionsCompanion(
      copyId: Value(copyId),
      originalId: Value(originalId),
      operationId: Value(operationId),
      originalVersion: Value(originalVersion),
      copyVersion: Value(copyVersion),
      subjectId: Value(subjectId),
      title: Value(title),
      content: Value(content),
      keyTakeaway: Value(keyTakeaway),
      requestedAtMicros: Value(requestedAtMicros),
      status: Value(status),
    );
  }

  factory NoteResolution.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NoteResolution(
      copyId: serializer.fromJson<String>(json['copyId']),
      originalId: serializer.fromJson<String>(json['originalId']),
      operationId: serializer.fromJson<String>(json['operationId']),
      originalVersion: serializer.fromJson<String>(json['originalVersion']),
      copyVersion: serializer.fromJson<String>(json['copyVersion']),
      subjectId: serializer.fromJson<String>(json['subjectId']),
      title: serializer.fromJson<String>(json['title']),
      content: serializer.fromJson<String>(json['content']),
      keyTakeaway: serializer.fromJson<String>(json['keyTakeaway']),
      requestedAtMicros: serializer.fromJson<int>(json['requestedAtMicros']),
      status: $LocalNoteResolutionsTable.$converterstatus.fromJson(
        serializer.fromJson<int>(json['status']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'copyId': serializer.toJson<String>(copyId),
      'originalId': serializer.toJson<String>(originalId),
      'operationId': serializer.toJson<String>(operationId),
      'originalVersion': serializer.toJson<String>(originalVersion),
      'copyVersion': serializer.toJson<String>(copyVersion),
      'subjectId': serializer.toJson<String>(subjectId),
      'title': serializer.toJson<String>(title),
      'content': serializer.toJson<String>(content),
      'keyTakeaway': serializer.toJson<String>(keyTakeaway),
      'requestedAtMicros': serializer.toJson<int>(requestedAtMicros),
      'status': serializer.toJson<int>(
        $LocalNoteResolutionsTable.$converterstatus.toJson(status),
      ),
    };
  }

  NoteResolution copyWith({
    String? copyId,
    String? originalId,
    String? operationId,
    String? originalVersion,
    String? copyVersion,
    String? subjectId,
    String? title,
    String? content,
    String? keyTakeaway,
    int? requestedAtMicros,
    NoteResolutionStatus? status,
  }) => NoteResolution(
    copyId: copyId ?? this.copyId,
    originalId: originalId ?? this.originalId,
    operationId: operationId ?? this.operationId,
    originalVersion: originalVersion ?? this.originalVersion,
    copyVersion: copyVersion ?? this.copyVersion,
    subjectId: subjectId ?? this.subjectId,
    title: title ?? this.title,
    content: content ?? this.content,
    keyTakeaway: keyTakeaway ?? this.keyTakeaway,
    requestedAtMicros: requestedAtMicros ?? this.requestedAtMicros,
    status: status ?? this.status,
  );
  NoteResolution copyWithCompanion(LocalNoteResolutionsCompanion data) {
    return NoteResolution(
      copyId: data.copyId.present ? data.copyId.value : this.copyId,
      originalId: data.originalId.present
          ? data.originalId.value
          : this.originalId,
      operationId: data.operationId.present
          ? data.operationId.value
          : this.operationId,
      originalVersion: data.originalVersion.present
          ? data.originalVersion.value
          : this.originalVersion,
      copyVersion: data.copyVersion.present
          ? data.copyVersion.value
          : this.copyVersion,
      subjectId: data.subjectId.present ? data.subjectId.value : this.subjectId,
      title: data.title.present ? data.title.value : this.title,
      content: data.content.present ? data.content.value : this.content,
      keyTakeaway: data.keyTakeaway.present
          ? data.keyTakeaway.value
          : this.keyTakeaway,
      requestedAtMicros: data.requestedAtMicros.present
          ? data.requestedAtMicros.value
          : this.requestedAtMicros,
      status: data.status.present ? data.status.value : this.status,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NoteResolution(')
          ..write('copyId: $copyId, ')
          ..write('originalId: $originalId, ')
          ..write('operationId: $operationId, ')
          ..write('originalVersion: $originalVersion, ')
          ..write('copyVersion: $copyVersion, ')
          ..write('subjectId: $subjectId, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('keyTakeaway: $keyTakeaway, ')
          ..write('requestedAtMicros: $requestedAtMicros, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    copyId,
    originalId,
    operationId,
    originalVersion,
    copyVersion,
    subjectId,
    title,
    content,
    keyTakeaway,
    requestedAtMicros,
    status,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NoteResolution &&
          other.copyId == this.copyId &&
          other.originalId == this.originalId &&
          other.operationId == this.operationId &&
          other.originalVersion == this.originalVersion &&
          other.copyVersion == this.copyVersion &&
          other.subjectId == this.subjectId &&
          other.title == this.title &&
          other.content == this.content &&
          other.keyTakeaway == this.keyTakeaway &&
          other.requestedAtMicros == this.requestedAtMicros &&
          other.status == this.status);
}

class LocalNoteResolutionsCompanion extends UpdateCompanion<NoteResolution> {
  final Value<String> copyId;
  final Value<String> originalId;
  final Value<String> operationId;
  final Value<String> originalVersion;
  final Value<String> copyVersion;
  final Value<String> subjectId;
  final Value<String> title;
  final Value<String> content;
  final Value<String> keyTakeaway;
  final Value<int> requestedAtMicros;
  final Value<NoteResolutionStatus> status;
  final Value<int> rowid;
  const LocalNoteResolutionsCompanion({
    this.copyId = const Value.absent(),
    this.originalId = const Value.absent(),
    this.operationId = const Value.absent(),
    this.originalVersion = const Value.absent(),
    this.copyVersion = const Value.absent(),
    this.subjectId = const Value.absent(),
    this.title = const Value.absent(),
    this.content = const Value.absent(),
    this.keyTakeaway = const Value.absent(),
    this.requestedAtMicros = const Value.absent(),
    this.status = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalNoteResolutionsCompanion.insert({
    required String copyId,
    required String originalId,
    required String operationId,
    required String originalVersion,
    required String copyVersion,
    required String subjectId,
    required String title,
    required String content,
    required String keyTakeaway,
    required int requestedAtMicros,
    required NoteResolutionStatus status,
    this.rowid = const Value.absent(),
  }) : copyId = Value(copyId),
       originalId = Value(originalId),
       operationId = Value(operationId),
       originalVersion = Value(originalVersion),
       copyVersion = Value(copyVersion),
       subjectId = Value(subjectId),
       title = Value(title),
       content = Value(content),
       keyTakeaway = Value(keyTakeaway),
       requestedAtMicros = Value(requestedAtMicros),
       status = Value(status);
  static Insertable<NoteResolution> custom({
    Expression<String>? copyId,
    Expression<String>? originalId,
    Expression<String>? operationId,
    Expression<String>? originalVersion,
    Expression<String>? copyVersion,
    Expression<String>? subjectId,
    Expression<String>? title,
    Expression<String>? content,
    Expression<String>? keyTakeaway,
    Expression<int>? requestedAtMicros,
    Expression<int>? status,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (copyId != null) 'copy_id': copyId,
      if (originalId != null) 'original_id': originalId,
      if (operationId != null) 'operation_id': operationId,
      if (originalVersion != null) 'original_version': originalVersion,
      if (copyVersion != null) 'copy_version': copyVersion,
      if (subjectId != null) 'subject_id': subjectId,
      if (title != null) 'title': title,
      if (content != null) 'content': content,
      if (keyTakeaway != null) 'key_takeaway': keyTakeaway,
      if (requestedAtMicros != null) 'requested_at_micros': requestedAtMicros,
      if (status != null) 'status': status,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalNoteResolutionsCompanion copyWith({
    Value<String>? copyId,
    Value<String>? originalId,
    Value<String>? operationId,
    Value<String>? originalVersion,
    Value<String>? copyVersion,
    Value<String>? subjectId,
    Value<String>? title,
    Value<String>? content,
    Value<String>? keyTakeaway,
    Value<int>? requestedAtMicros,
    Value<NoteResolutionStatus>? status,
    Value<int>? rowid,
  }) {
    return LocalNoteResolutionsCompanion(
      copyId: copyId ?? this.copyId,
      originalId: originalId ?? this.originalId,
      operationId: operationId ?? this.operationId,
      originalVersion: originalVersion ?? this.originalVersion,
      copyVersion: copyVersion ?? this.copyVersion,
      subjectId: subjectId ?? this.subjectId,
      title: title ?? this.title,
      content: content ?? this.content,
      keyTakeaway: keyTakeaway ?? this.keyTakeaway,
      requestedAtMicros: requestedAtMicros ?? this.requestedAtMicros,
      status: status ?? this.status,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (copyId.present) {
      map['copy_id'] = Variable<String>(copyId.value);
    }
    if (originalId.present) {
      map['original_id'] = Variable<String>(originalId.value);
    }
    if (operationId.present) {
      map['operation_id'] = Variable<String>(operationId.value);
    }
    if (originalVersion.present) {
      map['original_version'] = Variable<String>(originalVersion.value);
    }
    if (copyVersion.present) {
      map['copy_version'] = Variable<String>(copyVersion.value);
    }
    if (subjectId.present) {
      map['subject_id'] = Variable<String>(subjectId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (keyTakeaway.present) {
      map['key_takeaway'] = Variable<String>(keyTakeaway.value);
    }
    if (requestedAtMicros.present) {
      map['requested_at_micros'] = Variable<int>(requestedAtMicros.value);
    }
    if (status.present) {
      map['status'] = Variable<int>(
        $LocalNoteResolutionsTable.$converterstatus.toSql(status.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalNoteResolutionsCompanion(')
          ..write('copyId: $copyId, ')
          ..write('originalId: $originalId, ')
          ..write('operationId: $operationId, ')
          ..write('originalVersion: $originalVersion, ')
          ..write('copyVersion: $copyVersion, ')
          ..write('subjectId: $subjectId, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('keyTakeaway: $keyTakeaway, ')
          ..write('requestedAtMicros: $requestedAtMicros, ')
          ..write('status: $status, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalNoteImagesTable extends LocalNoteImages
    with TableInfo<$LocalNoteImagesTable, LocalNoteImage> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalNoteImagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteIdMeta = const VerificationMeta('noteId');
  @override
  late final GeneratedColumn<String> noteId = GeneratedColumn<String>(
    'note_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bytesMeta = const VerificationMeta('bytes');
  @override
  late final GeneratedColumn<Uint8List> bytes = GeneratedColumn<Uint8List>(
    'bytes',
    aliasedName,
    true,
    type: DriftSqlType.blob,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _uploadedMeta = const VerificationMeta(
    'uploaded',
  );
  @override
  late final GeneratedColumn<bool> uploaded = GeneratedColumn<bool>(
    'uploaded',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("uploaded" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMicrosMeta = const VerificationMeta(
    'createdAtMicros',
  );
  @override
  late final GeneratedColumn<int> createdAtMicros = GeneratedColumn<int>(
    'created_at_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    noteId,
    bytes,
    uploaded,
    createdAtMicros,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_note_images';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalNoteImage> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('note_id')) {
      context.handle(
        _noteIdMeta,
        noteId.isAcceptableOrUnknown(data['note_id']!, _noteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_noteIdMeta);
    }
    if (data.containsKey('bytes')) {
      context.handle(
        _bytesMeta,
        bytes.isAcceptableOrUnknown(data['bytes']!, _bytesMeta),
      );
    }
    if (data.containsKey('uploaded')) {
      context.handle(
        _uploadedMeta,
        uploaded.isAcceptableOrUnknown(data['uploaded']!, _uploadedMeta),
      );
    }
    if (data.containsKey('created_at_micros')) {
      context.handle(
        _createdAtMicrosMeta,
        createdAtMicros.isAcceptableOrUnknown(
          data['created_at_micros']!,
          _createdAtMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMicrosMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalNoteImage map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalNoteImage(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      noteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note_id'],
      )!,
      bytes: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}bytes'],
      ),
      uploaded: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}uploaded'],
      )!,
      createdAtMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_micros'],
      )!,
    );
  }

  @override
  $LocalNoteImagesTable createAlias(String alias) {
    return $LocalNoteImagesTable(attachedDatabase, alias);
  }
}

class LocalNoteImage extends DataClass implements Insertable<LocalNoteImage> {
  final String id;
  final String noteId;
  final Uint8List? bytes;
  final bool uploaded;
  final int createdAtMicros;
  const LocalNoteImage({
    required this.id,
    required this.noteId,
    this.bytes,
    required this.uploaded,
    required this.createdAtMicros,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['note_id'] = Variable<String>(noteId);
    if (!nullToAbsent || bytes != null) {
      map['bytes'] = Variable<Uint8List>(bytes);
    }
    map['uploaded'] = Variable<bool>(uploaded);
    map['created_at_micros'] = Variable<int>(createdAtMicros);
    return map;
  }

  LocalNoteImagesCompanion toCompanion(bool nullToAbsent) {
    return LocalNoteImagesCompanion(
      id: Value(id),
      noteId: Value(noteId),
      bytes: bytes == null && nullToAbsent
          ? const Value.absent()
          : Value(bytes),
      uploaded: Value(uploaded),
      createdAtMicros: Value(createdAtMicros),
    );
  }

  factory LocalNoteImage.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalNoteImage(
      id: serializer.fromJson<String>(json['id']),
      noteId: serializer.fromJson<String>(json['noteId']),
      bytes: serializer.fromJson<Uint8List?>(json['bytes']),
      uploaded: serializer.fromJson<bool>(json['uploaded']),
      createdAtMicros: serializer.fromJson<int>(json['createdAtMicros']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'noteId': serializer.toJson<String>(noteId),
      'bytes': serializer.toJson<Uint8List?>(bytes),
      'uploaded': serializer.toJson<bool>(uploaded),
      'createdAtMicros': serializer.toJson<int>(createdAtMicros),
    };
  }

  LocalNoteImage copyWith({
    String? id,
    String? noteId,
    Value<Uint8List?> bytes = const Value.absent(),
    bool? uploaded,
    int? createdAtMicros,
  }) => LocalNoteImage(
    id: id ?? this.id,
    noteId: noteId ?? this.noteId,
    bytes: bytes.present ? bytes.value : this.bytes,
    uploaded: uploaded ?? this.uploaded,
    createdAtMicros: createdAtMicros ?? this.createdAtMicros,
  );
  LocalNoteImage copyWithCompanion(LocalNoteImagesCompanion data) {
    return LocalNoteImage(
      id: data.id.present ? data.id.value : this.id,
      noteId: data.noteId.present ? data.noteId.value : this.noteId,
      bytes: data.bytes.present ? data.bytes.value : this.bytes,
      uploaded: data.uploaded.present ? data.uploaded.value : this.uploaded,
      createdAtMicros: data.createdAtMicros.present
          ? data.createdAtMicros.value
          : this.createdAtMicros,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalNoteImage(')
          ..write('id: $id, ')
          ..write('noteId: $noteId, ')
          ..write('bytes: $bytes, ')
          ..write('uploaded: $uploaded, ')
          ..write('createdAtMicros: $createdAtMicros')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    noteId,
    $driftBlobEquality.hash(bytes),
    uploaded,
    createdAtMicros,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalNoteImage &&
          other.id == this.id &&
          other.noteId == this.noteId &&
          $driftBlobEquality.equals(other.bytes, this.bytes) &&
          other.uploaded == this.uploaded &&
          other.createdAtMicros == this.createdAtMicros);
}

class LocalNoteImagesCompanion extends UpdateCompanion<LocalNoteImage> {
  final Value<String> id;
  final Value<String> noteId;
  final Value<Uint8List?> bytes;
  final Value<bool> uploaded;
  final Value<int> createdAtMicros;
  final Value<int> rowid;
  const LocalNoteImagesCompanion({
    this.id = const Value.absent(),
    this.noteId = const Value.absent(),
    this.bytes = const Value.absent(),
    this.uploaded = const Value.absent(),
    this.createdAtMicros = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalNoteImagesCompanion.insert({
    required String id,
    required String noteId,
    this.bytes = const Value.absent(),
    this.uploaded = const Value.absent(),
    required int createdAtMicros,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       noteId = Value(noteId),
       createdAtMicros = Value(createdAtMicros);
  static Insertable<LocalNoteImage> custom({
    Expression<String>? id,
    Expression<String>? noteId,
    Expression<Uint8List>? bytes,
    Expression<bool>? uploaded,
    Expression<int>? createdAtMicros,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (noteId != null) 'note_id': noteId,
      if (bytes != null) 'bytes': bytes,
      if (uploaded != null) 'uploaded': uploaded,
      if (createdAtMicros != null) 'created_at_micros': createdAtMicros,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalNoteImagesCompanion copyWith({
    Value<String>? id,
    Value<String>? noteId,
    Value<Uint8List?>? bytes,
    Value<bool>? uploaded,
    Value<int>? createdAtMicros,
    Value<int>? rowid,
  }) {
    return LocalNoteImagesCompanion(
      id: id ?? this.id,
      noteId: noteId ?? this.noteId,
      bytes: bytes ?? this.bytes,
      uploaded: uploaded ?? this.uploaded,
      createdAtMicros: createdAtMicros ?? this.createdAtMicros,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (noteId.present) {
      map['note_id'] = Variable<String>(noteId.value);
    }
    if (bytes.present) {
      map['bytes'] = Variable<Uint8List>(bytes.value);
    }
    if (uploaded.present) {
      map['uploaded'] = Variable<bool>(uploaded.value);
    }
    if (createdAtMicros.present) {
      map['created_at_micros'] = Variable<int>(createdAtMicros.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalNoteImagesCompanion(')
          ..write('id: $id, ')
          ..write('noteId: $noteId, ')
          ..write('bytes: $bytes, ')
          ..write('uploaded: $uploaded, ')
          ..write('createdAtMicros: $createdAtMicros, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalStudyTasksTable extends LocalStudyTasks
    with TableInfo<$LocalStudyTasksTable, LocalStudyTask> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalStudyTasksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, title, createdAt, completedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_study_tasks';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalStudyTask> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalStudyTask map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalStudyTask(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
    );
  }

  @override
  $LocalStudyTasksTable createAlias(String alias) {
    return $LocalStudyTasksTable(attachedDatabase, alias);
  }
}

class LocalStudyTask extends DataClass implements Insertable<LocalStudyTask> {
  final String id;
  final String title;
  final DateTime createdAt;
  final DateTime? completedAt;
  const LocalStudyTask({
    required this.id,
    required this.title,
    required this.createdAt,
    this.completedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    return map;
  }

  LocalStudyTasksCompanion toCompanion(bool nullToAbsent) {
    return LocalStudyTasksCompanion(
      id: Value(id),
      title: Value(title),
      createdAt: Value(createdAt),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
    );
  }

  factory LocalStudyTask.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalStudyTask(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
    };
  }

  LocalStudyTask copyWith({
    String? id,
    String? title,
    DateTime? createdAt,
    Value<DateTime?> completedAt = const Value.absent(),
  }) => LocalStudyTask(
    id: id ?? this.id,
    title: title ?? this.title,
    createdAt: createdAt ?? this.createdAt,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
  );
  LocalStudyTask copyWithCompanion(LocalStudyTasksCompanion data) {
    return LocalStudyTask(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalStudyTask(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('createdAt: $createdAt, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, title, createdAt, completedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalStudyTask &&
          other.id == this.id &&
          other.title == this.title &&
          other.createdAt == this.createdAt &&
          other.completedAt == this.completedAt);
}

class LocalStudyTasksCompanion extends UpdateCompanion<LocalStudyTask> {
  final Value<String> id;
  final Value<String> title;
  final Value<DateTime> createdAt;
  final Value<DateTime?> completedAt;
  final Value<int> rowid;
  const LocalStudyTasksCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalStudyTasksCompanion.insert({
    required String id,
    required String title,
    required DateTime createdAt,
    this.completedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       createdAt = Value(createdAt);
  static Insertable<LocalStudyTask> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? completedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (createdAt != null) 'created_at': createdAt,
      if (completedAt != null) 'completed_at': completedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalStudyTasksCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<DateTime>? createdAt,
    Value<DateTime?>? completedAt,
    Value<int>? rowid,
  }) {
    return LocalStudyTasksCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalStudyTasksCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('createdAt: $createdAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalStudySessionsTable extends LocalStudySessions
    with TableInfo<$LocalStudySessionsTable, LocalStudySession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalStudySessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weekdayMaskMeta = const VerificationMeta(
    'weekdayMask',
  );
  @override
  late final GeneratedColumn<int> weekdayMask = GeneratedColumn<int>(
    'weekday_mask',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startMinuteMeta = const VerificationMeta(
    'startMinute',
  );
  @override
  late final GeneratedColumn<int> startMinute = GeneratedColumn<int>(
    'start_minute',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endMinuteMeta = const VerificationMeta(
    'endMinute',
  );
  @override
  late final GeneratedColumn<int> endMinute = GeneratedColumn<int>(
    'end_minute',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _detailsMeta = const VerificationMeta(
    'details',
  );
  @override
  late final GeneratedColumn<String> details = GeneratedColumn<String>(
    'details',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    weekdayMask,
    startMinute,
    endMinute,
    details,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_study_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalStudySession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('weekday_mask')) {
      context.handle(
        _weekdayMaskMeta,
        weekdayMask.isAcceptableOrUnknown(
          data['weekday_mask']!,
          _weekdayMaskMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_weekdayMaskMeta);
    }
    if (data.containsKey('start_minute')) {
      context.handle(
        _startMinuteMeta,
        startMinute.isAcceptableOrUnknown(
          data['start_minute']!,
          _startMinuteMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startMinuteMeta);
    }
    if (data.containsKey('end_minute')) {
      context.handle(
        _endMinuteMeta,
        endMinute.isAcceptableOrUnknown(data['end_minute']!, _endMinuteMeta),
      );
    } else if (isInserting) {
      context.missing(_endMinuteMeta);
    }
    if (data.containsKey('details')) {
      context.handle(
        _detailsMeta,
        details.isAcceptableOrUnknown(data['details']!, _detailsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalStudySession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalStudySession(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      weekdayMask: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekday_mask'],
      )!,
      startMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_minute'],
      )!,
      endMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_minute'],
      )!,
      details: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}details'],
      )!,
    );
  }

  @override
  $LocalStudySessionsTable createAlias(String alias) {
    return $LocalStudySessionsTable(attachedDatabase, alias);
  }
}

class LocalStudySession extends DataClass
    implements Insertable<LocalStudySession> {
  final String id;
  final String title;
  final int weekdayMask;
  final int startMinute;
  final int endMinute;
  final String details;
  const LocalStudySession({
    required this.id,
    required this.title,
    required this.weekdayMask,
    required this.startMinute,
    required this.endMinute,
    required this.details,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['weekday_mask'] = Variable<int>(weekdayMask);
    map['start_minute'] = Variable<int>(startMinute);
    map['end_minute'] = Variable<int>(endMinute);
    map['details'] = Variable<String>(details);
    return map;
  }

  LocalStudySessionsCompanion toCompanion(bool nullToAbsent) {
    return LocalStudySessionsCompanion(
      id: Value(id),
      title: Value(title),
      weekdayMask: Value(weekdayMask),
      startMinute: Value(startMinute),
      endMinute: Value(endMinute),
      details: Value(details),
    );
  }

  factory LocalStudySession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalStudySession(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      weekdayMask: serializer.fromJson<int>(json['weekdayMask']),
      startMinute: serializer.fromJson<int>(json['startMinute']),
      endMinute: serializer.fromJson<int>(json['endMinute']),
      details: serializer.fromJson<String>(json['details']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'weekdayMask': serializer.toJson<int>(weekdayMask),
      'startMinute': serializer.toJson<int>(startMinute),
      'endMinute': serializer.toJson<int>(endMinute),
      'details': serializer.toJson<String>(details),
    };
  }

  LocalStudySession copyWith({
    String? id,
    String? title,
    int? weekdayMask,
    int? startMinute,
    int? endMinute,
    String? details,
  }) => LocalStudySession(
    id: id ?? this.id,
    title: title ?? this.title,
    weekdayMask: weekdayMask ?? this.weekdayMask,
    startMinute: startMinute ?? this.startMinute,
    endMinute: endMinute ?? this.endMinute,
    details: details ?? this.details,
  );
  LocalStudySession copyWithCompanion(LocalStudySessionsCompanion data) {
    return LocalStudySession(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      weekdayMask: data.weekdayMask.present
          ? data.weekdayMask.value
          : this.weekdayMask,
      startMinute: data.startMinute.present
          ? data.startMinute.value
          : this.startMinute,
      endMinute: data.endMinute.present ? data.endMinute.value : this.endMinute,
      details: data.details.present ? data.details.value : this.details,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalStudySession(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('weekdayMask: $weekdayMask, ')
          ..write('startMinute: $startMinute, ')
          ..write('endMinute: $endMinute, ')
          ..write('details: $details')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, title, weekdayMask, startMinute, endMinute, details);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalStudySession &&
          other.id == this.id &&
          other.title == this.title &&
          other.weekdayMask == this.weekdayMask &&
          other.startMinute == this.startMinute &&
          other.endMinute == this.endMinute &&
          other.details == this.details);
}

class LocalStudySessionsCompanion extends UpdateCompanion<LocalStudySession> {
  final Value<String> id;
  final Value<String> title;
  final Value<int> weekdayMask;
  final Value<int> startMinute;
  final Value<int> endMinute;
  final Value<String> details;
  final Value<int> rowid;
  const LocalStudySessionsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.weekdayMask = const Value.absent(),
    this.startMinute = const Value.absent(),
    this.endMinute = const Value.absent(),
    this.details = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalStudySessionsCompanion.insert({
    required String id,
    required String title,
    required int weekdayMask,
    required int startMinute,
    required int endMinute,
    this.details = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       weekdayMask = Value(weekdayMask),
       startMinute = Value(startMinute),
       endMinute = Value(endMinute);
  static Insertable<LocalStudySession> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<int>? weekdayMask,
    Expression<int>? startMinute,
    Expression<int>? endMinute,
    Expression<String>? details,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (weekdayMask != null) 'weekday_mask': weekdayMask,
      if (startMinute != null) 'start_minute': startMinute,
      if (endMinute != null) 'end_minute': endMinute,
      if (details != null) 'details': details,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalStudySessionsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<int>? weekdayMask,
    Value<int>? startMinute,
    Value<int>? endMinute,
    Value<String>? details,
    Value<int>? rowid,
  }) {
    return LocalStudySessionsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      weekdayMask: weekdayMask ?? this.weekdayMask,
      startMinute: startMinute ?? this.startMinute,
      endMinute: endMinute ?? this.endMinute,
      details: details ?? this.details,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (weekdayMask.present) {
      map['weekday_mask'] = Variable<int>(weekdayMask.value);
    }
    if (startMinute.present) {
      map['start_minute'] = Variable<int>(startMinute.value);
    }
    if (endMinute.present) {
      map['end_minute'] = Variable<int>(endMinute.value);
    }
    if (details.present) {
      map['details'] = Variable<String>(details.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalStudySessionsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('weekdayMask: $weekdayMask, ')
          ..write('startMinute: $startMinute, ')
          ..write('endMinute: $endMinute, ')
          ..write('details: $details, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$StudyDatabase extends GeneratedDatabase {
  _$StudyDatabase(QueryExecutor e) : super(e);
  $StudyDatabaseManager get managers => $StudyDatabaseManager(this);
  late final $LocalSubjectsTable localSubjects = $LocalSubjectsTable(this);
  late final $LocalNotesTable localNotes = $LocalNotesTable(this);
  late final $LocalQuizzesTable localQuizzes = $LocalQuizzesTable(this);
  late final $LocalQuizAttemptsTable localQuizAttempts =
      $LocalQuizAttemptsTable(this);
  late final $LocalProfilesTable localProfiles = $LocalProfilesTable(this);
  late final $LocalFlashcardsTable localFlashcards = $LocalFlashcardsTable(
    this,
  );
  late final $SyncChangesTable syncChanges = $SyncChangesTable(this);
  late final $SyncImportGuardTable syncImportGuard = $SyncImportGuardTable(
    this,
  );
  late final $LocalNoteResolutionsTable localNoteResolutions =
      $LocalNoteResolutionsTable(this);
  late final $LocalNoteImagesTable localNoteImages = $LocalNoteImagesTable(
    this,
  );
  late final $LocalStudyTasksTable localStudyTasks = $LocalStudyTasksTable(
    this,
  );
  late final $LocalStudySessionsTable localStudySessions =
      $LocalStudySessionsTable(this);
  late final Index localNotesSubjectId = Index(
    'local_notes_subject_id',
    'CREATE INDEX local_notes_subject_id ON local_notes (subject_id)',
  );
  late final Index localAttemptsQuizId = Index(
    'local_attempts_quiz_id',
    'CREATE INDEX local_attempts_quiz_id ON local_quiz_attempts (quiz_id)',
  );
  late final Index localNoteImagesNoteId = Index(
    'local_note_images_note_id',
    'CREATE INDEX local_note_images_note_id ON local_note_images (note_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    localSubjects,
    localNotes,
    localQuizzes,
    localQuizAttempts,
    localProfiles,
    localFlashcards,
    syncChanges,
    syncImportGuard,
    localNoteResolutions,
    localNoteImages,
    localStudyTasks,
    localStudySessions,
    localNotesSubjectId,
    localAttemptsQuizId,
    localNoteImagesNoteId,
  ];
}

typedef $$LocalSubjectsTableCreateCompanionBuilder =
    LocalSubjectsCompanion Function({
      required String id,
      required String name,
      required String description,
      required String progressText,
      required double mastery,
      Value<int> rowid,
    });
typedef $$LocalSubjectsTableUpdateCompanionBuilder =
    LocalSubjectsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> description,
      Value<String> progressText,
      Value<double> mastery,
      Value<int> rowid,
    });

final class $$LocalSubjectsTableReferences
    extends BaseReferences<_$StudyDatabase, $LocalSubjectsTable, LocalSubject> {
  $$LocalSubjectsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$LocalNotesTable, List<LocalNote>>
  _localNotesRefsTable(_$StudyDatabase db) => MultiTypedResultKey.fromTable(
    db.localNotes,
    aliasName: 'local_subjects__id__local_notes__subject_id',
  );

  $$LocalNotesTableProcessedTableManager get localNotesRefs {
    final manager = $$LocalNotesTableTableManager(
      $_db,
      $_db.localNotes,
    ).filter((f) => f.subjectId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_localNotesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$LocalSubjectsTableFilterComposer
    extends Composer<_$StudyDatabase, $LocalSubjectsTable> {
  $$LocalSubjectsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get progressText => $composableBuilder(
    column: $table.progressText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get mastery => $composableBuilder(
    column: $table.mastery,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> localNotesRefs(
    Expression<bool> Function($$LocalNotesTableFilterComposer f) f,
  ) {
    final $$LocalNotesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.localNotes,
      getReferencedColumn: (t) => t.subjectId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalNotesTableFilterComposer(
            $db: $db,
            $table: $db.localNotes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LocalSubjectsTableOrderingComposer
    extends Composer<_$StudyDatabase, $LocalSubjectsTable> {
  $$LocalSubjectsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get progressText => $composableBuilder(
    column: $table.progressText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get mastery => $composableBuilder(
    column: $table.mastery,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalSubjectsTableAnnotationComposer
    extends Composer<_$StudyDatabase, $LocalSubjectsTable> {
  $$LocalSubjectsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get progressText => $composableBuilder(
    column: $table.progressText,
    builder: (column) => column,
  );

  GeneratedColumn<double> get mastery =>
      $composableBuilder(column: $table.mastery, builder: (column) => column);

  Expression<T> localNotesRefs<T extends Object>(
    Expression<T> Function($$LocalNotesTableAnnotationComposer a) f,
  ) {
    final $$LocalNotesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.localNotes,
      getReferencedColumn: (t) => t.subjectId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalNotesTableAnnotationComposer(
            $db: $db,
            $table: $db.localNotes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LocalSubjectsTableTableManager
    extends
        RootTableManager<
          _$StudyDatabase,
          $LocalSubjectsTable,
          LocalSubject,
          $$LocalSubjectsTableFilterComposer,
          $$LocalSubjectsTableOrderingComposer,
          $$LocalSubjectsTableAnnotationComposer,
          $$LocalSubjectsTableCreateCompanionBuilder,
          $$LocalSubjectsTableUpdateCompanionBuilder,
          (LocalSubject, $$LocalSubjectsTableReferences),
          LocalSubject,
          PrefetchHooks Function({bool localNotesRefs})
        > {
  $$LocalSubjectsTableTableManager(
    _$StudyDatabase db,
    $LocalSubjectsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalSubjectsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalSubjectsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalSubjectsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> progressText = const Value.absent(),
                Value<double> mastery = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalSubjectsCompanion(
                id: id,
                name: name,
                description: description,
                progressText: progressText,
                mastery: mastery,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String description,
                required String progressText,
                required double mastery,
                Value<int> rowid = const Value.absent(),
              }) => LocalSubjectsCompanion.insert(
                id: id,
                name: name,
                description: description,
                progressText: progressText,
                mastery: mastery,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalSubjectsTable, LocalSubject>(table),
                  $$LocalSubjectsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({localNotesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (localNotesRefs) db.localNotes],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (localNotesRefs)
                    await $_getPrefetchedDataByColumns<
                      LocalSubject,
                      $LocalSubjectsTable,
                      LocalNote,
                      $LocalNotesTable
                    >(
                      currentTable: table,
                      referencedTable: $$LocalSubjectsTableReferences
                          ._localNotesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$LocalSubjectsTableReferences(
                            db,
                            table,
                            p0,
                          ).localNotesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'subject_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$LocalSubjectsTableProcessedTableManager =
    ProcessedTableManager<
      _$StudyDatabase,
      $LocalSubjectsTable,
      LocalSubject,
      $$LocalSubjectsTableFilterComposer,
      $$LocalSubjectsTableOrderingComposer,
      $$LocalSubjectsTableAnnotationComposer,
      $$LocalSubjectsTableCreateCompanionBuilder,
      $$LocalSubjectsTableUpdateCompanionBuilder,
      (LocalSubject, $$LocalSubjectsTableReferences),
      LocalSubject,
      PrefetchHooks Function({bool localNotesRefs})
    >;
typedef $$LocalNotesTableCreateCompanionBuilder =
    LocalNotesCompanion Function({
      required String id,
      required String subjectId,
      required String title,
      required String content,
      required String keyTakeaway,
      required int updatedAtMicros,
      Value<bool> isSynced,
      Value<String?> cloudVersion,
      Value<String?> conflictOf,
      Value<int> rowid,
    });
typedef $$LocalNotesTableUpdateCompanionBuilder =
    LocalNotesCompanion Function({
      Value<String> id,
      Value<String> subjectId,
      Value<String> title,
      Value<String> content,
      Value<String> keyTakeaway,
      Value<int> updatedAtMicros,
      Value<bool> isSynced,
      Value<String?> cloudVersion,
      Value<String?> conflictOf,
      Value<int> rowid,
    });

final class $$LocalNotesTableReferences
    extends BaseReferences<_$StudyDatabase, $LocalNotesTable, LocalNote> {
  $$LocalNotesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $LocalSubjectsTable _subjectIdTable(_$StudyDatabase db) => db
      .localSubjects
      .createAlias('local_notes__subject_id__local_subjects__id');

  $$LocalSubjectsTableProcessedTableManager get subjectId {
    final $_column = $_itemColumn<String>('subject_id')!;

    final manager = $$LocalSubjectsTableTableManager(
      $_db,
      $_db.localSubjects,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_subjectIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LocalNotesTableFilterComposer
    extends Composer<_$StudyDatabase, $LocalNotesTable> {
  $$LocalNotesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get keyTakeaway => $composableBuilder(
    column: $table.keyTakeaway,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMicros => $composableBuilder(
    column: $table.updatedAtMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isSynced => $composableBuilder(
    column: $table.isSynced,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cloudVersion => $composableBuilder(
    column: $table.cloudVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get conflictOf => $composableBuilder(
    column: $table.conflictOf,
    builder: (column) => ColumnFilters(column),
  );

  $$LocalSubjectsTableFilterComposer get subjectId {
    final $$LocalSubjectsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.subjectId,
      referencedTable: $db.localSubjects,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalSubjectsTableFilterComposer(
            $db: $db,
            $table: $db.localSubjects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LocalNotesTableOrderingComposer
    extends Composer<_$StudyDatabase, $LocalNotesTable> {
  $$LocalNotesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get keyTakeaway => $composableBuilder(
    column: $table.keyTakeaway,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMicros => $composableBuilder(
    column: $table.updatedAtMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isSynced => $composableBuilder(
    column: $table.isSynced,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cloudVersion => $composableBuilder(
    column: $table.cloudVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get conflictOf => $composableBuilder(
    column: $table.conflictOf,
    builder: (column) => ColumnOrderings(column),
  );

  $$LocalSubjectsTableOrderingComposer get subjectId {
    final $$LocalSubjectsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.subjectId,
      referencedTable: $db.localSubjects,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalSubjectsTableOrderingComposer(
            $db: $db,
            $table: $db.localSubjects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LocalNotesTableAnnotationComposer
    extends Composer<_$StudyDatabase, $LocalNotesTable> {
  $$LocalNotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get keyTakeaway => $composableBuilder(
    column: $table.keyTakeaway,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtMicros => $composableBuilder(
    column: $table.updatedAtMicros,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isSynced =>
      $composableBuilder(column: $table.isSynced, builder: (column) => column);

  GeneratedColumn<String> get cloudVersion => $composableBuilder(
    column: $table.cloudVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get conflictOf => $composableBuilder(
    column: $table.conflictOf,
    builder: (column) => column,
  );

  $$LocalSubjectsTableAnnotationComposer get subjectId {
    final $$LocalSubjectsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.subjectId,
      referencedTable: $db.localSubjects,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalSubjectsTableAnnotationComposer(
            $db: $db,
            $table: $db.localSubjects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LocalNotesTableTableManager
    extends
        RootTableManager<
          _$StudyDatabase,
          $LocalNotesTable,
          LocalNote,
          $$LocalNotesTableFilterComposer,
          $$LocalNotesTableOrderingComposer,
          $$LocalNotesTableAnnotationComposer,
          $$LocalNotesTableCreateCompanionBuilder,
          $$LocalNotesTableUpdateCompanionBuilder,
          (LocalNote, $$LocalNotesTableReferences),
          LocalNote,
          PrefetchHooks Function({bool subjectId})
        > {
  $$LocalNotesTableTableManager(_$StudyDatabase db, $LocalNotesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalNotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalNotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalNotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> subjectId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<String> keyTakeaway = const Value.absent(),
                Value<int> updatedAtMicros = const Value.absent(),
                Value<bool> isSynced = const Value.absent(),
                Value<String?> cloudVersion = const Value.absent(),
                Value<String?> conflictOf = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalNotesCompanion(
                id: id,
                subjectId: subjectId,
                title: title,
                content: content,
                keyTakeaway: keyTakeaway,
                updatedAtMicros: updatedAtMicros,
                isSynced: isSynced,
                cloudVersion: cloudVersion,
                conflictOf: conflictOf,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String subjectId,
                required String title,
                required String content,
                required String keyTakeaway,
                required int updatedAtMicros,
                Value<bool> isSynced = const Value.absent(),
                Value<String?> cloudVersion = const Value.absent(),
                Value<String?> conflictOf = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalNotesCompanion.insert(
                id: id,
                subjectId: subjectId,
                title: title,
                content: content,
                keyTakeaway: keyTakeaway,
                updatedAtMicros: updatedAtMicros,
                isSynced: isSynced,
                cloudVersion: cloudVersion,
                conflictOf: conflictOf,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalNotesTable, LocalNote>(table),
                  $$LocalNotesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({subjectId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (subjectId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.subjectId,
                                referencedTable: $$LocalNotesTableReferences
                                    ._subjectIdTable(db),
                                referencedColumn: $$LocalNotesTableReferences
                                    ._subjectIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$LocalNotesTableProcessedTableManager =
    ProcessedTableManager<
      _$StudyDatabase,
      $LocalNotesTable,
      LocalNote,
      $$LocalNotesTableFilterComposer,
      $$LocalNotesTableOrderingComposer,
      $$LocalNotesTableAnnotationComposer,
      $$LocalNotesTableCreateCompanionBuilder,
      $$LocalNotesTableUpdateCompanionBuilder,
      (LocalNote, $$LocalNotesTableReferences),
      LocalNote,
      PrefetchHooks Function({bool subjectId})
    >;
typedef $$LocalQuizzesTableCreateCompanionBuilder =
    LocalQuizzesCompanion Function({
      required String id,
      required String title,
      required String subjectName,
      Value<String?> subjectId,
      required String difficulty,
      required String questionsJson,
      required int createdAtMicros,
      Value<int> rowid,
    });
typedef $$LocalQuizzesTableUpdateCompanionBuilder =
    LocalQuizzesCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String> subjectName,
      Value<String?> subjectId,
      Value<String> difficulty,
      Value<String> questionsJson,
      Value<int> createdAtMicros,
      Value<int> rowid,
    });

final class $$LocalQuizzesTableReferences
    extends BaseReferences<_$StudyDatabase, $LocalQuizzesTable, LocalQuiz> {
  $$LocalQuizzesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$LocalQuizAttemptsTable, List<LocalQuizAttempt>>
  _localQuizAttemptsRefsTable(_$StudyDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.localQuizAttempts,
        aliasName: 'local_quizzes__id__local_quiz_attempts__quiz_id',
      );

  $$LocalQuizAttemptsTableProcessedTableManager get localQuizAttemptsRefs {
    final manager = $$LocalQuizAttemptsTableTableManager(
      $_db,
      $_db.localQuizAttempts,
    ).filter((f) => f.quizId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _localQuizAttemptsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$LocalQuizzesTableFilterComposer
    extends Composer<_$StudyDatabase, $LocalQuizzesTable> {
  $$LocalQuizzesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subjectName => $composableBuilder(
    column: $table.subjectName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subjectId => $composableBuilder(
    column: $table.subjectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get questionsJson => $composableBuilder(
    column: $table.questionsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> localQuizAttemptsRefs(
    Expression<bool> Function($$LocalQuizAttemptsTableFilterComposer f) f,
  ) {
    final $$LocalQuizAttemptsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.localQuizAttempts,
      getReferencedColumn: (t) => t.quizId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalQuizAttemptsTableFilterComposer(
            $db: $db,
            $table: $db.localQuizAttempts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LocalQuizzesTableOrderingComposer
    extends Composer<_$StudyDatabase, $LocalQuizzesTable> {
  $$LocalQuizzesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subjectName => $composableBuilder(
    column: $table.subjectName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subjectId => $composableBuilder(
    column: $table.subjectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get questionsJson => $composableBuilder(
    column: $table.questionsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalQuizzesTableAnnotationComposer
    extends Composer<_$StudyDatabase, $LocalQuizzesTable> {
  $$LocalQuizzesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get subjectName => $composableBuilder(
    column: $table.subjectName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get subjectId =>
      $composableBuilder(column: $table.subjectId, builder: (column) => column);

  GeneratedColumn<String> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => column,
  );

  GeneratedColumn<String> get questionsJson => $composableBuilder(
    column: $table.questionsJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => column,
  );

  Expression<T> localQuizAttemptsRefs<T extends Object>(
    Expression<T> Function($$LocalQuizAttemptsTableAnnotationComposer a) f,
  ) {
    final $$LocalQuizAttemptsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.localQuizAttempts,
          getReferencedColumn: (t) => t.quizId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$LocalQuizAttemptsTableAnnotationComposer(
                $db: $db,
                $table: $db.localQuizAttempts,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$LocalQuizzesTableTableManager
    extends
        RootTableManager<
          _$StudyDatabase,
          $LocalQuizzesTable,
          LocalQuiz,
          $$LocalQuizzesTableFilterComposer,
          $$LocalQuizzesTableOrderingComposer,
          $$LocalQuizzesTableAnnotationComposer,
          $$LocalQuizzesTableCreateCompanionBuilder,
          $$LocalQuizzesTableUpdateCompanionBuilder,
          (LocalQuiz, $$LocalQuizzesTableReferences),
          LocalQuiz,
          PrefetchHooks Function({bool localQuizAttemptsRefs})
        > {
  $$LocalQuizzesTableTableManager(_$StudyDatabase db, $LocalQuizzesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalQuizzesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalQuizzesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalQuizzesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> subjectName = const Value.absent(),
                Value<String?> subjectId = const Value.absent(),
                Value<String> difficulty = const Value.absent(),
                Value<String> questionsJson = const Value.absent(),
                Value<int> createdAtMicros = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalQuizzesCompanion(
                id: id,
                title: title,
                subjectName: subjectName,
                subjectId: subjectId,
                difficulty: difficulty,
                questionsJson: questionsJson,
                createdAtMicros: createdAtMicros,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required String subjectName,
                Value<String?> subjectId = const Value.absent(),
                required String difficulty,
                required String questionsJson,
                required int createdAtMicros,
                Value<int> rowid = const Value.absent(),
              }) => LocalQuizzesCompanion.insert(
                id: id,
                title: title,
                subjectName: subjectName,
                subjectId: subjectId,
                difficulty: difficulty,
                questionsJson: questionsJson,
                createdAtMicros: createdAtMicros,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalQuizzesTable, LocalQuiz>(table),
                  $$LocalQuizzesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({localQuizAttemptsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (localQuizAttemptsRefs) db.localQuizAttempts,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (localQuizAttemptsRefs)
                    await $_getPrefetchedDataByColumns<
                      LocalQuiz,
                      $LocalQuizzesTable,
                      LocalQuizAttempt,
                      $LocalQuizAttemptsTable
                    >(
                      currentTable: table,
                      referencedTable: $$LocalQuizzesTableReferences
                          ._localQuizAttemptsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$LocalQuizzesTableReferences(
                            db,
                            table,
                            p0,
                          ).localQuizAttemptsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'quiz_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$LocalQuizzesTableProcessedTableManager =
    ProcessedTableManager<
      _$StudyDatabase,
      $LocalQuizzesTable,
      LocalQuiz,
      $$LocalQuizzesTableFilterComposer,
      $$LocalQuizzesTableOrderingComposer,
      $$LocalQuizzesTableAnnotationComposer,
      $$LocalQuizzesTableCreateCompanionBuilder,
      $$LocalQuizzesTableUpdateCompanionBuilder,
      (LocalQuiz, $$LocalQuizzesTableReferences),
      LocalQuiz,
      PrefetchHooks Function({bool localQuizAttemptsRefs})
    >;
typedef $$LocalQuizAttemptsTableCreateCompanionBuilder =
    LocalQuizAttemptsCompanion Function({
      required String id,
      required String quizId,
      required int score,
      required int durationSeconds,
      required int completedAtMicros,
      required String answersJson,
      Value<int> rowid,
    });
typedef $$LocalQuizAttemptsTableUpdateCompanionBuilder =
    LocalQuizAttemptsCompanion Function({
      Value<String> id,
      Value<String> quizId,
      Value<int> score,
      Value<int> durationSeconds,
      Value<int> completedAtMicros,
      Value<String> answersJson,
      Value<int> rowid,
    });

final class $$LocalQuizAttemptsTableReferences
    extends
        BaseReferences<
          _$StudyDatabase,
          $LocalQuizAttemptsTable,
          LocalQuizAttempt
        > {
  $$LocalQuizAttemptsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $LocalQuizzesTable _quizIdTable(_$StudyDatabase db) => db.localQuizzes
      .createAlias('local_quiz_attempts__quiz_id__local_quizzes__id');

  $$LocalQuizzesTableProcessedTableManager get quizId {
    final $_column = $_itemColumn<String>('quiz_id')!;

    final manager = $$LocalQuizzesTableTableManager(
      $_db,
      $_db.localQuizzes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_quizIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LocalQuizAttemptsTableFilterComposer
    extends Composer<_$StudyDatabase, $LocalQuizAttemptsTable> {
  $$LocalQuizAttemptsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get completedAtMicros => $composableBuilder(
    column: $table.completedAtMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get answersJson => $composableBuilder(
    column: $table.answersJson,
    builder: (column) => ColumnFilters(column),
  );

  $$LocalQuizzesTableFilterComposer get quizId {
    final $$LocalQuizzesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.quizId,
      referencedTable: $db.localQuizzes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalQuizzesTableFilterComposer(
            $db: $db,
            $table: $db.localQuizzes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LocalQuizAttemptsTableOrderingComposer
    extends Composer<_$StudyDatabase, $LocalQuizAttemptsTable> {
  $$LocalQuizAttemptsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get completedAtMicros => $composableBuilder(
    column: $table.completedAtMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get answersJson => $composableBuilder(
    column: $table.answersJson,
    builder: (column) => ColumnOrderings(column),
  );

  $$LocalQuizzesTableOrderingComposer get quizId {
    final $$LocalQuizzesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.quizId,
      referencedTable: $db.localQuizzes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalQuizzesTableOrderingComposer(
            $db: $db,
            $table: $db.localQuizzes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LocalQuizAttemptsTableAnnotationComposer
    extends Composer<_$StudyDatabase, $LocalQuizAttemptsTable> {
  $$LocalQuizAttemptsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get score =>
      $composableBuilder(column: $table.score, builder: (column) => column);

  GeneratedColumn<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<int> get completedAtMicros => $composableBuilder(
    column: $table.completedAtMicros,
    builder: (column) => column,
  );

  GeneratedColumn<String> get answersJson => $composableBuilder(
    column: $table.answersJson,
    builder: (column) => column,
  );

  $$LocalQuizzesTableAnnotationComposer get quizId {
    final $$LocalQuizzesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.quizId,
      referencedTable: $db.localQuizzes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalQuizzesTableAnnotationComposer(
            $db: $db,
            $table: $db.localQuizzes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LocalQuizAttemptsTableTableManager
    extends
        RootTableManager<
          _$StudyDatabase,
          $LocalQuizAttemptsTable,
          LocalQuizAttempt,
          $$LocalQuizAttemptsTableFilterComposer,
          $$LocalQuizAttemptsTableOrderingComposer,
          $$LocalQuizAttemptsTableAnnotationComposer,
          $$LocalQuizAttemptsTableCreateCompanionBuilder,
          $$LocalQuizAttemptsTableUpdateCompanionBuilder,
          (LocalQuizAttempt, $$LocalQuizAttemptsTableReferences),
          LocalQuizAttempt,
          PrefetchHooks Function({bool quizId})
        > {
  $$LocalQuizAttemptsTableTableManager(
    _$StudyDatabase db,
    $LocalQuizAttemptsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalQuizAttemptsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalQuizAttemptsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalQuizAttemptsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> quizId = const Value.absent(),
                Value<int> score = const Value.absent(),
                Value<int> durationSeconds = const Value.absent(),
                Value<int> completedAtMicros = const Value.absent(),
                Value<String> answersJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalQuizAttemptsCompanion(
                id: id,
                quizId: quizId,
                score: score,
                durationSeconds: durationSeconds,
                completedAtMicros: completedAtMicros,
                answersJson: answersJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String quizId,
                required int score,
                required int durationSeconds,
                required int completedAtMicros,
                required String answersJson,
                Value<int> rowid = const Value.absent(),
              }) => LocalQuizAttemptsCompanion.insert(
                id: id,
                quizId: quizId,
                score: score,
                durationSeconds: durationSeconds,
                completedAtMicros: completedAtMicros,
                answersJson: answersJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalQuizAttemptsTable, LocalQuizAttempt>(table),
                  $$LocalQuizAttemptsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({quizId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (quizId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.quizId,
                                referencedTable:
                                    $$LocalQuizAttemptsTableReferences
                                        ._quizIdTable(db),
                                referencedColumn:
                                    $$LocalQuizAttemptsTableReferences
                                        ._quizIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$LocalQuizAttemptsTableProcessedTableManager =
    ProcessedTableManager<
      _$StudyDatabase,
      $LocalQuizAttemptsTable,
      LocalQuizAttempt,
      $$LocalQuizAttemptsTableFilterComposer,
      $$LocalQuizAttemptsTableOrderingComposer,
      $$LocalQuizAttemptsTableAnnotationComposer,
      $$LocalQuizAttemptsTableCreateCompanionBuilder,
      $$LocalQuizAttemptsTableUpdateCompanionBuilder,
      (LocalQuizAttempt, $$LocalQuizAttemptsTableReferences),
      LocalQuizAttempt,
      PrefetchHooks Function({bool quizId})
    >;
typedef $$LocalProfilesTableCreateCompanionBuilder =
    LocalProfilesCompanion Function({
      Value<int> id,
      Value<String?> name,
      Value<String?> goal,
    });
typedef $$LocalProfilesTableUpdateCompanionBuilder =
    LocalProfilesCompanion Function({
      Value<int> id,
      Value<String?> name,
      Value<String?> goal,
    });

class $$LocalProfilesTableFilterComposer
    extends Composer<_$StudyDatabase, $LocalProfilesTable> {
  $$LocalProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get goal => $composableBuilder(
    column: $table.goal,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalProfilesTableOrderingComposer
    extends Composer<_$StudyDatabase, $LocalProfilesTable> {
  $$LocalProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get goal => $composableBuilder(
    column: $table.goal,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalProfilesTableAnnotationComposer
    extends Composer<_$StudyDatabase, $LocalProfilesTable> {
  $$LocalProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get goal =>
      $composableBuilder(column: $table.goal, builder: (column) => column);
}

class $$LocalProfilesTableTableManager
    extends
        RootTableManager<
          _$StudyDatabase,
          $LocalProfilesTable,
          LocalProfile,
          $$LocalProfilesTableFilterComposer,
          $$LocalProfilesTableOrderingComposer,
          $$LocalProfilesTableAnnotationComposer,
          $$LocalProfilesTableCreateCompanionBuilder,
          $$LocalProfilesTableUpdateCompanionBuilder,
          (
            LocalProfile,
            BaseReferences<_$StudyDatabase, $LocalProfilesTable, LocalProfile>,
          ),
          LocalProfile,
          PrefetchHooks Function()
        > {
  $$LocalProfilesTableTableManager(
    _$StudyDatabase db,
    $LocalProfilesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> name = const Value.absent(),
                Value<String?> goal = const Value.absent(),
              }) => LocalProfilesCompanion(id: id, name: name, goal: goal),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> name = const Value.absent(),
                Value<String?> goal = const Value.absent(),
              }) =>
                  LocalProfilesCompanion.insert(id: id, name: name, goal: goal),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalProfilesTable, LocalProfile>(table),
                  BaseReferences<
                    _$StudyDatabase,
                    $LocalProfilesTable,
                    LocalProfile
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$StudyDatabase,
      $LocalProfilesTable,
      LocalProfile,
      $$LocalProfilesTableFilterComposer,
      $$LocalProfilesTableOrderingComposer,
      $$LocalProfilesTableAnnotationComposer,
      $$LocalProfilesTableCreateCompanionBuilder,
      $$LocalProfilesTableUpdateCompanionBuilder,
      (
        LocalProfile,
        BaseReferences<_$StudyDatabase, $LocalProfilesTable, LocalProfile>,
      ),
      LocalProfile,
      PrefetchHooks Function()
    >;
typedef $$LocalFlashcardsTableCreateCompanionBuilder =
    LocalFlashcardsCompanion Function({
      required String id,
      required String deckName,
      required String front,
      required String back,
      required String example,
      Value<String> memoryRating,
      Value<int> rowid,
    });
typedef $$LocalFlashcardsTableUpdateCompanionBuilder =
    LocalFlashcardsCompanion Function({
      Value<String> id,
      Value<String> deckName,
      Value<String> front,
      Value<String> back,
      Value<String> example,
      Value<String> memoryRating,
      Value<int> rowid,
    });

class $$LocalFlashcardsTableFilterComposer
    extends Composer<_$StudyDatabase, $LocalFlashcardsTable> {
  $$LocalFlashcardsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deckName => $composableBuilder(
    column: $table.deckName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get front => $composableBuilder(
    column: $table.front,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get back => $composableBuilder(
    column: $table.back,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get example => $composableBuilder(
    column: $table.example,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get memoryRating => $composableBuilder(
    column: $table.memoryRating,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalFlashcardsTableOrderingComposer
    extends Composer<_$StudyDatabase, $LocalFlashcardsTable> {
  $$LocalFlashcardsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deckName => $composableBuilder(
    column: $table.deckName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get front => $composableBuilder(
    column: $table.front,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get back => $composableBuilder(
    column: $table.back,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get example => $composableBuilder(
    column: $table.example,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get memoryRating => $composableBuilder(
    column: $table.memoryRating,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalFlashcardsTableAnnotationComposer
    extends Composer<_$StudyDatabase, $LocalFlashcardsTable> {
  $$LocalFlashcardsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get deckName =>
      $composableBuilder(column: $table.deckName, builder: (column) => column);

  GeneratedColumn<String> get front =>
      $composableBuilder(column: $table.front, builder: (column) => column);

  GeneratedColumn<String> get back =>
      $composableBuilder(column: $table.back, builder: (column) => column);

  GeneratedColumn<String> get example =>
      $composableBuilder(column: $table.example, builder: (column) => column);

  GeneratedColumn<String> get memoryRating => $composableBuilder(
    column: $table.memoryRating,
    builder: (column) => column,
  );
}

class $$LocalFlashcardsTableTableManager
    extends
        RootTableManager<
          _$StudyDatabase,
          $LocalFlashcardsTable,
          LocalFlashcard,
          $$LocalFlashcardsTableFilterComposer,
          $$LocalFlashcardsTableOrderingComposer,
          $$LocalFlashcardsTableAnnotationComposer,
          $$LocalFlashcardsTableCreateCompanionBuilder,
          $$LocalFlashcardsTableUpdateCompanionBuilder,
          (
            LocalFlashcard,
            BaseReferences<
              _$StudyDatabase,
              $LocalFlashcardsTable,
              LocalFlashcard
            >,
          ),
          LocalFlashcard,
          PrefetchHooks Function()
        > {
  $$LocalFlashcardsTableTableManager(
    _$StudyDatabase db,
    $LocalFlashcardsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalFlashcardsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalFlashcardsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalFlashcardsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> deckName = const Value.absent(),
                Value<String> front = const Value.absent(),
                Value<String> back = const Value.absent(),
                Value<String> example = const Value.absent(),
                Value<String> memoryRating = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalFlashcardsCompanion(
                id: id,
                deckName: deckName,
                front: front,
                back: back,
                example: example,
                memoryRating: memoryRating,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String deckName,
                required String front,
                required String back,
                required String example,
                Value<String> memoryRating = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalFlashcardsCompanion.insert(
                id: id,
                deckName: deckName,
                front: front,
                back: back,
                example: example,
                memoryRating: memoryRating,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalFlashcardsTable, LocalFlashcard>(table),
                  BaseReferences<
                    _$StudyDatabase,
                    $LocalFlashcardsTable,
                    LocalFlashcard
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalFlashcardsTableProcessedTableManager =
    ProcessedTableManager<
      _$StudyDatabase,
      $LocalFlashcardsTable,
      LocalFlashcard,
      $$LocalFlashcardsTableFilterComposer,
      $$LocalFlashcardsTableOrderingComposer,
      $$LocalFlashcardsTableAnnotationComposer,
      $$LocalFlashcardsTableCreateCompanionBuilder,
      $$LocalFlashcardsTableUpdateCompanionBuilder,
      (
        LocalFlashcard,
        BaseReferences<_$StudyDatabase, $LocalFlashcardsTable, LocalFlashcard>,
      ),
      LocalFlashcard,
      PrefetchHooks Function()
    >;
typedef $$SyncChangesTableCreateCompanionBuilder =
    SyncChangesCompanion Function({
      Value<int> revision,
      required String collection,
      required String documentId,
      Value<String?> payload,
      Value<String?> baseVersion,
      Value<String?> mutationId,
    });
typedef $$SyncChangesTableUpdateCompanionBuilder =
    SyncChangesCompanion Function({
      Value<int> revision,
      Value<String> collection,
      Value<String> documentId,
      Value<String?> payload,
      Value<String?> baseVersion,
      Value<String?> mutationId,
    });

class $$SyncChangesTableFilterComposer
    extends Composer<_$StudyDatabase, $SyncChangesTable> {
  $$SyncChangesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get collection => $composableBuilder(
    column: $table.collection,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get documentId => $composableBuilder(
    column: $table.documentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get baseVersion => $composableBuilder(
    column: $table.baseVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mutationId => $composableBuilder(
    column: $table.mutationId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncChangesTableOrderingComposer
    extends Composer<_$StudyDatabase, $SyncChangesTable> {
  $$SyncChangesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get collection => $composableBuilder(
    column: $table.collection,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get documentId => $composableBuilder(
    column: $table.documentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get baseVersion => $composableBuilder(
    column: $table.baseVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mutationId => $composableBuilder(
    column: $table.mutationId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncChangesTableAnnotationComposer
    extends Composer<_$StudyDatabase, $SyncChangesTable> {
  $$SyncChangesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<String> get collection => $composableBuilder(
    column: $table.collection,
    builder: (column) => column,
  );

  GeneratedColumn<String> get documentId => $composableBuilder(
    column: $table.documentId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<String> get baseVersion => $composableBuilder(
    column: $table.baseVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mutationId => $composableBuilder(
    column: $table.mutationId,
    builder: (column) => column,
  );
}

class $$SyncChangesTableTableManager
    extends
        RootTableManager<
          _$StudyDatabase,
          $SyncChangesTable,
          SyncChange,
          $$SyncChangesTableFilterComposer,
          $$SyncChangesTableOrderingComposer,
          $$SyncChangesTableAnnotationComposer,
          $$SyncChangesTableCreateCompanionBuilder,
          $$SyncChangesTableUpdateCompanionBuilder,
          (
            SyncChange,
            BaseReferences<_$StudyDatabase, $SyncChangesTable, SyncChange>,
          ),
          SyncChange,
          PrefetchHooks Function()
        > {
  $$SyncChangesTableTableManager(_$StudyDatabase db, $SyncChangesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncChangesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncChangesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncChangesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> revision = const Value.absent(),
                Value<String> collection = const Value.absent(),
                Value<String> documentId = const Value.absent(),
                Value<String?> payload = const Value.absent(),
                Value<String?> baseVersion = const Value.absent(),
                Value<String?> mutationId = const Value.absent(),
              }) => SyncChangesCompanion(
                revision: revision,
                collection: collection,
                documentId: documentId,
                payload: payload,
                baseVersion: baseVersion,
                mutationId: mutationId,
              ),
          createCompanionCallback:
              ({
                Value<int> revision = const Value.absent(),
                required String collection,
                required String documentId,
                Value<String?> payload = const Value.absent(),
                Value<String?> baseVersion = const Value.absent(),
                Value<String?> mutationId = const Value.absent(),
              }) => SyncChangesCompanion.insert(
                revision: revision,
                collection: collection,
                documentId: documentId,
                payload: payload,
                baseVersion: baseVersion,
                mutationId: mutationId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncChangesTable, SyncChange>(table),
                  BaseReferences<
                    _$StudyDatabase,
                    $SyncChangesTable,
                    SyncChange
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncChangesTableProcessedTableManager =
    ProcessedTableManager<
      _$StudyDatabase,
      $SyncChangesTable,
      SyncChange,
      $$SyncChangesTableFilterComposer,
      $$SyncChangesTableOrderingComposer,
      $$SyncChangesTableAnnotationComposer,
      $$SyncChangesTableCreateCompanionBuilder,
      $$SyncChangesTableUpdateCompanionBuilder,
      (
        SyncChange,
        BaseReferences<_$StudyDatabase, $SyncChangesTable, SyncChange>,
      ),
      SyncChange,
      PrefetchHooks Function()
    >;
typedef $$SyncImportGuardTableCreateCompanionBuilder =
    SyncImportGuardCompanion Function({Value<int> id});
typedef $$SyncImportGuardTableUpdateCompanionBuilder =
    SyncImportGuardCompanion Function({Value<int> id});

class $$SyncImportGuardTableFilterComposer
    extends Composer<_$StudyDatabase, $SyncImportGuardTable> {
  $$SyncImportGuardTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncImportGuardTableOrderingComposer
    extends Composer<_$StudyDatabase, $SyncImportGuardTable> {
  $$SyncImportGuardTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncImportGuardTableAnnotationComposer
    extends Composer<_$StudyDatabase, $SyncImportGuardTable> {
  $$SyncImportGuardTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);
}

class $$SyncImportGuardTableTableManager
    extends
        RootTableManager<
          _$StudyDatabase,
          $SyncImportGuardTable,
          SyncImportGuardData,
          $$SyncImportGuardTableFilterComposer,
          $$SyncImportGuardTableOrderingComposer,
          $$SyncImportGuardTableAnnotationComposer,
          $$SyncImportGuardTableCreateCompanionBuilder,
          $$SyncImportGuardTableUpdateCompanionBuilder,
          (
            SyncImportGuardData,
            BaseReferences<
              _$StudyDatabase,
              $SyncImportGuardTable,
              SyncImportGuardData
            >,
          ),
          SyncImportGuardData,
          PrefetchHooks Function()
        > {
  $$SyncImportGuardTableTableManager(
    _$StudyDatabase db,
    $SyncImportGuardTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncImportGuardTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncImportGuardTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncImportGuardTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({Value<int> id = const Value.absent()}) =>
              SyncImportGuardCompanion(id: id),
          createCompanionCallback: ({Value<int> id = const Value.absent()}) =>
              SyncImportGuardCompanion.insert(id: id),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncImportGuardTable, SyncImportGuardData>(
                    table,
                  ),
                  BaseReferences<
                    _$StudyDatabase,
                    $SyncImportGuardTable,
                    SyncImportGuardData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncImportGuardTableProcessedTableManager =
    ProcessedTableManager<
      _$StudyDatabase,
      $SyncImportGuardTable,
      SyncImportGuardData,
      $$SyncImportGuardTableFilterComposer,
      $$SyncImportGuardTableOrderingComposer,
      $$SyncImportGuardTableAnnotationComposer,
      $$SyncImportGuardTableCreateCompanionBuilder,
      $$SyncImportGuardTableUpdateCompanionBuilder,
      (
        SyncImportGuardData,
        BaseReferences<
          _$StudyDatabase,
          $SyncImportGuardTable,
          SyncImportGuardData
        >,
      ),
      SyncImportGuardData,
      PrefetchHooks Function()
    >;
typedef $$LocalNoteResolutionsTableCreateCompanionBuilder =
    LocalNoteResolutionsCompanion Function({
      required String copyId,
      required String originalId,
      required String operationId,
      required String originalVersion,
      required String copyVersion,
      required String subjectId,
      required String title,
      required String content,
      required String keyTakeaway,
      required int requestedAtMicros,
      required NoteResolutionStatus status,
      Value<int> rowid,
    });
typedef $$LocalNoteResolutionsTableUpdateCompanionBuilder =
    LocalNoteResolutionsCompanion Function({
      Value<String> copyId,
      Value<String> originalId,
      Value<String> operationId,
      Value<String> originalVersion,
      Value<String> copyVersion,
      Value<String> subjectId,
      Value<String> title,
      Value<String> content,
      Value<String> keyTakeaway,
      Value<int> requestedAtMicros,
      Value<NoteResolutionStatus> status,
      Value<int> rowid,
    });

class $$LocalNoteResolutionsTableFilterComposer
    extends Composer<_$StudyDatabase, $LocalNoteResolutionsTable> {
  $$LocalNoteResolutionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get copyId => $composableBuilder(
    column: $table.copyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originalId => $composableBuilder(
    column: $table.originalId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originalVersion => $composableBuilder(
    column: $table.originalVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get copyVersion => $composableBuilder(
    column: $table.copyVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subjectId => $composableBuilder(
    column: $table.subjectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get keyTakeaway => $composableBuilder(
    column: $table.keyTakeaway,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get requestedAtMicros => $composableBuilder(
    column: $table.requestedAtMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    NoteResolutionStatus,
    NoteResolutionStatus,
    int
  >
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );
}

class $$LocalNoteResolutionsTableOrderingComposer
    extends Composer<_$StudyDatabase, $LocalNoteResolutionsTable> {
  $$LocalNoteResolutionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get copyId => $composableBuilder(
    column: $table.copyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originalId => $composableBuilder(
    column: $table.originalId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originalVersion => $composableBuilder(
    column: $table.originalVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get copyVersion => $composableBuilder(
    column: $table.copyVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subjectId => $composableBuilder(
    column: $table.subjectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get keyTakeaway => $composableBuilder(
    column: $table.keyTakeaway,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get requestedAtMicros => $composableBuilder(
    column: $table.requestedAtMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalNoteResolutionsTableAnnotationComposer
    extends Composer<_$StudyDatabase, $LocalNoteResolutionsTable> {
  $$LocalNoteResolutionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get copyId =>
      $composableBuilder(column: $table.copyId, builder: (column) => column);

  GeneratedColumn<String> get originalId => $composableBuilder(
    column: $table.originalId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get originalVersion => $composableBuilder(
    column: $table.originalVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get copyVersion => $composableBuilder(
    column: $table.copyVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get subjectId =>
      $composableBuilder(column: $table.subjectId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get keyTakeaway => $composableBuilder(
    column: $table.keyTakeaway,
    builder: (column) => column,
  );

  GeneratedColumn<int> get requestedAtMicros => $composableBuilder(
    column: $table.requestedAtMicros,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<NoteResolutionStatus, int> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);
}

class $$LocalNoteResolutionsTableTableManager
    extends
        RootTableManager<
          _$StudyDatabase,
          $LocalNoteResolutionsTable,
          NoteResolution,
          $$LocalNoteResolutionsTableFilterComposer,
          $$LocalNoteResolutionsTableOrderingComposer,
          $$LocalNoteResolutionsTableAnnotationComposer,
          $$LocalNoteResolutionsTableCreateCompanionBuilder,
          $$LocalNoteResolutionsTableUpdateCompanionBuilder,
          (
            NoteResolution,
            BaseReferences<
              _$StudyDatabase,
              $LocalNoteResolutionsTable,
              NoteResolution
            >,
          ),
          NoteResolution,
          PrefetchHooks Function()
        > {
  $$LocalNoteResolutionsTableTableManager(
    _$StudyDatabase db,
    $LocalNoteResolutionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalNoteResolutionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalNoteResolutionsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$LocalNoteResolutionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> copyId = const Value.absent(),
                Value<String> originalId = const Value.absent(),
                Value<String> operationId = const Value.absent(),
                Value<String> originalVersion = const Value.absent(),
                Value<String> copyVersion = const Value.absent(),
                Value<String> subjectId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<String> keyTakeaway = const Value.absent(),
                Value<int> requestedAtMicros = const Value.absent(),
                Value<NoteResolutionStatus> status = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalNoteResolutionsCompanion(
                copyId: copyId,
                originalId: originalId,
                operationId: operationId,
                originalVersion: originalVersion,
                copyVersion: copyVersion,
                subjectId: subjectId,
                title: title,
                content: content,
                keyTakeaway: keyTakeaway,
                requestedAtMicros: requestedAtMicros,
                status: status,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String copyId,
                required String originalId,
                required String operationId,
                required String originalVersion,
                required String copyVersion,
                required String subjectId,
                required String title,
                required String content,
                required String keyTakeaway,
                required int requestedAtMicros,
                required NoteResolutionStatus status,
                Value<int> rowid = const Value.absent(),
              }) => LocalNoteResolutionsCompanion.insert(
                copyId: copyId,
                originalId: originalId,
                operationId: operationId,
                originalVersion: originalVersion,
                copyVersion: copyVersion,
                subjectId: subjectId,
                title: title,
                content: content,
                keyTakeaway: keyTakeaway,
                requestedAtMicros: requestedAtMicros,
                status: status,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalNoteResolutionsTable, NoteResolution>(
                    table,
                  ),
                  BaseReferences<
                    _$StudyDatabase,
                    $LocalNoteResolutionsTable,
                    NoteResolution
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalNoteResolutionsTableProcessedTableManager =
    ProcessedTableManager<
      _$StudyDatabase,
      $LocalNoteResolutionsTable,
      NoteResolution,
      $$LocalNoteResolutionsTableFilterComposer,
      $$LocalNoteResolutionsTableOrderingComposer,
      $$LocalNoteResolutionsTableAnnotationComposer,
      $$LocalNoteResolutionsTableCreateCompanionBuilder,
      $$LocalNoteResolutionsTableUpdateCompanionBuilder,
      (
        NoteResolution,
        BaseReferences<
          _$StudyDatabase,
          $LocalNoteResolutionsTable,
          NoteResolution
        >,
      ),
      NoteResolution,
      PrefetchHooks Function()
    >;
typedef $$LocalNoteImagesTableCreateCompanionBuilder =
    LocalNoteImagesCompanion Function({
      required String id,
      required String noteId,
      Value<Uint8List?> bytes,
      Value<bool> uploaded,
      required int createdAtMicros,
      Value<int> rowid,
    });
typedef $$LocalNoteImagesTableUpdateCompanionBuilder =
    LocalNoteImagesCompanion Function({
      Value<String> id,
      Value<String> noteId,
      Value<Uint8List?> bytes,
      Value<bool> uploaded,
      Value<int> createdAtMicros,
      Value<int> rowid,
    });

class $$LocalNoteImagesTableFilterComposer
    extends Composer<_$StudyDatabase, $LocalNoteImagesTable> {
  $$LocalNoteImagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get uploaded => $composableBuilder(
    column: $table.uploaded,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalNoteImagesTableOrderingComposer
    extends Composer<_$StudyDatabase, $LocalNoteImagesTable> {
  $$LocalNoteImagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get uploaded => $composableBuilder(
    column: $table.uploaded,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalNoteImagesTableAnnotationComposer
    extends Composer<_$StudyDatabase, $LocalNoteImagesTable> {
  $$LocalNoteImagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get noteId =>
      $composableBuilder(column: $table.noteId, builder: (column) => column);

  GeneratedColumn<Uint8List> get bytes =>
      $composableBuilder(column: $table.bytes, builder: (column) => column);

  GeneratedColumn<bool> get uploaded =>
      $composableBuilder(column: $table.uploaded, builder: (column) => column);

  GeneratedColumn<int> get createdAtMicros => $composableBuilder(
    column: $table.createdAtMicros,
    builder: (column) => column,
  );
}

class $$LocalNoteImagesTableTableManager
    extends
        RootTableManager<
          _$StudyDatabase,
          $LocalNoteImagesTable,
          LocalNoteImage,
          $$LocalNoteImagesTableFilterComposer,
          $$LocalNoteImagesTableOrderingComposer,
          $$LocalNoteImagesTableAnnotationComposer,
          $$LocalNoteImagesTableCreateCompanionBuilder,
          $$LocalNoteImagesTableUpdateCompanionBuilder,
          (
            LocalNoteImage,
            BaseReferences<
              _$StudyDatabase,
              $LocalNoteImagesTable,
              LocalNoteImage
            >,
          ),
          LocalNoteImage,
          PrefetchHooks Function()
        > {
  $$LocalNoteImagesTableTableManager(
    _$StudyDatabase db,
    $LocalNoteImagesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalNoteImagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalNoteImagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalNoteImagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> noteId = const Value.absent(),
                Value<Uint8List?> bytes = const Value.absent(),
                Value<bool> uploaded = const Value.absent(),
                Value<int> createdAtMicros = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalNoteImagesCompanion(
                id: id,
                noteId: noteId,
                bytes: bytes,
                uploaded: uploaded,
                createdAtMicros: createdAtMicros,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String noteId,
                Value<Uint8List?> bytes = const Value.absent(),
                Value<bool> uploaded = const Value.absent(),
                required int createdAtMicros,
                Value<int> rowid = const Value.absent(),
              }) => LocalNoteImagesCompanion.insert(
                id: id,
                noteId: noteId,
                bytes: bytes,
                uploaded: uploaded,
                createdAtMicros: createdAtMicros,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalNoteImagesTable, LocalNoteImage>(table),
                  BaseReferences<
                    _$StudyDatabase,
                    $LocalNoteImagesTable,
                    LocalNoteImage
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalNoteImagesTableProcessedTableManager =
    ProcessedTableManager<
      _$StudyDatabase,
      $LocalNoteImagesTable,
      LocalNoteImage,
      $$LocalNoteImagesTableFilterComposer,
      $$LocalNoteImagesTableOrderingComposer,
      $$LocalNoteImagesTableAnnotationComposer,
      $$LocalNoteImagesTableCreateCompanionBuilder,
      $$LocalNoteImagesTableUpdateCompanionBuilder,
      (
        LocalNoteImage,
        BaseReferences<_$StudyDatabase, $LocalNoteImagesTable, LocalNoteImage>,
      ),
      LocalNoteImage,
      PrefetchHooks Function()
    >;
typedef $$LocalStudyTasksTableCreateCompanionBuilder =
    LocalStudyTasksCompanion Function({
      required String id,
      required String title,
      required DateTime createdAt,
      Value<DateTime?> completedAt,
      Value<int> rowid,
    });
typedef $$LocalStudyTasksTableUpdateCompanionBuilder =
    LocalStudyTasksCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<DateTime> createdAt,
      Value<DateTime?> completedAt,
      Value<int> rowid,
    });

class $$LocalStudyTasksTableFilterComposer
    extends Composer<_$StudyDatabase, $LocalStudyTasksTable> {
  $$LocalStudyTasksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalStudyTasksTableOrderingComposer
    extends Composer<_$StudyDatabase, $LocalStudyTasksTable> {
  $$LocalStudyTasksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalStudyTasksTableAnnotationComposer
    extends Composer<_$StudyDatabase, $LocalStudyTasksTable> {
  $$LocalStudyTasksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );
}

class $$LocalStudyTasksTableTableManager
    extends
        RootTableManager<
          _$StudyDatabase,
          $LocalStudyTasksTable,
          LocalStudyTask,
          $$LocalStudyTasksTableFilterComposer,
          $$LocalStudyTasksTableOrderingComposer,
          $$LocalStudyTasksTableAnnotationComposer,
          $$LocalStudyTasksTableCreateCompanionBuilder,
          $$LocalStudyTasksTableUpdateCompanionBuilder,
          (
            LocalStudyTask,
            BaseReferences<
              _$StudyDatabase,
              $LocalStudyTasksTable,
              LocalStudyTask
            >,
          ),
          LocalStudyTask,
          PrefetchHooks Function()
        > {
  $$LocalStudyTasksTableTableManager(
    _$StudyDatabase db,
    $LocalStudyTasksTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalStudyTasksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalStudyTasksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalStudyTasksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalStudyTasksCompanion(
                id: id,
                title: title,
                createdAt: createdAt,
                completedAt: completedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required DateTime createdAt,
                Value<DateTime?> completedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalStudyTasksCompanion.insert(
                id: id,
                title: title,
                createdAt: createdAt,
                completedAt: completedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalStudyTasksTable, LocalStudyTask>(table),
                  BaseReferences<
                    _$StudyDatabase,
                    $LocalStudyTasksTable,
                    LocalStudyTask
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalStudyTasksTableProcessedTableManager =
    ProcessedTableManager<
      _$StudyDatabase,
      $LocalStudyTasksTable,
      LocalStudyTask,
      $$LocalStudyTasksTableFilterComposer,
      $$LocalStudyTasksTableOrderingComposer,
      $$LocalStudyTasksTableAnnotationComposer,
      $$LocalStudyTasksTableCreateCompanionBuilder,
      $$LocalStudyTasksTableUpdateCompanionBuilder,
      (
        LocalStudyTask,
        BaseReferences<_$StudyDatabase, $LocalStudyTasksTable, LocalStudyTask>,
      ),
      LocalStudyTask,
      PrefetchHooks Function()
    >;
typedef $$LocalStudySessionsTableCreateCompanionBuilder =
    LocalStudySessionsCompanion Function({
      required String id,
      required String title,
      required int weekdayMask,
      required int startMinute,
      required int endMinute,
      Value<String> details,
      Value<int> rowid,
    });
typedef $$LocalStudySessionsTableUpdateCompanionBuilder =
    LocalStudySessionsCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<int> weekdayMask,
      Value<int> startMinute,
      Value<int> endMinute,
      Value<String> details,
      Value<int> rowid,
    });

class $$LocalStudySessionsTableFilterComposer
    extends Composer<_$StudyDatabase, $LocalStudySessionsTable> {
  $$LocalStudySessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weekdayMask => $composableBuilder(
    column: $table.weekdayMask,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startMinute => $composableBuilder(
    column: $table.startMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endMinute => $composableBuilder(
    column: $table.endMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get details => $composableBuilder(
    column: $table.details,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalStudySessionsTableOrderingComposer
    extends Composer<_$StudyDatabase, $LocalStudySessionsTable> {
  $$LocalStudySessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weekdayMask => $composableBuilder(
    column: $table.weekdayMask,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startMinute => $composableBuilder(
    column: $table.startMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endMinute => $composableBuilder(
    column: $table.endMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get details => $composableBuilder(
    column: $table.details,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalStudySessionsTableAnnotationComposer
    extends Composer<_$StudyDatabase, $LocalStudySessionsTable> {
  $$LocalStudySessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get weekdayMask => $composableBuilder(
    column: $table.weekdayMask,
    builder: (column) => column,
  );

  GeneratedColumn<int> get startMinute => $composableBuilder(
    column: $table.startMinute,
    builder: (column) => column,
  );

  GeneratedColumn<int> get endMinute =>
      $composableBuilder(column: $table.endMinute, builder: (column) => column);

  GeneratedColumn<String> get details =>
      $composableBuilder(column: $table.details, builder: (column) => column);
}

class $$LocalStudySessionsTableTableManager
    extends
        RootTableManager<
          _$StudyDatabase,
          $LocalStudySessionsTable,
          LocalStudySession,
          $$LocalStudySessionsTableFilterComposer,
          $$LocalStudySessionsTableOrderingComposer,
          $$LocalStudySessionsTableAnnotationComposer,
          $$LocalStudySessionsTableCreateCompanionBuilder,
          $$LocalStudySessionsTableUpdateCompanionBuilder,
          (
            LocalStudySession,
            BaseReferences<
              _$StudyDatabase,
              $LocalStudySessionsTable,
              LocalStudySession
            >,
          ),
          LocalStudySession,
          PrefetchHooks Function()
        > {
  $$LocalStudySessionsTableTableManager(
    _$StudyDatabase db,
    $LocalStudySessionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalStudySessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalStudySessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalStudySessionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int> weekdayMask = const Value.absent(),
                Value<int> startMinute = const Value.absent(),
                Value<int> endMinute = const Value.absent(),
                Value<String> details = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalStudySessionsCompanion(
                id: id,
                title: title,
                weekdayMask: weekdayMask,
                startMinute: startMinute,
                endMinute: endMinute,
                details: details,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required int weekdayMask,
                required int startMinute,
                required int endMinute,
                Value<String> details = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalStudySessionsCompanion.insert(
                id: id,
                title: title,
                weekdayMask: weekdayMask,
                startMinute: startMinute,
                endMinute: endMinute,
                details: details,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalStudySessionsTable, LocalStudySession>(
                    table,
                  ),
                  BaseReferences<
                    _$StudyDatabase,
                    $LocalStudySessionsTable,
                    LocalStudySession
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalStudySessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$StudyDatabase,
      $LocalStudySessionsTable,
      LocalStudySession,
      $$LocalStudySessionsTableFilterComposer,
      $$LocalStudySessionsTableOrderingComposer,
      $$LocalStudySessionsTableAnnotationComposer,
      $$LocalStudySessionsTableCreateCompanionBuilder,
      $$LocalStudySessionsTableUpdateCompanionBuilder,
      (
        LocalStudySession,
        BaseReferences<
          _$StudyDatabase,
          $LocalStudySessionsTable,
          LocalStudySession
        >,
      ),
      LocalStudySession,
      PrefetchHooks Function()
    >;

class $StudyDatabaseManager {
  final _$StudyDatabase _db;
  $StudyDatabaseManager(this._db);
  $$LocalSubjectsTableTableManager get localSubjects =>
      $$LocalSubjectsTableTableManager(_db, _db.localSubjects);
  $$LocalNotesTableTableManager get localNotes =>
      $$LocalNotesTableTableManager(_db, _db.localNotes);
  $$LocalQuizzesTableTableManager get localQuizzes =>
      $$LocalQuizzesTableTableManager(_db, _db.localQuizzes);
  $$LocalQuizAttemptsTableTableManager get localQuizAttempts =>
      $$LocalQuizAttemptsTableTableManager(_db, _db.localQuizAttempts);
  $$LocalProfilesTableTableManager get localProfiles =>
      $$LocalProfilesTableTableManager(_db, _db.localProfiles);
  $$LocalFlashcardsTableTableManager get localFlashcards =>
      $$LocalFlashcardsTableTableManager(_db, _db.localFlashcards);
  $$SyncChangesTableTableManager get syncChanges =>
      $$SyncChangesTableTableManager(_db, _db.syncChanges);
  $$SyncImportGuardTableTableManager get syncImportGuard =>
      $$SyncImportGuardTableTableManager(_db, _db.syncImportGuard);
  $$LocalNoteResolutionsTableTableManager get localNoteResolutions =>
      $$LocalNoteResolutionsTableTableManager(_db, _db.localNoteResolutions);
  $$LocalNoteImagesTableTableManager get localNoteImages =>
      $$LocalNoteImagesTableTableManager(_db, _db.localNoteImages);
  $$LocalStudyTasksTableTableManager get localStudyTasks =>
      $$LocalStudyTasksTableTableManager(_db, _db.localStudyTasks);
  $$LocalStudySessionsTableTableManager get localStudySessions =>
      $$LocalStudySessionsTableTableManager(_db, _db.localStudySessions);
}
