import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/figma_scaffold.dart';
import '../../data/local/study_database.dart';
import '../../data/providers/study_providers.dart';
import '../../data/repositories/study_repository.dart';
import '../../domain/models/study_models.dart';

class NoteConflictScreen extends ConsumerStatefulWidget {
  const NoteConflictScreen({
    super.key,
    required this.originalId,
    required this.copyId,
  });

  final String originalId;
  final String copyId;

  @override
  ConsumerState<NoteConflictScreen> createState() => _NoteConflictScreenState();
}

class _NoteConflictScreenState extends ConsumerState<NoteConflictScreen> {
  bool _busy = false;
  String? _error;

  Future<void> _resolve(
    NoteModel original,
    NoteModel copy,
    NoteModel result,
  ) async {
    if (!mounted || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(studyRepositoryProvider)
          .queueNoteResolution(original: original, copy: copy, result: result);
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error is StateError
              ? error.message.toString()
              : 'Không lưu được lựa chọn. Hãy thử lại.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _keep(
    NoteModel original,
    NoteModel copy, {
    required bool keepCopy,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(keepCopy ? 'Giữ bản xung đột?' : 'Giữ bản gốc?'),
        content: const Text(
          'Sau khi đồng bộ, ghi chú gốc sẽ chứa bản bạn chọn. Bản xung đột sẽ bị xóa khỏi danh sách trên mọi thiết bị.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Xác nhận giữ bản'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final copyTitle = copy.title.replaceFirst(
      RegExp(r' \(Bản xung đột\)$'),
      '',
    );
    await _resolve(
      original,
      copy,
      keepCopy
          ? copy.copyWith(title: copyTitle.isEmpty ? original.title : copyTitle)
          : original,
    );
  }

  Future<void> _merge(NoteModel original, NoteModel copy) async {
    final result = await showDialog<NoteModel>(
      context: context,
      builder: (_) => _MergeDialog(original: original, copy: copy),
    );
    if (result != null) await _resolve(original, copy, result);
  }

  void _openResult() {
    context.go('/note-detail/${Uri.encodeComponent(widget.originalId)}');
  }

  @override
  Widget build(BuildContext context) {
    final notes = ref.watch(notesProvider);
    final original = notes
        .where((note) => note.id == widget.originalId)
        .firstOrNull;
    final copy = notes.where((note) => note.id == widget.copyId).firstOrNull;
    final resolutions = ref.watch(noteResolutionsProvider).valueOrNull ?? [];
    final resolution = resolutions
        .where((row) => row.copyId == widget.copyId)
        .firstOrNull;
    final pending = resolutions.any(
      (row) =>
          row.status == NoteResolutionStatus.pending &&
          [
            row.originalId,
            row.copyId,
          ].any((id) => id == widget.originalId || id == widget.copyId),
    );
    final bothAvailable =
        original != null && copy != null && copy.conflictOf == original.id;
    final canResolve =
        bothAvailable &&
        original.isSynced &&
        copy.isSynced &&
        !pending &&
        !_busy;

    return FigmaScaffold(
      appBar: AppBar(title: const Text('So sánh hai bản ghi chú')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (pending)
            const Padding(
              padding: EdgeInsets.only(bottom: 16),
              child: Text(
                'Đang chờ đồng bộ. App sẽ giữ cả hai bản cho đến khi Firestore xác nhận.',
              ),
            ),
          if (resolution?.status == NoteResolutionStatus.stale && bothAvailable)
            const Padding(
              padding: EdgeInsets.only(bottom: 16),
              child: Text(
                'Có thay đổi mới trên thiết bị khác. Hãy so sánh lại hai bản trước khi chọn.',
              ),
            ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                _error!,
                style: const TextStyle(color: AppTheme.accentRose),
              ),
            ),
          if (!bothAvailable) ...[
            Text(
              original != null
                  ? 'Bản xung đột đã được xử lý hoặc đã bị xóa.'
                  : 'Ghi chú gốc hiện không có trên thiết bị.',
            ),
            if (original != null) ...[
              const SizedBox(height: 16),
              FigmaPrimaryButton(
                label: 'Mở ghi chú kết quả',
                onPressed: _openResult,
              ),
            ],
            if (original == null && copy != null)
              _NoteVersion(label: 'Bản xung đột', note: copy),
          ] else if (resolution?.status == NoteResolutionStatus.applied) ...[
            const Text(
              'Đã lưu lên Firestore. Đang cập nhật ghi chú trên thiết bị…',
            ),
          ] else ...[
            LayoutBuilder(
              builder: (_, constraints) {
                final first = _NoteVersion(label: 'Bản gốc', note: original);
                final second = _NoteVersion(label: 'Bản xung đột', note: copy);
                return constraints.maxWidth >= 700
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: first),
                          const SizedBox(width: 12),
                          Expanded(child: second),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [first, const SizedBox(height: 12), second],
                      );
              },
            ),
            const SizedBox(height: 20),
            FigmaPrimaryButton(
              label: 'Giữ bản gốc',
              onPressed: canResolve
                  ? () => _keep(original, copy, keepCopy: false)
                  : null,
            ),
            const SizedBox(height: 10),
            FigmaPrimaryButton(
              label: 'Giữ bản xung đột',
              onPressed: canResolve
                  ? () => _keep(original, copy, keepCopy: true)
                  : null,
            ),
            const SizedBox(height: 10),
            FigmaPrimaryButton(
              label: 'Gộp nội dung',
              onPressed: canResolve ? () => _merge(original, copy) : null,
            ),
          ],
        ],
      ),
    );
  }
}

