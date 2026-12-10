import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studymate_ai/data/local/study_database.dart';
import 'package:studymate_ai/data/repositories/study_repository.dart';

void main() {
  test('Queued image bytes survive reopening the account database', () async {
    final directory = await Directory.systemTemp.createTemp('studymate_images');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/account.db');
    StudyDatabase open() => StudyDatabase(NativeDatabase(file), 'owner');
    final original = open();
    final repository = StudyRepository(original);
    final bytes = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO2X8uoAAAAASUVORK5CYII=',
    );
    late String noteId;
    late String imageId;
    try {
      await repository.addSubject('Vật lý', '');
      final subject = (await repository.watchSubjects().first).single;
      await repository.addNote(
        subjectId: subject.id,
        title: 'Bài tập',
        content: 'Ảnh đề bài',
        keyTakeaway: '',
        images: [bytes],
      );
      noteId = (await repository.watchNotes().first).single.id;
      imageId = (await repository.watchNoteImages(noteId).first).single.id;
    } finally {
      await original.close();
    }

    final reopened = open();
    addTearDown(reopened.close);
    final afterRestart = StudyRepository(reopened);
    expect((await afterRestart.watchNotes().first).single.id, noteId);
    final image = (await afterRestart.watchNoteImages(noteId).first).single;
    expect(image.id, imageId);
    expect(image.bytes, orderedEquals(bytes));
    expect(image.uploaded, isFalse);
    expect(await afterRestart.watchNoteImages('different-note').first, isEmpty);
  });
}
