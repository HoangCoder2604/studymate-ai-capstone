import '../../core/l10n/study_localizations.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/figma_scaffold.dart';
import '../../data/providers/study_providers.dart';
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
      appBar: AppBar(title: Text(context.tr("Hướng dẫn trước khi làm bài"))),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            FigmaHeroBanner(
              badge: context.tr("Sẵn sàng kiểm tra"),
              title: context.tr("Bạn đã sẵn sàng?"),
              subtitle: context.tr(
                "Bộ câu hỏi AI được biên soạn từ ghi chú \"{0}\".",
                [session.title],
              ),
              color: AppTheme.accentAmber,
              textColor: Colors.black,
            ),
            const SizedBox(height: 16),
            FigmaSectionCard(
              badge: context.tr("Quy mô bài thi"),
              badgeColor: AppTheme.accentAmber,
              title: context.tr("{0} câu hỏi trắc nghiệm", [
                session.questions.length,
              ]),
              subtitle: context.tr(
                "Mức độ: {0} • Mỗi câu có 4 lựa chọn A, B, C, D.",
                [context.tr(session.difficulty)],
              ),
            ),
            const SizedBox(height: 10),
            FigmaSectionCard(
              badge: context.tr("Chế độ hỗ trợ"),
              badgeColor: AppTheme.accentTeal,
              title: context.tr("Tự động chấm điểm & Giải thích AI"),
              subtitle: context.tr(
                "Bạn có thể tạm dừng bất cứ lúc nào và xem lại đáp án chi tiết.",
              ),
            ),
            const Spacer(),
            FigmaPrimaryButton(
              label: context.tr("Bắt đầu làm bài"),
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
      backgroundColor: AppTheme.cardOf(context),
      isDismissible: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              context.tr("Tạm dừng bài trắc nghiệm"),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              context.tr("Nghỉ một chút nhé! Bạn đã hoàn thành {0}/{1} câu.", [
                _answers.length,
                widget.quiz.questions.length,
              ]),
              style: TextStyle(color: AppTheme.textSecondaryOf(context)),
            ),
            const SizedBox(height: 20),
            FigmaPrimaryButton(
              label: context.tr("Tiếp tục làm bài"),
              color: AppTheme.accentAmber,
              textColor: Colors.black,
              onPressed: () {
                Navigator.pop(ctx);
                setState(() => _paused = false);
              },
            ),
            const SizedBox(height: 10),
            FigmaPrimaryButton(
              label: context.tr("Thoát về trang chủ"),
              color: AppTheme.bgOf(context),
              textColor: AppTheme.textPrimaryOf(context),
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

  Future<void> _autoGenerateFlashcardsFromQuiz(
    SavedQuiz quiz,
    QuizResultModel result,
  ) async {
    final notifier = ref.read(flashcardsProvider.notifier);
    final existingFronts = ref
        .read(flashcardsProvider)
        .map((c) => c.front.trim().toLowerCase())
        .toSet();

    final wrongQuestions = <QuestionModel>[];
    for (int i = 0; i < quiz.questions.length; i++) {
      final q = quiz.questions[i];
      if (result.userAnswers[i] != q.correctIndex) {
        wrongQuestions.add(q);
      }
    }
    final targetQuestions =
        wrongQuestions.isNotEmpty ? wrongQuestions : quiz.questions;

    for (final q in targetQuestions) {
      final front = q.questionText.trim();
      if (front.isEmpty || existingFronts.contains(front.toLowerCase())) {
        continue;
      }
      final correctOpt = (q.correctIndex >= 0 && q.correctIndex < q.options.length)
          ? q.options[q.correctIndex]
          : '';
      final back = 'Đáp án đúng: $correctOpt';
      final example = q.explanation.trim().isNotEmpty
          ? 'Giải thích: ${q.explanation.trim()}'
          : 'Ôn tập từ bài trắc nghiệm: ${quiz.title}';

      await notifier.addFlashcard(quiz.title, front, back, example);
      existingFronts.add(front.toLowerCase());
    }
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
      await _autoGenerateFlashcardsFromQuiz(quiz, result);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr("Không lưu được kết quả. Hãy thử lại.")),
        ),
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
        title: Text(
          context.tr("Câu hỏi {0} / {1}", [_index + 1, questions.length]),
        ),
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
                backgroundColor: AppTheme.cardOf(context),
                color: AppTheme.accentAmber,
              ),
            ),
            const SizedBox(height: 18),
            FigmaSectionCard(
              badge: context.tr("Câu hỏi {0}", [_index + 1]),
              badgeColor: AppTheme.accentAmber,
              title: q.questionText,
              subtitle: context.tr("Chọn một đáp án chính xác nhất bên dưới"),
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
                          ? AppTheme.accentAmber.withValues(alpha: 0.16)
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
                              color: isSelected
                                  ? Colors.black
                                  : AppTheme.textPrimaryOf(context),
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
                  ? context.tr("Đang lưu kết quả…")
                  : _index < questions.length - 1
                  ? context.tr("Câu tiếp theo")
                  : context.tr("Hoàn tất & Xem kết quả"),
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
class QuizResultScreen extends ConsumerStatefulWidget {
  final QuizResultModel result;
  const QuizResultScreen({super.key, required this.result});

  @override
  ConsumerState<QuizResultScreen> createState() => _QuizResultScreenState();
}

class _QuizResultScreenState extends ConsumerState<QuizResultScreen> {
  bool _preparingCards = false;

  Future<void> _openAutoFlashcards() async {
    if (_preparingCards) return;
    setState(() => _preparingCards = true);
    try {
      final result = widget.result;
      final notifier = ref.read(flashcardsProvider.notifier);
      final existingFronts = ref
          .read(flashcardsProvider)
          .map((c) => c.front.trim().toLowerCase())
          .toSet();

      final wrongQuestions = <QuestionModel>[];
      for (int i = 0; i < result.questions.length; i++) {
        final q = result.questions[i];
        if (result.userAnswers[i] != q.correctIndex) {
          wrongQuestions.add(q);
        }
      }
      final targetQuestions =
          wrongQuestions.isNotEmpty ? wrongQuestions : result.questions;

      for (final q in targetQuestions) {
        final front = q.questionText.trim();
        if (front.isEmpty || existingFronts.contains(front.toLowerCase())) {
          continue;
        }
        final correctOpt =
            (q.correctIndex >= 0 && q.correctIndex < q.options.length)
                ? q.options[q.correctIndex]
                : '';
        final back = 'Đáp án đúng: $correctOpt';
        final example = q.explanation.trim().isNotEmpty
            ? 'Giải thích: ${q.explanation.trim()}'
            : 'Ôn tập từ bài trắc nghiệm: ${result.quizTitle}';

        await notifier.addFlashcard(result.quizTitle, front, back, example);
        existingFronts.add(front.toLowerCase());
      }
    } finally {
      if (mounted) {
        setState(() => _preparingCards = false);
      }
    }

    if (!mounted) return;
    final deckParam = Uri.encodeComponent(widget.result.quizTitle);
    context.push('/flashcards?deck=$deckParam');
  }

  @override
  Widget build(BuildContext context) {
    final result = widget.result;
    final percent = ((result.score / result.totalQuestions) * 100).round();

    return FigmaScaffold(
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            context.tr("Hoàn thành bài trắc nghiệm 🎉"),
            style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 16),
          FigmaHeroBanner(
            badge: context.tr("Kết quả tổng hợp"),
            title: context.tr("{0}% — {1}/{2} câu đúng", [
              percent,
              result.score,
              result.totalQuestions,
            ]),
            subtitle: context.tr(
              "Thời gian hoàn thành: {0} giây • Đã tự động tạo thẻ ghi nhớ ôn tập.",
              [result.durationSeconds],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            context.tr("Đáp án & Giải thích chi tiết"),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          ...List.generate(result.questions.length, (i) {
            final q = result.questions[i];
            final correct = result.userAnswers[i] == q.correctIndex;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: FigmaSectionCard(
                badge: correct
                    ? context.tr("Câu {0} • Chính xác", [i + 1])
                    : context.tr("Câu {0} • Cần ôn lại", [i + 1]),
                badgeColor: correct
                    ? AppTheme.accentTeal
                    : AppTheme.accentAmber,
                title: q.questionText,
                subtitle: context.tr("Đáp án đúng: {0}\nGiải thích: {1}", [
                  q.options[q.correctIndex],
                  q.explanation,
                ]),
              ),
            );
          }),
          const SizedBox(height: 16),
          FigmaPrimaryButton(
            label: _preparingCards
                ? context.tr("Đang chuẩn bị thẻ ôn tập…")
                : context.tr("Ôn tập Flashcard"),
            onPressed: _preparingCards ? null : _openAutoFlashcards,
          ),
          const SizedBox(height: 10),
          FigmaPrimaryButton(
            label: context.tr("Về trang chủ"),
            color: AppTheme.cardOf(context),
            textColor: AppTheme.textPrimaryOf(context),
            onPressed: () => context.go('/home'),
          ),
        ],
      ),
    );
  }
}
