import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/figma_scaffold.dart';
import '../../data/providers/study_providers.dart';

class NotesScreen extends ConsumerWidget {
  final String? subjectId;
  const NotesScreen({super.key, this.subjectId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notes = ref
        .watch(notesProvider)
        .where((note) => subjectId == null || note.subjectId == subjectId)
        .toList();

    return FigmaScaffold(
      orbColor: AppTheme.accentTeal,
      appBar: AppBar(title: const Text('Ghi chú môn học')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ...notes.map(
            (note) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: FigmaSectionCard(
                badge: note.isSynced ? 'Đã đồng bộ' : 'Chờ đồng bộ Offline',
                badgeColor:
                    note.isSynced ? AppTheme.accentTeal : AppTheme.accentAmber,
                title: note.title,
                subtitle: note.content,
                onTap: () => context.push('/ai-generator?noteId=${note.id}'),
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (notes.isNotEmpty)
            FigmaPrimaryButton(
              label: 'Tạo câu hỏi trắc nghiệm AI',
              icon: Icons.auto_awesome,
              onPressed: () =>
                  context.push('/ai-generator?noteId=${notes.first.id}'),
            ),
          const SizedBox(height: 10),
          FigmaPrimaryButton(
            label: 'Tạo ghi chú mới',
            color: AppTheme.cardOf(context),
            onPressed: () => context.push(
              Uri(path: '/note-editor', queryParameters: {
                if (subjectId != null) 'subjectId': subjectId!,
              }).toString(),
            ),
          ),
        ],
      ),
    );
  }
}
