import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../local/study_database.dart';
import '../repositories/study_repository.dart';
import 'note_conflict.dart';

class SyncRuntimeState {
  const SyncRuntimeState({
    this.isSyncing = false,
    this.lastSyncedAt,
    this.lastError,
  });

  final bool isSyncing;
  final DateTime? lastSyncedAt;
  final String? lastError;

  SyncRuntimeState copyWith({
    bool? isSyncing,
    DateTime? lastSyncedAt,
    String? lastError,
    bool clearError = false,
  }) {
    return SyncRuntimeState(
      isSyncing: isSyncing ?? this.isSyncing,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      lastError: clearError ? null : (lastError ?? this.lastError),
    );
  }
}

final firestoreSyncProvider = Provider<FirestoreSync?>((ref) => null);

final syncRuntimeStateProvider = StreamProvider<SyncRuntimeState>((ref) {
  final sync = ref.watch(firestoreSyncProvider);
  if (sync == null) {
    return Stream.value(const SyncRuntimeState());
  }
  return sync.statusStream;
});

final pendingUploadsProvider = StreamProvider<int>((ref) {
  final db = ref.watch(studyDatabaseProvider);
  // The outbox is updated by SQLite triggers. Subscribe to the source
  // tables as well so the UI sees edits before the uploader acknowledges them.
  return db
      .customSelect(
        'SELECT COUNT(*) AS pending FROM sync_changes',
        readsFrom: {
          db.syncChanges,
          db.localSubjects,
          db.localNotes,
          db.localFlashcards,
          db.localQuizzes,
          db.localQuizAttempts,
          db.localProfiles,
          db.localStudyTasks,
          db.localStudySessions,
        },
      )
      .watchSingle()
      .map((row) => row.read<int>('pending'));
});

class FirestoreSync {
  FirestoreSync({
    required this.database,
    required this.firestore,
    required this.uid,
    required this.isCurrentAccount,
  });

  final StudyDatabase database;
  final FirebaseFirestore firestore;
  final String uid;
  final bool Function() isCurrentAccount;

  Timer? _retry;
  final _subscriptions =
      <StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>[];
  bool _closed = false;
  bool _running = false;
  bool _needsPull = true;
  SyncRuntimeState _state = const SyncRuntimeState();
  final _statusController = StreamController<SyncRuntimeState>.broadcast();

  SyncRuntimeState get currentState => _state;

  Stream<SyncRuntimeState> get statusStream async* {
    yield _state;
    yield* _statusController.stream;
  }

  void _emit(SyncRuntimeState next) {
    _state = next;
    if (!_statusController.isClosed) {
      _statusController.add(next);
    }
  }

  Future<void> syncNow() async {
    if (!_active) return;
    _needsPull = true;
    await _sync();
  }

  // SQLite retains any unacknowledged rows through process death and logout.
  void start() {
    if (_retry != null) return;
    final user = firestore.collection('users').doc(uid);
    for (final name in studySyncCollections) {
      _subscriptions.add(
        user
            .collection(name)
            .snapshots(includeMetadataChanges: true)
            .listen(
              (snapshot) {
                if (_active && !snapshot.metadata.isFromCache) {
                  _needsPull = true;
                }
              },
              onError: (Object _) {
                // A later server read retries a failed listener.
                if (_active) _needsPull = true;
              },
            ),
      );
    }
    _retry = Timer.periodic(const Duration(seconds: 5), (_) {
      unawaited(_sync());
    });
    unawaited(_sync());
  }

  void dispose() {
    _closed = true;
    _retry?.cancel();
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    unawaited(_statusController.close());
  }

  bool get _active => !_closed && isCurrentAccount();

