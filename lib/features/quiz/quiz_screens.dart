import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/figma_scaffold.dart';
import '../../data/repositories/study_repository.dart';
import '../../domain/models/study_models.dart';

// Frame Figma: Hướng dẫn trước khi làm bài trắc nghiệm
class QuizIntroScreen extends StatelessWidget {
  final SavedQuiz session;
  const QuizIntroScreen({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    return FigmaScaffold(
      orbColor: AppTheme.accentAmber,
      appBar: AppBar(title: const Text('Hướng dẫn trước khi làm bài')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            FigmaHeroBanner(
              badge: 'Sẵn sàng kiểm tra',
              title: 'Bạn đã sẵn sàng?',
              subtitle:
                  'Bộ câu hỏi AI được biên soạn từ ghi chú "${session.title}".',
              color: AppTheme.accentAmber,
              textColor: Colors.black,
            ),
            const SizedBox(height: 16),
            FigmaSectionCard(
              badge: 'Quy mô bài thi',
              badgeColor: AppTheme.accentAmber,
              title: '${session.questions.length} câu hỏi trắc nghiệm',
              subtitle:
                  'Mức độ: ${session.difficulty} • Mỗi câu có 4 lựa chọn A, B, C, D.',
            ),
            const SizedBox(height: 10),
            const FigmaSectionCard(
              badge: 'Chế độ hỗ trợ',
              badgeColor: AppTheme.accentTeal,
              title: 'Tự động chấm điểm & Giải thích AI',
              subtitle:
                  'Bạn có thể tạm dừng bất cứ lúc nào và xem lại đáp án chi tiết.',
            ),
            const Spacer(),
            FigmaPrimaryButton(
              label: 'Bắt đầu làm bài',
              color: AppTheme.accentAmber,
              textColor: Colors.black,
              onPressed: () => context.pushReplacement('/quiz/${session.id}'),
            ),
          ],
        ),
      ),
    );
  }
}

// Frame Figma: Câu hỏi 1..N + Tạm dừng bài trắc nghiệm
class QuizScreen extends ConsumerStatefulWidget {
  final SavedQuiz quiz;

  const QuizScreen({super.key, required this.quiz});

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  int _index = 0;
  int _elapsedSeconds = 0;
  bool _paused = false;
  bool _saving = false;
  Timer? _timer;
  final Map<int, int> _answers = {};
  final _attemptId = const Uuid().v4();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!_paused && !_saving && mounted) {
        setState(() => _elapsedSeconds++);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _showPauseSheet() {
    setState(() => _paused = true);
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.cardDark,
      isDismissible: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Tạm dừng bài trắc nghiệm',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              'Nghỉ một chút nhé! Bạn đã hoàn thành ${_answers.length}/${widget.quiz.questions.length} câu.',
              style: const TextStyle(color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 20),
            FigmaPrimaryButton(
              label: 'Tiếp tục làm bài',
              color: AppTheme.accentAmber,
              textColor: Colors.black,
              onPressed: () {
                Navigator.pop(ctx);
                setState(() => _paused = false);
              },
            ),
            const SizedBox(height: 10),
            FigmaPrimaryButton(
              label: 'Thoát về trang chủ',
              color: AppTheme.bgDark,
              onPressed: () {
                Navigator.pop(ctx);
                context.go('/home');
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _finish() async {
    if (_saving) return;
    final quiz = widget.quiz;
    setState(() => _saving = true);
    int score = 0;
    for (int i = 0; i < quiz.questions.length; i++) {
      if (_answers[i] == quiz.questions[i].correctIndex) score++;
    }
    final result = QuizResultModel(
      id: _attemptId,
      quizTitle: quiz.title,
      subjectName: quiz.subjectName,
      score: score,
      totalQuestions: quiz.questions.length,
      durationSeconds: _elapsedSeconds,
      completedAt: DateTime.now(),
      questions: quiz.questions,
      userAnswers: Map.from(_answers),
    );
    try {
      await ref.read(studyRepositoryProvider).saveAttempt(quiz.id, result);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không lưu được kết quả. Hãy thử lại.')),
      );
      return;
    }
    if (mounted && ModalRoute.of(context)?.isCurrent == true) {
      context.pushReplacement('/quiz-result/${result.id}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final questions = widget.quiz.questions;
    final q = questions[_index];
    final progress = (_index + 1) / questions.length;

    return FigmaScaffold(
      orbColor: AppTheme.accentAmber,
      appBar: AppBar(
        title: Text('Câu hỏi ${_index + 1} / ${questions.length}'),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.pause_circle_outline_rounded,
              color: AppTheme.accentAmber,
            ),
            onPressed: _saving ? null : _showPauseSheet,
          ),
        ],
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
                backgroundColor: AppTheme.cardDark,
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
                  onTap: _saving
                      ? null
                      : () => setState(() => _answers[_index] = optIdx),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppTheme.accentAmber.withOpacity(0.16)
                          : AppTheme.cardDark,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isSelected
                            ? AppTheme.accentAmber
                            : AppTheme.borderDark,
                      ),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 14,
                          backgroundColor: isSelected
                              ? AppTheme.accentAmber
                              : AppTheme.cardElevated,
                          child: Text(
                            String.fromCharCode(65 + optIdx),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: isSelected ? Colors.black : Colors.white,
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
              label: _saving
                  ? 'Đang lưu kết quả…'
                  : _index < questions.length - 1
                  ? 'Câu tiếp theo'
                  : 'Hoàn tất & Xem kết quả',
              color: AppTheme.accentAmber,
              textColor: Colors.black,
              onPressed: _saving || _answers[_index] == null
                  ? null
                  : () {
                      if (_index < questions.length - 1) {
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

// Frame Figma: Hoàn thành bài trắc nghiệm 🎉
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
          FigmaHeroBanner(
            badge: 'Kết quả tổng hợp',
            title:
                '$percent% — ${result.score}/${result.totalQuestions} câu đúng',
            subtitle:
                'Thời gian hoàn thành: ${result.durationSeconds} giây • Đã lưu vào lịch sử học tập.',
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
                badge: correct
                    ? 'Câu ${i + 1} • Chính xác'
                    : 'Câu ${i + 1} • Cần ôn lại',
                badgeColor: correct
                    ? AppTheme.accentTeal
                    : AppTheme.accentAmber,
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
            color: AppTheme.cardDark,
            onPressed: () => context.go('/home'),
          ),
        ],
      ),
    );
  }
}
