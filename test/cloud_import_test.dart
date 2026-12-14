import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studymate_ai/data/local/study_database.dart';
import 'package:studymate_ai/data/repositories/study_repository.dart';

void main() {
  test(
    'Tải dữ liệu và quan hệ về Drift, giữ thay đổi chưa gửi và mở lại offline',
    () async {
      final dir = Directory.systemTemp.createTempSync(
        'studymate_cloud_import_',
      );
      final file = File('${dir.path}/download.sqlite');
      StudyDatabase? openDatabase;
      addTearDown(() async {
        await openDatabase?.close();
        dir.deleteSync(recursive: true);
      });
      var db = StudyDatabase(NativeDatabase(file), 'account');
      openDatabase = db;
      var repository = StudyRepository(db);
      final snapshot = <String, Map<String, Map<String, dynamic>>>{
        'subjects': {
          's1': {
            'name': 'Vật lý',
            'description': '',
            'progress_text': '',
            'mastery': 0,
          },
        },
        'notes': {
          'n1': {
            'subject_id': 's1',
            'title': 'Lực',
            'content': 'Nội dung từ đám mây',
            'key_takeaway': 'Newton',
            'updated_at_micros': 123,
          },
        },
        'flashcards': {
          'f1': {
            'deck_name': 'Vật lý',
            'front': 'Đơn vị của lực',
            'back': 'Newton',
            'example': '1 N',
            'memory_rating': 'Khó',
          },
        },
        'quizzes': {
          'q1': {
            'title': 'Ôn tập',
            'subject_name': 'Vật lý',
            'difficulty': 'Dễ',
            'questions_json':
                '[{"id":"1","text":"Đơn vị của lực?","options":["N","kg"],"correctIndex":0,"explanation":"Newton"}]',
            'created_at_micros': 456,
          },
        },
        'quizAttempts': {
          'a1': {
            'quiz_id': 'q1',
            'score': 1,
            'duration_seconds': 10,
            'completed_at_micros': 789,
            'answers_json': '[0]',
          },
        },
        'profiles': {
          '1': {'name': 'Quyền', 'goal': 'Ôn Vật lý'},
        },
        'studyTasks': {
          't1': {
            'title': 'Ôn định luật Newton',
            'created_at': 1780000000,
            'completed_at': 1780003600,
          },
        },
        'studySessions': {
          'sunday': {
            'title': 'Học Vật lý',
            'weekday_mask': 0x40,
            'start_minute': 1140,
            'end_minute': 1200,
            'details': 'Luyện bài tập',
          },
        },
      };

      await db.applyCloudSnapshot(snapshot, isCurrentAccount: () => true);
      expect((await repository.watchNotes().first).single.isSynced, isTrue);
      expect((await repository.getAttempt('a1'))?.subjectId, isNull);
      expect((await repository.watchAttempts().first).single.userAnswers, {
        0: 0,
      });
      expect(
        (await repository.watchFlashcards().first).single.memoryRating,
        'Khó',
      );
      expect(await db.select(db.syncChanges).get(), isEmpty);

      await repository.rateCard('f1', 'Tốt');
      snapshot['flashcards']!['f1']!['memory_rating'] = 'Quên';
      snapshot['quizzes']!['q1']!['subject_id'] = 's1';
      snapshot['subjects']!.clear();
      snapshot['notes']!.clear();
      snapshot['profiles']!['1']!['goal'] = 'Ôn trắc nghiệm';
      await db.applyCloudSnapshot(snapshot, isCurrentAccount: () => true);
      final outbox = await db.select(db.syncChanges).get();
      expect(outbox.single.collection, 'flashcards');
      expect(outbox.single.payload, contains('Tốt'));
      expect(await repository.watchNotes().first, isEmpty);
      expect(await repository.watchSubjects().first, isEmpty);
      expect((await repository.getAttempt('a1'))?.subjectId, 's1');
      await db.close();

      db = StudyDatabase(NativeDatabase(file), 'account');
      openDatabase = db;
      repository = StudyRepository(db);
      expect(
        (await repository.watchFlashcards().first).single.memoryRating,
        'Tốt',
      );
      expect(
        (await repository.getQuiz('q1'))?.questions.single.explanation,
        'Newton',
      );
      expect((await repository.getAttempt('a1'))?.score, 1);
      final task = (await repository.watchStudyTasks().first).single;
      expect(task.title, 'Ôn định luật Newton');
      expect(task.completedAt, isNotNull);
      final session = (await repository.watchStudySchedule().first).single;
      expect(session.title, 'Học Vật lý');
      expect(session.weekdayMask, 0x40);
      expect(session.startMinute, 1140);
      expect(session.endMinute, 1200);
      expect(await repository.watchProfile().first, (
        name: 'Quyền',
        goal: 'Ôn trắc nghiệm',
      ));
    },
  );
}
