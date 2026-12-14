import '../../core/l10n/study_localizations.dart';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/figma_scaffold.dart';
import '../../data/local/study_database.dart';
import '../../data/providers/study_providers.dart';
import '../../data/sync/note_image_sync.dart';
import '../../domain/models/study_models.dart';
import 'note_images.dart';

final pickNoteImageProvider = Provider<Future<XFile?> Function()>((ref) {
  final picker = ImagePicker();
  return () => picker.pickImage(
    source: ImageSource.gallery,
    maxWidth: 1600,
    maxHeight: 1600,
    imageQuality: 88,
  );
});

// Frame Figma: Thư viện ghi chú
class NotesLibraryScreen extends ConsumerWidget {
  const NotesLibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notes = ref.watch(notesProvider);

    return FigmaScaffold(
      orbColor: AppTheme.accentTeal,
      appBar: AppBar(title: Text(context.tr("Thư viện ghi chú"))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          FigmaHeroBanner(
            badge: context.tr("Kho lưu trữ ngoại tuyến"),
            title: context.tr("Ghi chú của bạn"),
            subtitle: context.tr(
              "Ghi chú được lưu trên thiết bị và có thể mở khi mất mạng.",
            ),
            color: AppTheme.accentTeal,
            textColor: Colors.black,
          ),
          const SizedBox(height: 16),
          ...notes.map(
            (note) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: FigmaSectionCard(
                badge:
                    '${note.subjectName} • ${note.isSynced ? context.tr("Đã đồng bộ") : context.tr("Lưu Offline")}',
                badgeColor: note.isSynced
                    ? AppTheme.accentTeal
                    : AppTheme.accentAmber,
                title: note.title,
                subtitle: note.content,
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/note-detail/${note.id}'),
              ),
            ),
          ),
          const SizedBox(height: 16),
          FigmaPrimaryButton(
            label: context.tr("Tạo ghi chú mới"),
            color: AppTheme.accentTeal,
            textColor: Colors.black,
            icon: Icons.note_add_rounded,
            onPressed: () => context.push('/note-editor'),
          ),
        ],
      ),
    );
  }
}

// Frame Figma: Chi tiết bài học
class NoteDetailScreen extends ConsumerWidget {
  final NoteModel note;
  const NoteDetailScreen({super.key, required this.note});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notes = ref.watch(notesProvider);
    final currentNote = notes.firstWhere(
      (n) => n.id == note.id,
      orElse: () => note,
    );
    final resolutions = ref.watch(noteResolutionsProvider).valueOrNull ?? [];
    final pending = resolutions.any(
      (item) =>
          item.status == NoteResolutionStatus.pending &&
          (item.originalId == currentNote.id || item.copyId == currentNote.id),
    );
    final originalId = currentNote.conflictOf;
    final copies = notes.where((n) => n.conflictOf == currentNote.id);