class _NoteVersion extends StatelessWidget {
  const _NoteVersion({required this.label, required this.note});

  final String label;
  final NoteModel note;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            SelectableText(
              note.title,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Text(note.subjectName),
            const SizedBox(height: 12),
            SelectableText(note.content),
            if (note.keyTakeaway.isNotEmpty) ...[
              const SizedBox(height: 12),
              SelectableText(note.keyTakeaway),
            ],
          ],
        ),
      ),
    );
  }
}

class _MergeDialog extends StatefulWidget {
  const _MergeDialog({required this.original, required this.copy});

  final NoteModel original;
  final NoteModel copy;

  @override
  State<_MergeDialog> createState() => _MergeDialogState();
}

class _MergeDialogState extends State<_MergeDialog> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.original.title);
  late final _content = TextEditingController(
    text: _combine(widget.original.content, widget.copy.content),
  );
  late final _takeaway = TextEditingController(
    text: _combine(widget.original.keyTakeaway, widget.copy.keyTakeaway),
  );

  String _combine(String first, String second) => {
    first.trim(),
    second.trim(),
  }.where((text) => text.isNotEmpty).join('\n\n');

  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    _takeaway.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Gộp hai bản ghi chú'),
      scrollable: true,
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Sau khi đồng bộ, bản gộp sẽ thay nội dung ghi chú gốc và bản xung đột sẽ bị xóa khỏi danh sách.',
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(
                labelText: 'Tiêu đề sau khi gộp',
              ),
              validator: (value) =>
                  value!.trim().isEmpty ? 'Nhập tiêu đề' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _content,
              minLines: 4,
              maxLines: 10,
              decoration: const InputDecoration(labelText: 'Nội dung đã gộp'),
              validator: (value) =>
                  value!.trim().isEmpty ? 'Nhập nội dung' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _takeaway,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Ý chính sau khi gộp',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Hủy'),
        ),
        FilledButton(
          onPressed: () {
            if (!_form.currentState!.validate()) return;
            Navigator.pop(
              context,
              widget.original.copyWith(
                title: _title.text,
                content: _content.text,
                keyTakeaway: _takeaway.text,
              ),
            );
          },
          child: const Text('Lưu bản gộp'),
        ),
      ],
    );
  }
}