  Future<void> _sync() async {
    if (_running || !_active) return;
    _running = true;
    _emit(_state.copyWith(isSyncing: true, clearError: true));
    var hadError = false;
    try {
      // A pull cannot race an upload acknowledgement from the same session.
      final uploadOk = await _uploadPending();
      if (!uploadOk) hadError = true;
      if (_active) await _resolvePendingNote();
      if (_active && _needsPull) {
        final pullOk = await _download();
        if (!pullOk) hadError = true;
      }
    } finally {
      _running = false;
      if (_active) {
        _emit(
          _state.copyWith(
            isSyncing: false,
            lastSyncedAt: hadError ? _state.lastSyncedAt : DateTime.now(),
            lastError: hadError ? 'Không thể kết nối Firestore' : null,
            clearError: !hadError,
          ),
        );
      }
    }
  }

  Future<void> _resolvePendingNote() async {
    final table = database.localNoteResolutions;
    try {
      final request =
          await (database.select(table)
                ..where(
                  (row) => row.status.equalsValue(NoteResolutionStatus.pending),
                )
                ..orderBy([(row) => OrderingTerm.asc(row.requestedAtMicros)])
                ..limit(1))
              .getSingleOrNull();
      if (request == null || !_active) return;

      final notes = firestore.collection('users').doc(uid).collection('notes');
      final originalRef = notes.doc(request.originalId);
      final copyRef = notes.doc(request.copyId);
      final status = await firestore.runTransaction<NoteResolutionStatus>(
        (transaction) async {
          final original = (await transaction.get(originalRef)).data();
          final copy = (await transaction.get(copyRef)).data();
          if (!_active) throw StateError('Account changed.');
          final decision = planNoteResolution(
            originalId: request.originalId,
            operationId: request.operationId,
            originalVersion: request.originalVersion,
            copyVersion: request.copyVersion,
            original: original,
            copy: copy,
          );
          if (decision == NoteResolutionDecision.stale) {
            return NoteResolutionStatus.stale;
          }
          if (decision == NoteResolutionDecision.apply) {
            transaction.set(originalRef, {
              'subject_id': request.subjectId,
              'title': request.title,
              'content': request.content,
              'key_takeaway': request.keyTakeaway,
              'updated_at_micros': request.requestedAtMicros,
              'edit_version': request.operationId,
              'resolution_id': request.operationId,
              if (original?['conflict_of'] case final String source)
                'conflict_of': source,
              'updatedAt': FieldValue.serverTimestamp(),
            });
            transaction.delete(copyRef);
          }
          return NoteResolutionStatus.applied;
        },
        timeout: const Duration(seconds: 12),
        maxAttempts: 3,
      );
      if (!_active) return;
      _needsPull = true;
      if (status == NoteResolutionStatus.applied && !await _download()) return;
      if (!_active) return;
      await (database.update(table)
            ..where((row) => row.operationId.equals(request.operationId)))
          .write(LocalNoteResolutionsCompanion(status: Value(status)));
    } on Exception {
      // Preserve both notes and retry the request after connectivity returns.
    } on StateError {
      // The account can change while the transaction is in flight.
    }
  }

  Future<bool> _download() async {
    _needsPull = false;
    try {
      final user = firestore.collection('users').doc(uid);
      final collections = studySyncCollections.toList();
      final results = await Future.wait([
        for (final name in collections)
          user.collection(name).get(const GetOptions(source: Source.server)),
      ]);
      if (!_active) return false;
      if (results.any(
        (result) =>
            result.metadata.isFromCache || result.metadata.hasPendingWrites,
      )) {
        _needsPull = true;
        return false;
      }
      await database.applyCloudSnapshot({
        for (var index = 0; index < results.length; index++)
          collections[index]: {
            for (final doc in results[index].docs) doc.id: doc.data(),
          },
      }, isCurrentAccount: () => _active);
      return _active;
    } on Exception {
      _needsPull = true;
    } on StateError {
      if (_active) _needsPull = true;
    }
    return false;
  }

