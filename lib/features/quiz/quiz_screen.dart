import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/figma_scaffold.dart';
import '../../data/repositories/study_repository.dart';
import '../../domain/models/study_models.dart';

class QuizScreen extends ConsumerStatefulWidget {
  final String title;
  final List<QuestionModel> questions;

  const QuizScreen({super.key, required this.title, required this.questions});

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  int _index = 0;
  bool _saving = false;
  final Map<int, int> _answers = {};

  Future<void> _finish() async {
    if (_saving) return;
    setState(() => _saving = true);
    int score = 0;
    for (int i = 0; i < widget.questions.length; i++) {
      if (_answers[i] == widget.questions[i].correctIndex) score++;
    }
    final result = QuizResultModel(
      id: 'res_${DateTime.now().millisecondsSinceEpoch}',
      quizTitle: widget.title,
      subjectName: widget.title,
      score: score,
      totalQuestions: widget.questions.length,
      durationSeconds: 0,
      completedAt: DateTime.now(),
      questions: widget.questions,
      userAnswers: Map.from(_answers),
    );
    try {
      await ref.read(studyRepositoryProvider).saveResult(result);
      if (mounted) context.pushReplacement('/quiz-result/${result.id}');
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không lưu được kết quả. Hãy thử lại.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.questions[_index];
    final progress = (_index + 1) / widget.questions.length;

    return FigmaScaffold(
      orbColor: AppTheme.accentAmber,
      appBar: AppBar(
        title: Text('Câu hỏi ${_index + 1} / ${widget.questions.length}'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 7,
                backgroundColor: AppTheme.cardOf(context),
                color: AppTheme.accentAmber,
              ),
            ),
            const SizedBox(height: 18),
            FigmaSectionCard(
              badge: 'Câu hỏi ${_index + 1}',
              badgeColor: AppTheme.accentAmber,
              title: q.questionText,
              subtitle: 'Chọn một đáp án chính xác nhất bên dưới',
            ),
            const SizedBox(height: 16),
            ...List.generate(q.options.length, (optIdx) {
              final isSelected = _answers[_index] == optIdx;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: InkWell(
                  onTap: () => setState(() => _answers[_index] = optIdx),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppTheme.accentAmber.withOpacity(0.15)
                          : AppTheme.cardOf(context),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isSelected
                            ? AppTheme.accentAmber
                            : AppTheme.borderOf(context),
                      ),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 14,
                          backgroundColor: isSelected
                              ? AppTheme.accentAmber
                              : AppTheme.cardElevatedOf(context),
                          child: Text(
                            String.fromCharCode(65 + optIdx),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: isSelected ? Colors.black : AppTheme.textPrimaryOf(context),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            q.options[optIdx],
                            style: const TextStyle(fontSize: 14),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
            const Spacer(),
            FigmaPrimaryButton(
              label: _index < widget.questions.length - 1
                  ? 'Câu tiếp theo'
                  : 'Nộp bài & Xem kết quả',
              color: AppTheme.accentAmber,
              textColor: Colors.black,
              onPressed: _answers[_index] == null
                  ? null
                  : () {
                      if (_index < widget.questions.length - 1) {
                        setState(() => _index++);
                      } else {
                        _finish();
                      }
                    },
            ),
          ],
        ),
      ),
    );
  }
}
