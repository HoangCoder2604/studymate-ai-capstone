import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/figma_scaffold.dart';
import '../../domain/models/study_models.dart';

class QuizResultScreen extends StatelessWidget {
  final QuizResultModel result;
  const QuizResultScreen({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final percent = ((result.score / result.totalQuestions) * 100).round();

    return FigmaScaffold(
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Hoàn thành bài trắc nghiệm 🎉',
            style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 16),
          FigmaSectionCard(
            badge: 'Kết quả tổng hợp',
            badgeColor: AppTheme.accentTeal,
            title: '$percent% — ${result.score}/${result.totalQuestions} câu đúng',
            subtitle: 'Chúc mừng bạn đã hoàn thành bài kiểm tra kiến thức!',
          ),
          const SizedBox(height: 18),
          const Text(
            'Đáp án & Giải thích chi tiết',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          ...List.generate(result.questions.length, (i) {
            final q = result.questions[i];
            final correct = result.userAnswers[i] == q.correctIndex;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: FigmaSectionCard(
                badge: correct ? 'Câu ${i + 1} • Chính xác' : 'Câu ${i + 1} • Cần ôn lại',
                badgeColor: correct ? AppTheme.accentTeal : AppTheme.accentAmber,
                title: q.questionText,
                subtitle:
                    'Đáp án đúng: ${q.options[q.correctIndex]}\nGiải thích: ${q.explanation}',
              ),
            );
          }),
          const SizedBox(height: 16),
          FigmaPrimaryButton(
            label: 'Ôn tập Flashcard',
            onPressed: () => context.push('/flashcards'),
          ),
          const SizedBox(height: 10),
          FigmaPrimaryButton(
            label: 'Về trang chủ',
            color: AppTheme.cardOf(context),
            onPressed: () => context.go('/home'),
          ),
        ],
      ),
    );
  }
}
