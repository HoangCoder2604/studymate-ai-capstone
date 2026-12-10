import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studymate_ai/data/local/study_database.dart';
import 'package:studymate_ai/data/repositories/study_repository.dart';
import 'package:studymate_ai/data/sync/note_conflict.dart';

void main() {
  test('Ghi chú chỉ ghi vào bản gốc khi phiên bản vẫn khớp', () {
    final legacy = noteCloudVersion({'updated_at_micros': 123});
    expect(legacy, 'legacy:123');
    expect(noteCloudVersion({'edit_version': 'v2'}), 'v2');

    NoteSyncAction decide(
      String? base,
      String? current, {
      bool delete = false,
    }) {
      return planNoteSync(
        baseVersion: base,
        currentVersion: current,
        mutationId: 'this-edit',
        deleting: delete,
      );
    }

    expect(decide(legacy, legacy), NoteSyncAction.writeOriginal);
    expect(decide(legacy, 'other-edit'), NoteSyncAction.saveConflict);
    expect(decide(legacy, null), NoteSyncAction.saveConflict);
    expect(decide(legacy, 'this-edit'), NoteSyncAction.unchanged);
    expect(decide(null, 'already-exists'), NoteSyncAction.saveConflict);
    expect(
      decide(legacy, 'other-edit', delete: true),
      NoteSyncAction.unchanged,
    );
    expect(decide(legacy, legacy, delete: true), NoteSyncAction.deleteOriginal);
  });

  test('SQLite giữ phiên bản gốc qua các lần sửa khi chưa đồng bộ', () async {
    final db = StudyDatabase(NativeDatabase.memory(), 'test_conflict');
    addTearDown(db.close);
    final repository = StudyRepository(db);
    final fixture = <String, Map<String, Map<String, dynamic>>>{
      for (final name in studySyncCollections) name: {},
    };
    fixture['subjects']!['s'] = {
      'name': 'Vật lý',
      'description': '',
      'progress_text': '',
      'mastery': 0,
    };
    fixture['notes']!['n'] = {
      'subject_id': 's',
      'title': 'Ghi chú',
      'content': 'Bản ban đầu',
      'key_takeaway': '',
      'updated_at_micros': 123,
      'edit_version': 'original',
    };
    await db.applyCloudSnapshot(fixture, isCurrentAccount: () => true);
    final note = (await repository.watchNotes().first).single;
    await repository.updateNote(note.copyWith(content: 'Bản sửa thứ nhất'));
    final first = (await db.select(db.syncChanges).get()).single;
    expect(first.baseVersion, 'original');
    expect(first.mutationId, isNotEmpty);
    await repository.updateNote(note.copyWith(content: 'Bản sửa tiếp theo'));
    final latest = (await db.select(db.syncChanges).get()).single;
    expect(latest.baseVersion, 'original');
    expect(latest.mutationId, isNot(first.mutationId));
    expect(latest.payload, contains('Bản sửa tiếp theo'));
  });
}
