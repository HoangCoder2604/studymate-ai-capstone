import '../../core/l10n/study_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/figma_scaffold.dart';
import '../../data/providers/study_providers.dart';

// Frames Figma: Thống kê học tập, Phân tích theo môn & Thành tích học tập
class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(quizHistoryProvider);
    final savedQuizzes = ref.watch(savedQuizzesProvider);
    final subjects = ref.watch(subjectsProvider);
    final progressBySubject = ref.watch(subjectQuizProgressProvider);
    final stats = ref.watch(studyStatsProvider);

    return FigmaScaffold(
      orbColor: AppTheme.accentBlue,
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            context.tr("Thống kê & Thành tích"),
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 16),
          FigmaHeroBanner(
            badge: context.tr("Danh hiệu hiện tại"),
            title: context.tr(stats.rankTitle),
            subtitle: context
                .tr("{0} lượt làm bài • Điểm TB {1}/10 • Chuỗi {2} ngày", [
                  stats.completedQuizzes,
                  stats.averageScoreOutOf10.toStringAsFixed(1),
                  stats.streakDays,
                ]),
          ),
          const SizedBox(height: 18),
          Text(
            context.tr("Phân tích theo môn học"),
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          ...subjects.map((sub) {
            final progress = progressBySubject[sub.id] ?? 0.0;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.cardOf(context),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.borderOf(context)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          sub.name,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          '${(progress * 100).round()}%',
                          style: const TextStyle(
                            color: AppTheme.accentBlue,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 6,
                        backgroundColor: AppTheme.borderOf(context),
                        color: AppTheme.accentBlue,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 14),
          Text(
            context.tr("Bộ câu hỏi đã lưu"),
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          ...savedQuizzes.when(
            data: (quizzes) => quizzes.isEmpty
                ? [Text(context.tr("Chưa có bộ câu hỏi đã lưu."))]
                : [
                    for (final quiz in quizzes)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: FigmaSectionCard(
                          title: quiz.title,
                          subtitle: context.tr("{0} • {1} câu • {2}", [
                            quiz.subjectName,
                            quiz.questions.length,
                            context.tr(quiz.difficulty),
                          ]),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => context.push('/quiz-intro/${quiz.id}'),
                        ),
                      ),
                  ],
            error: (_, __) => [
              Text(context.tr("Không đọc được bộ câu hỏi đã lưu.")),
            ],
            loading: () => [const LinearProgressIndicator()],
          ),
          const SizedBox(height: 14),
          Text(
            context.tr("Lịch sử làm bài gần đây"),
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          if (history.isEmpty)
            FigmaSectionCard(
              title: context.tr("Chưa có bài kiểm tra đã hoàn thành"),
              subtitle: context.tr(
                "Hãy tạo một bộ câu hỏi AI và hoàn thành bài quiz để lưu tại đây.",
              ),
            )
          else
            ...history.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: FigmaSectionCard(
                  badge: context.tr("{0} • Đã lưu Offline", [item.subjectName]),
                  badgeColor: AppTheme.accentTeal,
                  title: item.quizTitle,
                  subtitle: context.tr("Điểm số: {0}/{1} • {2}s", [
                    item.score,
                    item.totalQuestions,
                    item.durationSeconds,
                  ]),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/quiz-result/${item.id}'),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
