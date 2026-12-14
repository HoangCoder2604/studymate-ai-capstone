import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

import '../sync/note_conflict.dart';

part 'study_database.g.dart';
part 'study_seed.dart';
part 'study_sync_schema.dart';
part 'study_sync_import.dart';

class LocalSubjects extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get description => text()();
  TextColumn get progressText => text()();
  RealColumn get mastery => real()();

  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(name: 'local_notes_subject_id', columns: {#subjectId})
class LocalNotes extends Table {
  TextColumn get id => text()();
  TextColumn get subjectId => text().references(LocalSubjects, #id)();
  TextColumn get title => text()();
  TextColumn get content => text()();
  TextColumn get keyTakeaway => text()();
  IntColumn get updatedAtMicros => integer()();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();
  TextColumn get cloudVersion => text().nullable()();
  TextColumn get conflictOf => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('LocalQuiz')
class LocalQuizzes extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get subjectName => text()();
  TextColumn get subjectId => text().nullable()();
  TextColumn get difficulty => text()();
  TextColumn get questionsJson => text()();
  IntColumn get createdAtMicros => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(name: 'local_attempts_quiz_id', columns: {#quizId})
class LocalQuizAttempts extends Table {
  TextColumn get id => text()();
  TextColumn get quizId => text().references(LocalQuizzes, #id)();
  IntColumn get score => integer()();
  IntColumn get durationSeconds => integer()();
  IntColumn get completedAtMicros => integer()();
  TextColumn get answersJson => text()();

  @override
  Set<Column> get primaryKey => {id};
}

class LocalProfiles extends Table {
  IntColumn get id => integer()();
  TextColumn get name => text().nullable()();
  TextColumn get goal => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class LocalFlashcards extends Table {
  TextColumn get id => text()();
  TextColumn get deckName => text()();
  TextColumn get front => text()();
  TextColumn get back => text()();
  TextColumn get example => text()();
  TextColumn get memoryRating =>
      text().withDefault(const Constant('Chưa đánh giá'))();

  @override
  Set<Column> get primaryKey => {id};
}

class SyncChanges extends Table {
  IntColumn get revision => integer().autoIncrement()();
  TextColumn get collection => text()();
  TextColumn get documentId => text()();
  TextColumn get payload => text().nullable()();
  TextColumn get baseVersion => text().nullable()();
  TextColumn get mutationId => text().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {collection, documentId},
  ];
}

class SyncImportGuard extends Table {
  IntColumn get id => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

enum NoteResolutionStatus { pending, applied, stale }

@DataClassName('NoteResolution')
class LocalNoteResolutions extends Table {
  TextColumn get copyId => text()();
  TextColumn get originalId => text()();
  TextColumn get operationId => text()();
  TextColumn get originalVersion => text()();
  TextColumn get copyVersion => text()();
  TextColumn get subjectId => text()();
  TextColumn get title => text()();
  TextColumn get content => text()();
  TextColumn get keyTakeaway => text()();
  IntColumn get requestedAtMicros => integer()();
  IntColumn get status => intEnum<NoteResolutionStatus>()();

  @override
  Set<Column> get primaryKey => {copyId};
}

@TableIndex(name: 'local_note_images_note_id', columns: {#noteId})
class LocalNoteImages extends Table {
  TextColumn get id => text()();
  TextColumn get noteId => text()();
  BlobColumn get bytes => blob().nullable()();
  BoolColumn get uploaded => boolean().withDefault(const Constant(false))();
  IntColumn get createdAtMicros => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

class LocalStudyTasks extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get completedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class LocalStudySessions extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  // Bits 0 through 6 represent Monday through Sunday.
  IntColumn get weekdayMask => integer()();
  IntColumn get startMinute => integer()();
  IntColumn get endMinute => integer()();
  TextColumn get details => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(
  tables: [
    LocalSubjects,
    LocalNotes,
    LocalQuizzes,
    LocalQuizAttempts,
    LocalProfiles,
    LocalFlashcards,
    SyncChanges,
    SyncImportGuard,
    LocalNoteResolutions,
    LocalNoteImages,
    LocalStudyTasks,
    LocalStudySessions,
  ],
)
class StudyDatabase extends _$StudyDatabase {
  StudyDatabase([QueryExecutor? executor, String? accountDatabase])
    : _tracksChanges = accountDatabase != null,
      super(
        executor ??
            driftDatabase(
              name: accountDatabase ?? 'studymate',
              native: const DriftNativeOptions(
                databaseDirectory: getApplicationSupportDirectory,
              ),
              web: DriftWebOptions(
                sqlite3Wasm: Uri.parse('sqlite3.wasm'),
                driftWorker: Uri.parse('drift_worker.js'),
              ),
            ),
      );

  final bool _tracksChanges;

  @override
  int get schemaVersion => 12;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await transaction(() async {
        await migrator.createAll();
        await _insertStudyScheduleSeed(this);
        if (!_tracksChanges) {
          await _insertStudySeed(this);
          await _insertFlashcardSeed(this);
        } else {
          await _createSyncTriggers(this);
        }
      });
    },
    onUpgrade: (migrator, from, to) async {
      await transaction(() async {
        if (from < 2) {
          await migrator.createTable(localQuizzes);
          await migrator.createTable(localQuizAttempts);
          await migrator.createIndex(localAttemptsQuizId);
          await migrator.createTable(localProfiles);
        }
        if (from < 3) {
          await migrator.createTable(localFlashcards);
          if (!_tracksChanges) await _insertFlashcardSeed(this);
        }
        if (from < 4) {
          await migrator.createTable(syncChanges);
        }
        if (from < 5) {
          await migrator.createTable(syncImportGuard);
        }
        if (from < 6) {
          await migrator.addColumn(localNotes, localNotes.cloudVersion);
          if (from >= 4) {
            await migrator.addColumn(syncChanges, syncChanges.baseVersion);
            await migrator.addColumn(syncChanges, syncChanges.mutationId);
          }
          if (_tracksChanges) {
            await customStatement('''
              UPDATE sync_changes SET mutation_id = lower(hex(randomblob(16)))
              WHERE collection = 'notes' AND mutation_id IS NULL
            ''');
          }
        }
        if (from < 7) {
          await migrator.addColumn(localNotes, localNotes.conflictOf);
          await migrator.createTable(localNoteResolutions);
        }
        if (from < 8) {
          await migrator.createTable(localNoteImages);
          await migrator.createIndex(localNoteImagesNoteId);
        }
        if (from >= 2 && from < 9) {
          await migrator.addColumn(localQuizzes, localQuizzes.subjectId);
        }
        if (from < 10) {
          await migrator.createTable(localStudyTasks);
        }
        if (from < 11) {
          await migrator.createTable(localStudySessions);
          await _insertStudyScheduleSeed(this);
        }
        if (_tracksChanges) {
          await _createSyncTriggers(this);
          // Queue existing plans before the first cloud reconciliation.
          if (from == 10 || from == 11) {
            await customStatement('UPDATE local_study_tasks SET title = title');
          }
          if (from == 11) {
            await customStatement(
              'UPDATE local_study_sessions SET title = title',
            );
          }
        }
      });
    },
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );
}
