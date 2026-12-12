import '../../core/l10n/study_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/figma_scaffold.dart';
import '../../data/providers/study_providers.dart';
import '../../data/repositories/study_repository.dart';
import '../../domain/models/study_models.dart';
import '../ai_tools/ai_file_picker.dart';

class AiGeneratorScreen extends ConsumerStatefulWidget {
  final NoteModel? initialNote;
  const AiGeneratorScreen({super.key, this.initialNote});

  @override
  ConsumerState<AiGeneratorScreen> createState() => _AiGeneratorScreenState();
}

class _AiGeneratorScreenState extends ConsumerState<AiGeneratorScreen> {
  String? _selectedNoteId;
  bool _useUploadedFile = false;
  AiUploadedFile? _uploadedFile;
  int _count = 5;
  DifficultyLevel _difficulty = DifficultyLevel.medium;
  bool _isStreaming = false;
  String? _errorMessage;
  final List<String> _streamLogs = [];

  @override
  void initState() {
    super.initState();
    _selectedNoteId = widget.initialNote?.id;
  }

  NoteModel? _selectedNote(List<NoteModel> notes) =>
      notes.where((note) => note.id == _selectedNoteId).firstOrNull ??
      notes.firstOrNull;

  Future<void> _pickFile() async {
    if (_isStreaming) return;
    try {
      final picked = await ref.read(aiFilePickerProvider).pickDocument();
      if (!mounted || picked == null) return;
      setState(() {
        _uploadedFile = picked;
        _useUploadedFile = true;
        _errorMessage = null;
      });
    } catch (error) {
      if (!mounted) return;
      final message = error is AiFileException
          ? context.tr(error.message)
          : context.tr('Không đọc được dữ liệu file đã chọn.');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _generate() async {
    final uploaded = _useUploadedFile ? _uploadedFile : null;
    final note = _useUploadedFile
        ? uploaded?.toVirtualNote(subjectName: context.tr('Tài liệu tải lên'))
        : _selectedNote(ref.read(notesProvider));
    if (note == null || _isStreaming) return;
    setState(() {
      _isStreaming = true;
      _errorMessage = null;
      _streamLogs.clear();
    });

    try {
      List<QuestionModel>? generatedQuestions;
      await for (final event
          in ref
              .read(aiStudyServiceProvider)
              .streamGenerateQuiz(note, _count, _difficulty)) {
        if (!mounted) return;
        switch (event) {
          case AiQuizLogEvent(:final message):
            setState(() => _streamLogs.add(message));
          case AiQuizResultEvent(:final questions):
            generatedQuestions = questions;
        }
      }
      if (!mounted) return;
      if (generatedQuestions == null || generatedQuestions.isEmpty) {
        throw AiServiceException(
          context.tr("Không nhận được câu hỏi nào từ máy chủ AI."),
        );
      }
      final id = await ref
          .read(studyRepositoryProvider)
          .saveQuiz(
            title: note.title,
            subjectName: note.subjectName,
            subjectId: _useUploadedFile ? null : note.subjectId,
            difficulty: _difficulty.label,
            questions: generatedQuestions,
          );
      if (mounted) context.push('/quiz-intro/$id');
    } catch (error) {
      if (mounted) {
        final message = error is AiServiceException
            ? context.tr(error.message)
            : context.tr("Không tạo và lưu được bộ câu hỏi.");
        setState(() => _errorMessage = message);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));
      }
    } finally {
      if (mounted) setState(() => _isStreaming = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final notes = ref.watch(notesProvider);
    final selectedNote = _selectedNote(notes);
    final canGenerate =
        !_isStreaming &&
        (_useUploadedFile ? _uploadedFile != null : selectedNote != null);

    return FigmaScaffold(
      appBar: AppBar(title: Text(context.tr("AI tạo câu hỏi trắc nghiệm"))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          FigmaHeroBanner(
            badge: 'Gemini AI Studio',
            title: context.tr("Thiết lập bài kiểm tra AI"),
            subtitle: context.tr(
              "Chọn ghi chú nguồn hoặc tải file tài liệu, tùy chỉnh 5–10 câu và độ khó.",
            ),
          ),
          const SizedBox(height: 20),
          Text(
            context.tr("1. Chọn nguồn nội dung"),
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: Center(child: Text(context.tr('Từ ghi chú'))),
                  selected: !_useUploadedFile,
                  selectedColor: AppTheme.primaryPurple,
                  backgroundColor: AppTheme.cardOf(context),
                  onSelected: _isStreaming
                      ? null
                      : (_) => setState(() => _useUploadedFile = false),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ChoiceChip(
                  key: const Key('ai_generator_upload_tab'),
                  label: Center(child: Text(context.tr('Tải file'))),
                  selected: _useUploadedFile,
                  selectedColor: AppTheme.primaryPurple,
                  backgroundColor: AppTheme.cardOf(context),
                  onSelected: _isStreaming
                      ? null
                      : (_) => setState(() => _useUploadedFile = true),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_useUploadedFile)
            AiFileUploadCard(
              file: _uploadedFile,
              busy: _isStreaming,
              onPick: _pickFile,
              onClear: () => setState(() => _uploadedFile = null),
            )
          else
            DropdownButtonFormField<String>(
              initialValue: selectedNote?.id,
              dropdownColor: AppTheme.cardOf(context),
              items: notes
                  .map(
                    (n) => DropdownMenuItem(value: n.id, child: Text(n.title)),
                  )
                  .toList(),
              onChanged: _isStreaming
                  ? null
                  : (v) => setState(() => _selectedNoteId = v),
            ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.tr("2. Số lượng câu hỏi (5–10 câu)"),
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
              ),
              Text(
                context.tr("{0} câu", [_count]),
                style: const TextStyle(
                  color: AppTheme.primaryPurple,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          Slider(
            value: _count.toDouble(),
            min: 5,
            max: 10,
            divisions: 5,
            activeColor: AppTheme.primaryPurple,
            onChanged: _isStreaming
                ? null
                : (v) => setState(() => _count = v.round()),
          ),
          const SizedBox(height: 12),
          Text(
            context.tr("3. Độ khó câu hỏi"),
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          ),
          const SizedBox(height: 10),
          Row(
            children: DifficultyLevel.values.map((level) {
              final selected = _difficulty == level;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Center(child: Text(context.tr(level.label))),
                    selected: selected,
                    selectedColor: AppTheme.primaryPurple,
                    backgroundColor: AppTheme.cardOf(context),
                    onSelected: _isStreaming
                        ? null
                        : (_) => setState(() => _difficulty = level),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          FigmaPrimaryButton(
            label: _isStreaming
                ? context.tr("AI đang tạo câu hỏi...")
                : context.tr("Tạo câu hỏi bằng AI"),
            icon: Icons.auto_awesome,
            onPressed: canGenerate ? _generate : null,
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 14),
            FigmaSectionCard(
              badge: context.tr("Lỗi kết nối AI"),
              badgeColor: AppTheme.accentRose,
              title: context.tr("Không thể tạo bộ câu hỏi"),
              subtitle: _errorMessage!,
              borderColor: AppTheme.accentRose.withValues(alpha: 0.6),
            ),
          ],
          if (_streamLogs.isNotEmpty) ...[
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.cardOf(context),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppTheme.primaryPurple.withOpacity(0.5),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr("AI ĐANG XỬ LÝ TỪNG BƯỚC..."),
                    style: TextStyle(
                      color: AppTheme.primaryPurple,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ..._streamLogs.map(
                    (log) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.check_circle,
                            color: AppTheme.accentTeal,
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              log,
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
