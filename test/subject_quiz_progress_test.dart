import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studymate_ai/data/providers/study_providers.dart';
import 'package:studymate_ai/domain/models/study_models.dart';

void main() {
  test('Tiến độ tính theo tổng câu và tách riêng các môn trùng tên', () async {
    SubjectModel subject(String id, String name) => SubjectModel(
      id: id,
      name: name,
      description: '',
      progressText: '',
      mastery: 0.1,
    );

    QuizResultModel attempt(
      String id,
      String name,
      int score,
      int total, {
      String? subjectId,
    }) => QuizResultModel(
      id: id,
      quizTitle: 'Ôn tập',
      subjectName: name,
      subjectId: subjectId,
      score: score,
      totalQuestions: total,
      durationSeconds: 20,
      completedAt: DateTime(2026),
      questions: [],
      userAnswers: {},
    );

    final container = ProviderContainer(
      overrides: [
        localSubjectsProvider.overrideWith(
          (_) => Stream.value([
            subject('english', 'English'),
            subject('physics', 'Vật lý'),
            subject('second-physics', 'Vật lý'),
            subject('new', 'Môn mới'),
          ]),
        ),
        quizHistoryProvider.overrideWithValue([
          attempt('a1', ' English ', 1, 2),
          attempt('a2', 'English', 6, 8, subjectId: 'english'),
          attempt('a3', 'Vật lý', 2, 4, subjectId: 'physics'),
          attempt('a4', 'Vật lý', 4, 4),
        ]),
      ],
    );
    addTearDown(container.dispose);
    await container.read(localSubjectsProvider.future);

    expect(container.read(subjectQuizProgressProvider), {
      'english': 0.7,
      'physics': 0.5,
    });
  });
}
