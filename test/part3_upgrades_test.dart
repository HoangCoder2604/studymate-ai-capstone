import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studymate_ai/data/auth/firebase_auth_providers.dart';
import 'package:studymate_ai/data/local/study_database.dart';
import 'package:studymate_ai/data/providers/study_providers.dart';
import 'package:studymate_ai/data/repositories/study_repository.dart';
import 'package:studymate_ai/domain/models/study_models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'Xóa môn học có sẵn ghi chú không lỗi khóa ngoại và ghi nhận vào hàng đợi đồng bộ',
    () async {
      final db = StudyDatabase(NativeDatabase.memory(), 'account-cascade-test');
      addTearDown(db.close);
      final repo = StudyRepository(db);

      await repo.addSubject('Toán rời rạc', 'Đồ thị & Logic');
      final subject = (await repo.watchSubjects().first).single;
      await repo.addNote(
        subjectId: subject.id,
        title: 'Chương 1',
        content: 'Mệnh đề và vị từ',
        keyTakeaway: 'Bảng chân trị',
      );
      final note = (await repo.watchNotes().first).single;

      await repo.deleteSubject(subject.id);

      expect(await repo.watchSubjects().first, isEmpty);
      expect(await repo.watchNotes().first, isEmpty);

      final outbox = await db.select(db.syncChanges).get();
      final deletedNote = outbox.where(
        (c) => c.collection == 'notes' && c.documentId == note.id,
      );
      final deletedSubject = outbox.where(
        (c) => c.collection == 'subjects' && c.documentId == subject.id,
      );
      expect(deletedNote.single.payload, isNull);
      expect(deletedSubject.single.payload, isNull);
    },
  );

  test(
    'Thống kê thực tế tính đúng điểm trung bình, số lượt làm và chuỗi ngày học',
    () async {
      final db = StudyDatabase(NativeDatabase.memory(), 'account-stats-test');
      addTearDown(db.close);
      final repo = StudyRepository(db);

      final container = ProviderContainer(
        overrides: [studyDatabaseProvider.overrideWithValue(db)],
      );
      addTearDown(container.dispose);

      await container.read(localSubjectsProvider.future);
      await container.read(localNotesProvider.future);
      await container.read(localFlashcardsProvider.future);
      await container.read(localQuizHistoryProvider.future);

      final emptyStats = container.read(studyStatsProvider);
      expect(emptyStats.completedQuizzes, 0);
      expect(emptyStats.averageScoreOutOf10, 0.0);
      expect(emptyStats.streakDays, 0);

      final now = DateTime.now();
      final yesterday = now.subtract(const Duration(days: 1));
      final questions = List.generate(
        5,
        (i) => QuestionModel(
          id: 'q$i',
          questionText: 'Câu $i',
          options: const ['A', 'B'],
          correctIndex: 0,
          explanation: 'Giải thích',
        ),
      );
      final quizId = await repo.saveQuiz(
        title: 'Quiz 1',
        subjectName: 'Python',
        difficulty: 'Dễ',
        questions: questions,
      );
      await repo.saveAttempt(
        quizId,
        QuizResultModel(
          id: 'att-1',
          quizTitle: 'Quiz 1',
          subjectName: 'Python',
          score: 4,
          totalQuestions: 5,
          durationSeconds: 30,
          completedAt: now,
          questions: questions,
          userAnswers: const {0: 0, 1: 0, 2: 0, 3: 0, 4: 1},
        ),
      );
      await repo.saveAttempt(
        quizId,
        QuizResultModel(
          id: 'att-2',
          quizTitle: 'Quiz 1',
          subjectName: 'Python',
          score: 5,
          totalQuestions: 5,
          durationSeconds: 25,
          completedAt: yesterday,
          questions: questions,
          userAnswers: const {0: 0, 1: 0, 2: 0, 3: 0, 4: 0},
        ),
      );

      // Chờ stream cập nhật.
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final stats = container.read(studyStatsProvider);
      expect(stats.completedQuizzes, 2);
      expect(stats.averageScoreOutOf10, closeTo(9.0, 0.01));
      expect(stats.streakDays, 2);
    },
  );

  test(
    'Lưu interests vào SharedPreferences và lấy displayName mặc định cho tài khoản mới',
    () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final db = StudyDatabase(NativeDatabase.memory(), 'account-profile-test');
      addTearDown(db.close);

      ProviderContainer openContainer() => ProviderContainer(
        overrides: [
          studyDatabaseProvider.overrideWithValue(db),
          studyPreferencesProvider.overrideWithValue(preferences),
          accountDisplayNameProvider.overrideWithValue('Nguyễn Hoàng Quyền'),
        ],
      );

      final first = openContainer();
      await first.read(localProfileProvider.future);
      expect(first.read(userProfileProvider).name, 'Nguyễn Hoàng Quyền');

      await first.read(userProfileProvider.notifier).updateProfile(
        interests: const ['Flutter', 'Firebase', 'AI'],
      );
      first.dispose();

      await preferences.reload();
      final reopened = openContainer();
      addTearDown(reopened.dispose);
      await reopened.read(localProfileProvider.future);
      expect(
        reopened.read(userProfileProvider).interests,
        equals(['Flutter', 'Firebase', 'AI']),
      );
    },
  );
}