    return FigmaScaffold(
      orbColor: AppTheme.accentBlue,
      appBar: AppBar(
        title: Text(context.tr("Chi tiết bài học")),
        actions: [
          IconButton(
            tooltip: context.tr("Chỉnh sửa ghi chú"),
            icon: const Icon(Icons.edit_outlined),
            onPressed: pending
                ? null
                : () => context.push('/note-editor?noteId=${currentNote.id}'),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: AppTheme.accentRose),
            onPressed: pending
                ? null
                : () async {
                    final router = GoRouter.of(context);
                    final route = ModalRoute.of(context);
                    try {
                      await ref
                          .read(notesProvider.notifier)
                          .deleteNote(currentNote.id);
                      if (route?.isCurrent == true) router.pop();
                    } catch (_) {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(context.tr("Không xóa được ghi chú.")),
                        ),
                      );
                    }
                  },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          FigmaHeroBanner(
            badge: currentNote.subjectName,
            title: currentNote.title,
            subtitle: currentNote.keyTakeaway,
            color: AppTheme.accentBlue,
          ),
          if (originalId != null) ...[
            const SizedBox(height: 12),
            FigmaPrimaryButton(
              label: context.tr("So sánh hai bản"),
              color: AppTheme.accentAmber,
              textColor: Colors.black,
              onPressed: () => context.push(
                '/note-conflict/${Uri.encodeComponent(originalId)}/${Uri.encodeComponent(currentNote.id)}',
              ),
            ),
          ],
          for (final copy in copies) ...[
            const SizedBox(height: 12),
            FigmaSectionCard(
              badge: context.tr("Bản xung đột"),
              badgeColor: AppTheme.accentAmber,
              title: copy.title,
              subtitle: copy.content.length > 120
                  ? '${copy.content.substring(0, 120)}…'
                  : copy.content,
              trailing: const Icon(Icons.compare_arrows),
              onTap: () => context.push(
                '/note-conflict/${Uri.encodeComponent(currentNote.id)}/${Uri.encodeComponent(copy.id)}',
              ),
            ),
          ],
          const SizedBox(height: 16),
          FigmaSectionCard(
            badge: context.tr("Nội dung chi tiết"),
            badgeColor: AppTheme.accentTeal,
            title: context.tr("Ghi chép bài giảng"),
            subtitle: currentNote.content,
          ),
          NoteImages(noteId: currentNote.id),
          const SizedBox(height: 12),
          FigmaSectionCard(
            badge: context.tr("Thời lượng đề xuất"),
            badgeColor: AppTheme.accentAmber,
            title: context.tr("15 phút ôn tập + 5 câu Quiz AI"),
            subtitle: context.tr(
              "Sẵn sàng chuyển đổi thành bộ câu hỏi trắc nghiệm.",
            ),
          ),
          const SizedBox(height: 24),
          FigmaPrimaryButton(
            label: context.tr("Tạo câu hỏi trắc nghiệm AI"),
            icon: Icons.auto_awesome,
            onPressed: () =>
                context.push('/ai-generator?noteId=${currentNote.id}'),
          ),
          const SizedBox(height: 10),
          FigmaPrimaryButton(
            label: context.tr("Tóm tắt bằng AI Study Summary"),
            color: AppTheme.cardOf(context),
            textColor: AppTheme.textPrimaryOf(context),
            onPressed: () => context.push('/ai-summary'),
          ),
        ],
      ),
    );
  }
}

// Frame Figma: Chỉnh sửa ghi chú nâng cao (màu xanh ngọc Emerald)
class NoteEditorScreen extends ConsumerStatefulWidget {
  final SubjectModel? subject;
  final NoteModel? existingNote;

  const NoteEditorScreen({super.key, this.subject, this.existingNote});

  @override
  ConsumerState<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends ConsumerState<NoteEditorScreen> {
  late TextEditingController _titleCtrl;
  late TextEditingController _contentCtrl;
  late TextEditingController _takeawayCtrl;
  late String _selectedSubjectId;
  bool _saving = false;
  bool _pickingImage = false;
  final _draftImages = <Uint8List>[];

  Future<void> _pickImage() async {
    final pick = ref.read(pickNoteImageProvider);
    setState(() => _pickingImage = true);
    try {
      final file = await pick();
      if (file == null) return;
      if (await file.length() > noteImageLimit) {
        throw const FormatException('Ảnh cần nhỏ hơn hoặc bằng 8 MB.');
      }
      final bytes = await file.readAsBytes();
      if (bytes.length < 12 ||
          bytes.length > noteImageLimit ||
          !(_startsWith(bytes, 0, [0xff, 0xd8, 0xff]) ||
              _startsWith(bytes, 0, [
                0x89,
                0x50,
                0x4e,
                0x47,
                0x0d,
                0x0a,
                0x1a,
                0x0a,
              ]) ||
              (_startsWith(bytes, 0, [0x52, 0x49, 0x46, 0x46]) &&
                  _startsWith(bytes, 8, [0x57, 0x45, 0x42, 0x50])))) {
        throw const FormatException(
          'Hãy chọn ảnh JPEG, PNG hoặc WebP, tối đa 8 MB.',
        );
      }
      if (mounted) setState(() => _draftImages.add(bytes));
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error is FormatException
                  ? context.tr(error.message)
                  : context.tr("Không mở được ảnh đã chọn."),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _pickingImage = false);
    }
  }

