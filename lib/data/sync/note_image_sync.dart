import 'dart:async';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../local/study_database.dart';
import '../repositories/study_repository.dart';

const noteImageLimit = 8 * 1024 * 1024;
const noteImageCollection = 'noteImages';
final noteImagesEnabledProvider = Provider<bool>((ref) => false);
final noteImageSyncProvider = Provider<NoteImageSync?>((ref) => null);

final pendingNoteImagesProvider = StreamProvider<int>((ref) {
  final db = ref.watch(studyDatabaseProvider);
  return db
      .customSelect(
        'SELECT COUNT(*) AS pending FROM local_note_images WHERE uploaded = 0',
        readsFrom: {db.localNoteImages},
      )
      .watchSingle()
      .map((row) => row.read<int>('pending'));
});

Uri? noteImageGatewayUri() {
  const configured = String.fromEnvironment('NOTE_IMAGE_API_URL');
  final uri = Uri.tryParse(configured);
  if (uri == null ||
      !uri.hasAuthority ||
      uri.userInfo.isNotEmpty ||
      uri.hasQuery ||
      uri.hasFragment) {
    return null;
  }
  if (uri.scheme == 'https') return uri;
  if (kDebugMode &&
      uri.scheme == 'http' &&
      const {'127.0.0.1', 'localhost', '10.0.2.2'}.contains(uri.host)) {
    return uri;
  }
  return null;
}

class NoteImageGateway {
  NoteImageGateway(this.base, this.getToken, this._client);

  final Uri base;
  final Future<String?> Function() getToken;
  final http.Client _client;

  Future<void> upload(LocalNoteImage image) async {
    final response = await _request('PUT', image, body: image.bytes);
    await response.stream.timeout(const Duration(seconds: 15)).drain<void>();
    if (response.statusCode != 204) {
      throw HttpImageFailure(response.statusCode);
    }
  }

  Future<Uint8List> download(LocalNoteImage image) async {
    final response = await _request('GET', image);
    if (response.statusCode != 200 ||
        response.headers['content-type']?.split(';').first != 'image/jpeg') {
      await response.stream.timeout(const Duration(seconds: 15)).drain<void>();
      throw HttpImageFailure(response.statusCode);
    }
    final data = BytesBuilder(copy: false);
    await for (final chunk in response.stream.timeout(
      const Duration(seconds: 15),
    )) {
      if (data.length + chunk.length > noteImageLimit) {
        throw const FormatException('Image exceeds cache limit.');
      }
      data.add(chunk);
    }
    return data.takeBytes();
  }

  Future<http.StreamedResponse> _request(
    String method,
    LocalNoteImage image, {
    Uint8List? body,
  }) async {
    final url = base.replace(
      pathSegments: [
        ...base.pathSegments.where((segment) => segment.isNotEmpty),
        'v1',
        'notes',
        image.noteId,
        'images',
        image.id,
      ],
    );
    final token = await getToken();
    if (token == null) throw StateError('Account changed.');
    final request = http.Request(method, url)
      ..followRedirects = false
      ..headers['Authorization'] = 'Bearer $token';
    if (body != null) {
      request.headers['Content-Type'] = 'application/octet-stream';
      request.bodyBytes = body;
    }
    return _client.send(request).timeout(const Duration(seconds: 25));
  }

  void dispose() => _client.close();
}

class HttpImageFailure implements Exception {
  const HttpImageFailure(this.status);
  final int status;
}

class NoteImageSync {
  NoteImageSync(this.database, this.cloud, this.gateway, this.isCurrent);

  final StudyDatabase database;
  final CollectionReference<Map<String, dynamic>> cloud;
  final NoteImageGateway gateway;
  final bool Function() isCurrent;
  Timer? _timer;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _watch;
  bool _running = false;
  bool _closed = false;
  bool get _active => !_closed && isCurrent();

