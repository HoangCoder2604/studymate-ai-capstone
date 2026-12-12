import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/study_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/figma_scaffold.dart';
import '../../data/local/study_database.dart';
import '../../data/repositories/study_repository.dart';
import 'weekly_study_schedule.dart';

final _studyTasksProvider = StreamProvider.autoDispose<List<LocalStudyTask>>(
  (ref) => ref.watch(studyRepositoryProvider).watchStudyTasks(),
);

class StudyTasksAndScheduleScreen extends ConsumerWidget {
  const StudyTasksAndScheduleScreen({super.key});

  Future<void> _editTask(
    BuildContext context,
    StudyRepository repository, {
    LocalStudyTask? task,
  }) async {
    var draft = task?.title ?? '';
    final title = await showDialog<String>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) {
          void submit() {
            if (draft.isNotEmpty) Navigator.pop(dialogContext, draft);
          }

          return AlertDialog(
            insetPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 20,
            ),
            constraints: const BoxConstraints(maxWidth: 500),
            scrollable: true,
            title: Text(
              context.tr(task == null ? 'Thêm nhiệm vụ' : 'Chỉnh sửa nhiệm vụ'),
            ),
            content: SizedBox(
              width: 452,
              child: TextFormField(
                initialValue: task?.title,
                autofocus: task == null,
                minLines: 4,
                maxLines: 4,
                keyboardType: TextInputType.multiline,
                textCapitalization: TextCapitalization.sentences,
                textAlignVertical: TextAlignVertical.top,
                decoration: InputDecoration(
                  labelText: context.tr('Tên nhiệm vụ'),
                  alignLabelWithHint: true,
                ),
                onChanged: (text) => setState(() => draft = text.trim()),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text(context.tr('Hủy')),
              ),
              FilledButton(
                onPressed: draft.isEmpty ? null : submit,
                child: Text(context.tr(task == null ? 'Thêm' : 'Lưu thay đổi')),
              ),
            ],
          );
        },
      ),
    );
    if (title == null || !context.mounted) return;
    await _saveTask(
      context,
      () => task == null
          ? repository.addStudyTask(title)
          : repository.renameStudyTask(task.id, title),
    );
  }

  Future<void> _confirmClearCompleted(
    BuildContext context,
    StudyRepository repository,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.tr('Xóa nhiệm vụ đã hoàn thành?')),
        content: Text(
          dialogContext.tr('Tất cả nhiệm vụ đã hoàn thành sẽ bị xóa.'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(dialogContext.tr('Hủy')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(dialogContext.tr('Xóa')),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await _saveTask(context, repository.clearCompletedStudyTasks);
  }

  Future<void> _saveTask(
    BuildContext context,
    Future<void> Function() save,
  ) async {
    try {
      await save();
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('Không lưu được nhiệm vụ. Hãy thử lại.')),
        ),
      );
    }
  }

  Widget _taskTile(
    BuildContext context,
    StudyRepository repository,
    LocalStudyTask task,
  ) {
    final completedAt = task.completedAt;
    return Card(
      key: ValueKey(task.id),
      margin: const EdgeInsets.only(bottom: 8),
      color: AppTheme.cardOf(context),
      child: Row(
        children: [
          Checkbox(
            value: completedAt != null,
            activeColor: AppTheme.accentTeal,
            semanticLabel: context.tr('Hoàn thành nhiệm vụ {0}', [task.title]),
            onChanged: (checked) => _saveTask(
              context,
              () => repository.setStudyTaskCompleted(task.id, checked == true),
            ),
          ),
          Expanded(
            child: InkWell(
              onTap: () => _editTask(context, repository, task: task),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(4, 12, 16, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            task.title,
                            style: completedAt == null
                                ? null
                                : const TextStyle(
                                    decoration: TextDecoration.lineThrough,
                                  ),
                          ),
                          if (completedAt != null)
                            Text(
                              context.tr('Ngày hoàn thành: {0}', [
                                MaterialLocalizations.of(
                                  context,
                                ).formatMediumDate(completedAt),
                              ]),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      Icons.edit_outlined,
                      size: 16,
                      color: AppTheme.textSecondaryOf(context),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(_studyTasksProvider);
    final repository = ref.watch(studyRepositoryProvider);

    return FigmaScaffold(
      orbColor: AppTheme.accentTeal,
      appBar: AppBar(title: Text(context.tr('Nhiệm vụ & Lịch học tuần'))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          tasks.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => Column(
              children: [
                Text(context.tr('Không mở được danh sách nhiệm vụ.')),
                TextButton(
                  onPressed: () => ref.invalidate(_studyTasksProvider),
                  child: Text(context.tr('Thử lại')),
                ),
              ],
            ),
            data: (items) {
              final pending = items.where((task) => task.completedAt == null);
              final completed = items.where((task) => task.completedAt != null);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          context.tr('Nhiệm vụ'),
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          context.tr('{0} / {1} đã hoàn thành', [
                            completed.length,
                            items.length,
                          ]),
                          textAlign: TextAlign.end,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => _editTask(context, repository),
                    icon: const Icon(Icons.add_task),
                    label: Text(context.tr('Thêm nhiệm vụ')),
                  ),
                  const SizedBox(height: 12),
                  if (pending.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Text(context.tr('Chưa có nhiệm vụ cần làm.')),
                    ),
                  for (final task in pending)
                    _taskTile(context, repository, task),
                  if (completed.isNotEmpty)
                    ExpansionTile(
                      initiallyExpanded: true,
                      tilePadding: EdgeInsets.zero,
                      title: Row(
                        children: [
                          Expanded(
                            child: Text(
                              context.tr('Đã hoàn thành ({0})', [
                                completed.length,
                              ]),
                            ),
                          ),
                          IconButton(
                            tooltip: context.tr('Xóa nhiệm vụ đã hoàn thành'),
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () =>
                                _confirmClearCompleted(context, repository),
                          ),
                        ],
                      ),
                      children: [
                        for (final task in completed)
                          _taskTile(context, repository, task),
                      ],
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 20),
          const WeeklyStudySchedule(),
          const SizedBox(height: 18),
          FigmaPrimaryButton(
            label: context.tr('Mở đồng hồ tập trung Pomodoro'),
            color: AppTheme.accentBlue,
            icon: Icons.timer_outlined,
            onPressed: () => context.push('/pomodoro'),
          ),
        ],
      ),
    );
  }
}

// Frame Figma: Đồng hồ tập trung + Tổng kết phiên học
class PomodoroScreen extends StatefulWidget {
  const PomodoroScreen({super.key});

  @override
  State<PomodoroScreen> createState() => _PomodoroScreenState();
}

class _PomodoroScreenState extends State<PomodoroScreen> {
  static const int _initialSeconds = 25 * 60;
  int _remaining = _initialSeconds;
  bool _running = false;
  Timer? _timer;

  void _toggle() {
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
    } else {
      setState(() => _running = true);
      _timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (_remaining > 0) {
          setState(() => _remaining--);
        } else {
          t.cancel();
          setState(() => _running = false);
          _showSessionSummary();
        }
      });
    }
  }

  void _showSessionSummary() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.cardOf(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FigmaHeroBanner(
              badge: context.tr("Tổng kết phiên học"),
              title: context.tr("Hoàn thành phiên tập trung! 🎉"),
              subtitle: context.tr(
                "Bạn đã giữ tập trung sâu 25 phút (+50 điểm kinh nghiệm).",
              ),
            ),
            const SizedBox(height: 18),
            FigmaPrimaryButton(
              label: context.tr("Tiếp tục làm Quiz kiểm tra"),
              onPressed: () {
                Navigator.pop(ctx);
                context.push('/ai-generator');
              },
            ),
          ],
        ),
      ),
    );
  }

  String get _timeText {
    final m = (_remaining ~/ 60).toString().padLeft(2, '0');
    final s = (_remaining % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FigmaScaffold(
      orbColor: AppTheme.accentBlue,
      appBar: AppBar(title: Text(context.tr("Đồng hồ tập trung"))),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            FigmaHeroBanner(
              badge: 'Pomodoro Mode',
              title: context.tr("Tập trung sâu 25 phút"),
              subtitle: context.tr(
                "Tạm gác xao nhãng để hoàn thành mục tiêu học tập.",
              ),
              color: AppTheme.accentBlue,
            ),
            const Spacer(),
            Container(
              width: 225,
              height: 225,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.cardOf(context),
                border: Border.all(color: AppTheme.accentBlue, width: 4),
              ),
              child: Center(
                child: Text(
                  _timeText,
                  style: const TextStyle(
                    fontSize: 44,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2,
                  ),
                ),
              ),
            ),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: FigmaPrimaryButton(
                    label: context.tr("Hoàn thành sớm"),
                    color: AppTheme.cardOf(context),
                    onPressed: _showSessionSummary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FigmaPrimaryButton(
                    label: _running
                        ? context.tr("Tạm dừng")
                        : context.tr("Bắt đầu phiên"),
                    color: AppTheme.accentBlue,
                    onPressed: _toggle,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
