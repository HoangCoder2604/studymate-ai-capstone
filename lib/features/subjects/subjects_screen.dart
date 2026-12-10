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
      backgroundColor: AppTheme.cardDark,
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
      noteCounts.update(note.subjectId, (count) => count + 1, ifAbsent: () => 1);
    }

    return FigmaScaffold(
      orbColor: AppTheme.accentBlue,
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Môn học của tôi',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          const Text('Quản lý tài liệu học tập theo từng học phần',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
          const SizedBox(height: 16),
          TextField(
            onChanged: (v) => setState(() => _query = v),
            decoration: const InputDecoration(
              hintText: 'Tìm kiếm môn học...',
              prefixIcon: Icon(Icons.search, color: AppTheme.textSecondary),
            ),
          ),
          const SizedBox(height: 16),
          ...subjects.map((sub) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: FigmaSectionCard(
                  badge: 'Học phần',
                  badgeColor: AppTheme.accentBlue,
                  title: sub.name,
                  subtitle: '${noteCounts[sub.id] ?? 0} ghi chú',
                  trailing: const Icon(Icons.chevron_right,
                      color: AppTheme.textSecondary),
                  onTap: () => context.push('/subject-detail/${sub.id}'),
                ),
              )),
          const SizedBox(height: 12),
          FigmaPrimaryButton(
            label: 'Thêm môn học / tạo ghi chú',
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
      await ref.read(subjectsProvider.notifier).addSubject(
            name,
            description.isEmpty
                ? 'Tài liệu môn học & bộ câu hỏi AI'
                : description,
          );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'Không lưu được môn học. Hãy thử lại.';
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
          const Text('Thêm môn học mới',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 14),
          TextField(
            controller: _name,
            decoration: const InputDecoration(hintText: 'Tên môn học...'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _description,
            decoration: const InputDecoration(hintText: 'Mô tả học phần...'),
          ),
          if (_error != null)
            Text(_error!, style: const TextStyle(color: AppTheme.accentRose)),
          const SizedBox(height: 16),
          FigmaPrimaryButton(
            label: _saving ? 'Đang lưu môn học…' : 'Lưu môn học',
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
      appBar: AppBar(title: Text('Chi tiết môn ${subject.name}')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          FigmaHeroBanner(
            badge: 'Tổng quan học phần',
            title: subject.name,
            subtitle: subject.description,
            color: AppTheme.accentBlue,
          ),
          const SizedBox(height: 14),
          FigmaSectionCard(
            badge: 'Tiến độ hoàn thành',
            badgeColor: AppTheme.accentBlue,
            title: '${(progress * 100).round()}% mục tiêu học phần',
            subtitle: '${notes.length} ghi chú',
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Danh sách bài học (${notes.length})',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700)),
              TextButton.icon(
                onPressed: () =>
                    context.push('/note-editor?subjectId=${subject.id}'),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Thêm bài'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (notes.isEmpty)
            const FigmaSectionCard(
              title: 'Chưa có ghi chú nào',
              subtitle:
                  'Bấm "Thêm bài" để tạo ghi chú đầu tiên cho môn học này.',
            )
          else
            ...notes.map((n) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: FigmaSectionCard(
                    badge: n.isSynced ? 'Đã đồng bộ' : 'Lưu Offline',
                    badgeColor:
                        n.isSynced ? AppTheme.accentTeal : AppTheme.accentAmber,
                    title: n.title,
                    subtitle: n.keyTakeaway,
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push('/note-detail/${n.id}'),
                  ),
                )),
          const SizedBox(height: 16),
          FigmaPrimaryButton(
            label: 'Ôn tập môn học này với AI',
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