  void start() {
    _watch = cloud
        .snapshots(includeMetadataChanges: true)
        .listen(
          (snapshot) {
            if (!snapshot.metadata.isFromCache &&
                !snapshot.metadata.hasPendingWrites &&
                _active) {
              unawaited(_importMetadata(snapshot));
            }
          },
          onError: (Object _) {
            // Keep the local images available if the metadata feed is unavailable.
          },
        );
    _timer = Timer.periodic(
      const Duration(seconds: 5),
      (_) => unawaited(_sync()),
    );
    unawaited(_sync());
  }

  void dispose() {
    _closed = true;
    _timer?.cancel();
    unawaited(_watch?.cancel());
    gateway.dispose();
  }

  Future<void> syncNow() async {
    if (!_active) return;
    await _sync();
  }

  Future<void> _importMetadata(
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) async {
    try {
      await database.transaction(() async {
        if (!_active) return;
        final table = database.localNoteImages;
        final existing = await (database.selectOnly(
          table,
        )..addColumns([table.id, table.noteId, table.uploaded])).get();
        final byId = {for (final row in existing) row.read(table.id): row};
        for (final doc in snapshot.docs) {
          final noteId = doc.data()['note_id'];
          final created = doc.data()['created_at_micros'];
          if (noteId is! String || created is! int) continue;
          final previous = byId[doc.id];
          if (previous != null) {
            if (previous.read(table.noteId) != noteId ||
                previous.read(table.uploaded) == true) {
              continue;
            }
            await _markUploaded(doc.id, noteId);
          } else {
            await database
                .into(table)
                .insert(
                  LocalNoteImagesCompanion.insert(
                    id: doc.id,
                    noteId: noteId,
                    createdAtMicros: created,
                    uploaded: const Value(true),
                  ),
                );
          }
        }
      });
    } on Exception {
      // A later server snapshot can repopulate the metadata.
    } on StateError {
      // The SQLite database can close when the account changes.
    }
  }

  Future<void> _sync() async {
    if (!_active || _running) return;
    _running = true;
    try {
      final table = database.localNoteImages;
      final notes = database.localNotes;
      final queue =
          database.select(table).join([
              innerJoin(notes, notes.id.equalsExp(table.noteId)),
            ])
            ..where(
              (table.uploaded.equals(false) & notes.isSynced.equals(true)) |
                  (table.uploaded.equals(true) & table.bytes.isNull()),
            )
            ..orderBy([OrderingTerm.asc(table.createdAtMicros)])
            ..limit(24);
      for (final row in await queue.get()) {
        if (!_active) break;
        final image = row.readTable(table);
        try {
          if (image.uploaded) {
            final bytes = await gateway.download(image);
            if (!_active) break;
            await (database.update(table)..where(
                  (row) =>
                      row.id.equals(image.id) & row.noteId.equals(image.noteId),
                ))
                .write(LocalNoteImagesCompanion(bytes: Value(bytes)));
          } else {
            await gateway.upload(image);
            if (!_active) break;
            final metadata = cloud.doc(image.id);
            await cloud.firestore.runTransaction<void>(
              (transaction) async {
                final existing = await transaction.get(metadata);
                if (!_active) throw StateError('Account changed.');
                if (!existing.exists) {
                  transaction.set(metadata, {
                    'note_id': image.noteId,
                    'created_at_micros': image.createdAtMicros,
                  });
                } else if (existing.data()?['note_id'] != image.noteId) {
                  throw StateError('Attachment ID belongs to another note.');
                }
              },
              timeout: const Duration(seconds: 12),
              maxAttempts: 1,
            );
            if (_active) await _markUploaded(image.id, image.noteId);
          }
        } on HttpImageFailure catch (failure) {
          if (failure.status == 401 || failure.status == 503) break;
        } on Exception {
          break;
        }
      }
    } on Exception {
      // A later tick resumes any unacknowledged operations.
    } on StateError {
      // The database can close during logout.
    } finally {
      _running = false;
    }
  }

  Future<void> _markUploaded(String id, String noteId) async {
    final table = database.localNoteImages;
    await (database.update(table)
          ..where((row) => row.id.equals(id) & row.noteId.equals(noteId)))
        .write(const LocalNoteImagesCompanion(uploaded: Value(true)));
  }
}
