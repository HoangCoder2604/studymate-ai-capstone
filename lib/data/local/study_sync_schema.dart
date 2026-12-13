part of 'study_database.dart';

const _syncEntities = {
  'subjects': (
    'local_subjects',
    ['name', 'description', 'progress_text', 'mastery'],
  ),
  'notes': (
    'local_notes',
    ['subject_id', 'title', 'content', 'key_takeaway', 'updated_at_micros'],
  ),
  'flashcards': (
    'local_flashcards',
    ['deck_name', 'front', 'back', 'example', 'memory_rating'],
  ),
  'quizzes': (
    'local_quizzes',
    [
      'title',
      'subject_name',
      'subject_id',
      'difficulty',
      'questions_json',
      'created_at_micros',
    ],
  ),
  'quizAttempts': (
    'local_quiz_attempts',
    [
      'quiz_id',
      'score',
      'duration_seconds',
      'completed_at_micros',
      'answers_json',
    ],
  ),
  'profiles': ('local_profiles', ['name', 'goal']),
  'studyTasks': (
    'local_study_tasks',
    ['title', 'created_at', 'completed_at'],
  ),
  'studySessions': (
    'local_study_sessions',
    ['title', 'weekday_mask', 'start_minute', 'end_minute', 'details'],
  ),
};

Iterable<String> get studySyncCollections => _syncEntities.keys;

// The trigger and the edit that caused it share the same SQLite transaction.
// Replacing a pending change gives it a fresh revision so an older
// acknowledgement cannot remove an edit made during upload.
Future<void> _createSyncTriggers(StudyDatabase db) async {
  for (final entry in _syncEntities.entries) {
    final collection = entry.key;
    final (table, columns) = entry.value;
    final fields = columns.map((column) => "'$column', NEW.$column").join(', ');
    final payload = 'json_object($fields)';

    for (final (suffix, event, row, value) in [
      ('insert', 'INSERT', 'NEW', payload),
      ('update', 'UPDATE OF ${columns.join(', ')}', 'NEW', payload),
      ('delete', 'DELETE', 'OLD', 'NULL'),
    ]) {
      final baseVersion = collection == 'notes' ? '$row.cloud_version' : 'NULL';
      final mutationId = collection == 'notes'
          ? 'lower(hex(randomblob(16)))'
          : 'NULL';
      await db.customStatement('DROP TRIGGER IF EXISTS sync_${table}_$suffix');
      await db.customStatement('''
        CREATE TRIGGER sync_${table}_$suffix AFTER $event ON $table
        WHEN NOT EXISTS (SELECT 1 FROM sync_import_guard)
        BEGIN
          INSERT INTO sync_changes (collection, document_id, payload, base_version, mutation_id)
          VALUES ('$collection', CAST($row.id AS TEXT), $value, $baseVersion, $mutationId)
          ON CONFLICT (collection, document_id) DO UPDATE SET
            revision = excluded.revision, payload = excluded.payload,
            base_version = excluded.base_version, mutation_id = excluded.mutation_id;
        END;
      ''');
    }
  }
}