  bool _startsWith(Uint8List bytes, int offset, List<int> header) {
    for (var index = 0; index < header.length; index++) {
      if (bytes[offset + index] != header[index]) return false;
    }
    return true;
  }

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.existingNote?.title ?? '');
    _contentCtrl = TextEditingController(
      text: widget.existingNote?.content ?? '',
    );
    _takeawayCtrl = TextEditingController(
      text: widget.existingNote?.keyTakeaway ?? '',
    );
    _selectedSubjectId =
        widget.existingNote?.subjectId ?? widget.subject?.id ?? 'py';
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    _takeawayCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final title = _titleCtrl.text.trim();
    final content = _contentCtrl.text.trim();
    if (_saving || _pickingImage || title.isEmpty || content.isEmpty) {
      return;
    }
    final subjectId = _subjectId(ref.read(subjectsProvider));
    if (subjectId == null) return;
    final existing = widget.existingNote;
    final takeaway = _takeawayCtrl.text.trim();
    final notes = ref.read(notesProvider.notifier);
    setState(() => _saving = true);
    try {
      if (existing == null) {
        await notes.addNote(
          subjectId: subjectId,
          title: title,
          content: content,
          keyTakeaway: takeaway.isEmpty
              ? 'Ghi chú học tập quan trọng'
              : takeaway,
          images: List.of(_draftImages),
        );
      } else {
        await notes.updateNote(
          existing.copyWith(
            title: title,
            content: content,
            keyTakeaway: takeaway.isEmpty ? 'Ý chính đã cập nhật' : takeaway,
          ),
          subjectId: subjectId,
          images: List.of(_draftImages),
        );
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr("Không lưu được ghi chú. Hãy thử lại.")),
        ),
      );
      return;
    }
    if (mounted) context.pop();
  }

  String? _subjectId(List<SubjectModel> subjects) {
    return subjects.any((subject) => subject.id == _selectedSubjectId)
        ? _selectedSubjectId
        : subjects.firstOrNull?.id;
  }

  @override
  Widget build(BuildContext context) {
    final subjects = ref.watch(subjectsProvider);
    final canAttach =
        ref.watch(noteImagesEnabledProvider) &&
        widget.existingNote?.conflictOf == null;

    return FigmaScaffold(
      orbColor: AppTheme.accentTeal,
      appBar: AppBar(
        title: Text(
          widget.existingNote != null
              ? context.tr("Chỉnh sửa ghi chú nâng cao")
              : context.tr("Tạo ghi chú mới"),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            context.tr("Môn học"),
            style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: _subjectId(subjects),
            dropdownColor: AppTheme.cardOf(context),
            items: subjects
                .map((s) => DropdownMenuItem(value: s.id, child: Text(s.name)))
                .toList(),
            onChanged: _saving
                ? null
                : (v) {
                    if (v != null) setState(() => _selectedSubjectId = v);
                  },
          ),
          const SizedBox(height: 16),
          Text(
            context.tr("Tiêu đề bài học"),
            style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _titleCtrl,
            decoration: InputDecoration(
              hintText: context.tr("Ví dụ: Vòng lặp trong Python"),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            context.tr("Ý chính cốt lõi (Key Takeaway)"),
            style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _takeawayCtrl,
            decoration: InputDecoration(
              hintText: context.tr(
                "Tóm tắt 1 câu để AI tạo câu hỏi trọng tâm...",
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            context.tr("Nội dung ghi chú chi tiết"),
            style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _contentCtrl,
            maxLines: 7,
            decoration: InputDecoration(
              hintText: context.tr("Nhập nội dung kiến thức bài học..."),
            ),
          ),
          if (widget.existingNote case final note?) NoteImages(noteId: note.id),
          if (canAttach) ...[
            const SizedBox(height: 12),
            if (_draftImages.isNotEmpty)
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final (index, bytes) in _draftImages.indexed)
                    NoteImageTile(
                      bytes: bytes,
                      onRemove: _saving
                          ? null
                          : () => setState(() => _draftImages.removeAt(index)),
                    ),
                ],
              ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _saving || _pickingImage || _draftImages.length >= 6
                    ? null
                    : _pickImage,
                icon: const Icon(Icons.add_photo_alternate_outlined),
                label: Text(context.tr("Đính kèm ảnh")),
              ),
            ),
          ],
          const SizedBox(height: 24),
          FigmaPrimaryButton(
            label: _saving
                ? context.tr("Đang lưu ghi chú…")
                : context.tr("Lưu ghi chú"),
            color: AppTheme.accentTeal,
            textColor: Colors.black,
            icon: Icons.save_rounded,
            onPressed: subjects.isEmpty || _saving || _pickingImage
                ? null
                : _save,
          ),
        ],
      ),
    );
  }
}