  Future<bool> _uploadPending() async {
    try {
      final table = database.syncChanges;
      final query = database.select(table)
        ..orderBy([(row) => OrderingTerm.asc(row.revision)])
        ..limit(24);
      final changes = await query.get();
      if (changes.isEmpty || !_active) return true;

      final user = firestore.collection('users').doc(uid);
      final acceptedNotes = await firestore.runTransaction<Map<String, String>>(
        (transaction) async {
          if (!_active) throw StateError('Account changed.');
          final writes = <void Function()>[];
          final accepted = <String, String>{};
          final notes = user.collection('notes');
          // Reads must finish before Firestore can accept any writes.
          if (changes.every((change) => change.collection != 'notes')) {
            final first = changes.first;
            await transaction.get(
              user.collection(first.collection).doc(first.documentId),
            );
          }
          for (final change in changes) {
            final doc = user
                .collection(change.collection)
                .doc(change.documentId);
            final payload = change.payload;
            final data = payload == null
                ? null
                : jsonDecode(payload) as Map<String, dynamic>;

            if (change.collection != 'notes') {
              writes.add(() {
                if (data == null) {
                  transaction.delete(doc);
                } else {
                  transaction.set(doc, {
                    ...data,
                    'updatedAt': FieldValue.serverTimestamp(),
                  });
                }
              });
              continue;
            }

            final original = (await transaction.get(doc)).data();
            final currentVersion = noteCloudVersion(original);
            final mutation = change.mutationId!;
            final action = planNoteSync(
              baseVersion: change.baseVersion,
              currentVersion: currentVersion,
              mutationId: mutation,
              deleting: data == null,
            );
            switch (action) {
              case NoteSyncAction.writeOriginal:
                accepted[change.documentId] = mutation;
                writes.add(
                  () => transaction.set(doc, {
                    ...data!,
                    if (original?['conflict_of'] case final String source)
                      'conflict_of': source,
                    if (original?['resolution_id'] case final String receipt)
                      'resolution_id': receipt,
                    'edit_version': mutation,
                    'updatedAt': FieldValue.serverTimestamp(),
                  }),
                );
              case NoteSyncAction.saveConflict:
                // The mutation ID doubles as the copy ID so a retry after
                // process death cannot create or overwrite a second copy.
                final copy = notes.doc('conflict_$mutation');
                if (!(await transaction.get(copy)).exists) {
                  const suffix = ' (Bản xung đột)';
                  final title = data!['title'] as String;
                  writes.add(
                    () => transaction.set(copy, {
                      ...data,
                      'title': title.endsWith(suffix) ? title : '$title$suffix',
                      'conflict_of': change.documentId,
                      'edit_version': mutation,
                      'updatedAt': FieldValue.serverTimestamp(),
                    }),
                  );
                }
              case NoteSyncAction.deleteOriginal:
                writes.add(() => transaction.delete(doc));
              case NoteSyncAction.unchanged:
                if (data != null && currentVersion == mutation) {
                  accepted[change.documentId] = mutation;
                }
            }
          }
          if (!_active) throw StateError('Account changed.');
          for (final write in writes) {
            write();
          }
          return accepted;
        },
        timeout: const Duration(seconds: 12),
        maxAttempts: 3,
      );
      if (!_active) return false;

      _needsPull = true;
      await database.transaction(() async {
        for (final change in changes) {
          final acknowledged = await (database.delete(
            table,
          )..where((row) => row.revision.equals(change.revision))).go();
          final version = change.collection == 'notes'
              ? acceptedNotes[change.documentId]
              : null;
          if (version != null) {
            await (database.update(
              database.localNotes,
            )..where((note) => note.id.equals(change.documentId))).write(
              LocalNotesCompanion(
                cloudVersion: Value(version),
                isSynced: Value(acknowledged == 1),
              ),
            );
            if (acknowledged == 0) {
              // A newer edit from this device may have replaced the outbox
              // row while the accepted mutation was in flight.
              await (database.update(table)..where(
                    (row) =>
                        row.collection.equals('notes') &
                        row.documentId.equals(change.documentId) &
                        row.baseVersion.equalsNullable(change.baseVersion),
                  ))
                  .write(SyncChangesCompanion(baseVersion: Value(version)));
            }
          }
        }
      });
      return true;
    } on Exception {
      // A later tick retries from SQLite. Only a server commit is acknowledged.
      return false;
    } on StateError {
      // The session may be disposed while a transaction is in flight.
      return false;
    }
  }
}
