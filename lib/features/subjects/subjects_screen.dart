import '../../core/l10n/study_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/figma_scaffold.dart';
import '../../data/providers/study_providers.dart';
import '../../domain/models/study_models.dart';

class SubjectsScreen extends ConsumerStatefulWidget {
  const SubjectsScreen({super.key});

  @override
  ConsumerState<SubjectsScreen> createState() => _SubjectsScreenState();
}

class _SubjectsScreenState extends ConsumerState<SubjectsScreen> {
  String _query = '';

  void _showAddSubjectSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppTheme.cardOf(context),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _AddSubjectSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final subjects = ref
        .watch(subjectsProvider)
        .where((s) => s.name.toLowerCase().contains(_query.toLowerCase()))
        .toList();
    final noteCounts = <String, int>{};
    for (final note in ref.watch(notesProvider)) {
      noteCounts.update(
        note.subjectId,
        (count) => count + 1,
        ifAbsent: () => 1,
      );
    }

    return FigmaScaffold(
      orbColor: AppTheme.accentBlue,
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            context.tr("Môn học của tôi"),
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            context.tr("Quản lý tài liệu học tập theo từng học phần"),
            style: TextStyle(color: AppTheme.textSecondaryOf(context), fontSize: 13),
          ),
          const SizedBox(height: 16),
          TextField(
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              hintText: context.tr("Tìm kiếm môn học..."),
              prefixIcon: Icon(Icons.search, color: AppTheme.textSecondary),
            ),
          ),
          const SizedBox(height: 16),
          ...subjects.map(
            (sub) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: FigmaSectionCard(
                badge: context.tr("Học phần"),
                badgeColor: AppTheme.accentBlue,
                title: sub.name,
                subtitle: context.tr("{0} ghi chú", [noteCounts[sub.id] ?? 0]),
                trailing: Icon(
                  Icons.chevron_right,
                  color: AppTheme.textSecondaryOf(context),
                ),
                onTap: () => context.push('/subject-detail/${sub.id}'),
              ),
            ),
          ),
          const SizedBox(height: 12),
          FigmaPrimaryButton(
            label: context.tr("Thêm môn học mới"),
            icon: Icons.add,
            onPressed: _showAddSubjectSheet,
          ),
        ],
      ),
    );
  }
}

class _AddSubjectSheet extends ConsumerStatefulWidget {
  const _AddSubjectSheet();

  @override
  ConsumerState<_AddSubjectSheet> createState() => _AddSubjectSheetState();
}

class _AddSubjectSheetState extends ConsumerState<_AddSubjectSheet> {
  final _name = TextEditingController();
  final _description = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty || _saving) return;
    final description = _description.text.trim();
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(subjectsProvider.notifier)
          .addSubject(
            name,
            description.isEmpty
                ? 'Tài liệu môn học & bộ câu hỏi AI'
                : description,
          );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = context.tr("Không lưu được môn học. Hãy thử lại.");
      });
      return;
    }
    if (mounted && ModalRoute.of(context)?.isCurrent == true) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            context.tr("Thêm môn học mới"),
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _name,
            decoration: InputDecoration(hintText: context.tr("Tên môn học...")),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _description,
            decoration: InputDecoration(
              hintText: context.tr("Mô tả học phần..."),
            ),
          ),
          if (_error != null)
            Text(_error!, style: const TextStyle(color: AppTheme.accentRose)),
          const SizedBox(height: 16),
          FigmaPrimaryButton(
            label: _saving
                ? context.tr("Đang lưu môn học…")
                : context.tr("Lưu môn học"),
            onPressed: _saving ? null : _save,
          ),
        ],
      ),
    );
  }
}

// Frame Figma: Chi tiết môn học (màu xanh dương Sky)
class SubjectDetailScreen extends ConsumerWidget {
  final SubjectModel subject;
  const SubjectDetailScreen({super.key, required this.subject});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notes = ref
        .watch(notesProvider)
        .where((n) => n.subjectId == subject.id)
        .toList();
    final progress = ref.watch(subjectQuizProgressProvider)[subject.id] ?? 0;

    return FigmaScaffold(
      orbColor: AppTheme.accentBlue,
      appBar: AppBar(
        title: Text(context.tr("Chi tiết môn {0}", [subject.name])),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          FigmaHeroBanner(
            badge: context.tr("Tổng quan học phần"),
            title: subject.name,
            subtitle: context.tr(subject.description),
            color: AppTheme.accentBlue,
          ),
          const SizedBox(height: 14),
          FigmaSectionCard(
            badge: context.tr("Tỉ lệ trả lời đúng"),
            badgeColor: AppTheme.accentBlue,
            title: '${(progress * 100).round()}%',
            subtitle: context.tr("{0} ghi chú", [notes.length]),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.tr("Danh sách bài học ({0})", [notes.length]),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              TextButton.icon(
                onPressed: () =>
                    context.push('/note-editor?subjectId=${subject.id}'),
                icon: const Icon(Icons.add, size: 18),
                label: Text(context.tr("Thêm bài")),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (notes.isEmpty)
            FigmaSectionCard(
              title: context.tr("Chưa có ghi chú nào"),
              subtitle: context.tr(
                "Bấm \"Thêm bài\" để tạo ghi chú đầu tiên cho môn học này.",
              ),
            )
          else
            ...notes.map(
              (n) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: FigmaSectionCard(
                  badge: n.isSynced
                      ? context.tr("Đã đồng bộ")
                      : context.tr("Lưu Offline"),
                  badgeColor: n.isSynced
                      ? AppTheme.accentTeal
                      : AppTheme.accentAmber,
                  title: n.title,
                  subtitle: n.keyTakeaway,
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/note-detail/${n.id}'),
                ),
              ),
            ),
          const SizedBox(height: 16),
          FigmaPrimaryButton(
            label: context.tr("Ôn tập môn học này với AI"),
            color: AppTheme.accentBlue,
            icon: Icons.auto_awesome,
            onPressed: () => context.push(
              notes.isNotEmpty
                  ? '/ai-generator?noteId=${notes.first.id}'
                  : '/ai-generator',
            ),
          ),
        ],
      ),
    );
  }
}
