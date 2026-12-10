import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studymate_ai/data/local/study_database.dart';
import 'package:studymate_ai/data/repositories/study_repository.dart';

void main() {
  test('Hàng đợi giữ bản sửa mới và lệnh xóa trong từng tài khoản', () async {
    final directory = Directory.systemTemp.createTempSync('studymate_sync_');
    final fileA = File('${directory.path}/a.sqlite');
    final fileB = File('${directory.path}/b.sqlite');
    addTearDown(() => directory.deleteSync(recursive: true));
    var dbA = StudyDatabase(NativeDatabase(fileA), 'account_a');
    final dbB = StudyDatabase(NativeDatabase(fileB), 'account_b');
    addTearDown(() => dbA.close());
    addTearDown(dbB.close);
    final accountA = StudyRepository(dbA);
    final accountB = StudyRepository(dbB);

    await accountA.addSubject('Vật lý', 'Môn học của A');
    final subjectId = (await accountA.watchSubjects().first).single.id;
    await accountA.addNote(
      subjectId: subjectId,
      title: 'Bản đầu tiên',
      content: 'Một ghi chú ngoại tuyến',
      keyTakeaway: 'Kiểm tra đồng bộ',
    );
    final note = (await accountA.watchNotes().first).single;
    final sentRevision = (await dbA.select(dbA.syncChanges).get())
        .singleWhere((change) => change.collection == 'notes')
        .revision;
    await accountA.updateNote(note.copyWith(title: 'Bản sửa ngoại tuyến'));
    await dbA.customStatement('DELETE FROM sync_changes WHERE revision = ?', [
      sentRevision,
    ]);
    final updated = (await dbA.select(dbA.syncChanges).get()).singleWhere(
      (change) => change.collection == 'notes',
    );
    expect(updated.payload, contains('Bản sửa ngoại tuyến'));
    await accountA.deleteNote(note.id);
    await dbA.close();

    dbA = StudyDatabase(NativeDatabase(fileA), 'account_a');
    final pending = await dbA.select(dbA.syncChanges).get();
    expect(pending, hasLength(2));
    expect(
      pending.singleWhere((row) => row.documentId == note.id).payload,
      isNull,
    );
    expect(await accountB.watchSubjects().first, isEmpty);
    expect(await accountB.watchNotes().first, isEmpty);
    expect(await dbB.select(dbB.syncChanges).get(), isEmpty);
  });
}
