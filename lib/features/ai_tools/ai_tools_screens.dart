import '../../core/l10n/study_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/figma_scaffold.dart';
import '../../data/providers/study_providers.dart';
import '../../domain/models/study_models.dart';

// Frame Figma: AI Tutor Chat
class AiTutorChatScreen extends ConsumerStatefulWidget {
  const AiTutorChatScreen({super.key});

  @override
  ConsumerState<AiTutorChatScreen> createState() => _AiTutorChatScreenState();
}

class _AiTutorChatScreenState extends ConsumerState<AiTutorChatScreen> {
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final List<Map<String, String>> _messages = [
    {
      'role': 'ai',
      'text':
          'Xin chào! Mình là Gia sư AI StudyMate. Bạn có thể chọn một ghi chú làm ngữ cảnh bên trên và đặt câu hỏi bất kỳ nhé.',
    },
  ];
  String? _selectedNoteId;
  AiTutorAnswer? _lastAnswer;
  bool _sending = false;

  @override
  void dispose() {
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _send([String? quickPrompt]) async {
    final text = (quickPrompt ?? _msgCtrl.text).trim();
    if (text.isEmpty || _sending) return;
    _msgCtrl.clear();

    final notes = ref.read(notesProvider);
    final selectedNote = _selectedNoteId == null
        ? null
        : notes.where((n) => n.id == _selectedNoteId).firstOrNull;
    final history = List<Map<String, String>>.from(_messages);

    setState(() {
      _sending = true;
      _messages.add({'role': 'user', 'text': text});
    });
    _scrollToBottom();

    try {
      final contextText = selectedNote == null
          ? null
          : 'Tiêu đề: ${selectedNote.title}\n'
                'Ý chính: ${selectedNote.keyTakeaway}\n'
                'Nội dung: ${selectedNote.content}';
      final reply = await ref
          .read(aiStudyServiceProvider)
          .chatWithTutor(
            message: text,
            noteContext: contextText,
            history: history,
          );
      if (!mounted) return;
      setState(() {
        _messages.add({'role': 'ai', 'text': reply});
        _lastAnswer = AiTutorAnswer(
          question: text,
          reply: reply,
          note: selectedNote,
        );
      });
      _scrollToBottom();
    } catch (error) {
      if (!mounted) return;
      final message = error is AiServiceException
          ? context.tr(error.message)
          : context.tr("Không thể kết nối tới AI Tutor. Vui lòng thử lại.");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final notes = ref.watch(notesProvider);
    final selectedId = notes.any((n) => n.id == _selectedNoteId)
        ? _selectedNoteId
        : null;
    final lastAnswer = _lastAnswer;

    return FigmaScaffold(
      appBar: AppBar(
        title: const Text('AI Tutor Chat'),
        actions: [
          TextButton(
            onPressed: _sending || lastAnswer == null
                ? null
                : () => context.push('/ai-answer-detail', extra: lastAnswer),
            child: Text(context.tr("Chi tiết giải đáp")),
          ),
        ],
      ),
      body: Column(
        children: [
          if (notes.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
              child: DropdownButtonFormField<String?>(
                initialValue: selectedId,
                dropdownColor: AppTheme.cardDark,
                decoration: InputDecoration(
                  labelText: context.tr("Ngữ cảnh ghi chú (tùy chọn)"),
                  isDense: true,
                ),
                items: [
                  DropdownMenuItem<String?>(
                    value: null,
                    child: Text(context.tr("Không gắn ghi chú cụ thể")),
                  ),
                  ...notes.map(
                    (n) => DropdownMenuItem<String?>(
                      value: n.id,
                      child: Text(n.title, overflow: TextOverflow.ellipsis),
                    ),
                  ),
                ],
                onChanged: _sending
                    ? null
                    : (v) => setState(() => _selectedNoteId = v),
              ),
            ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              children: [
                _ChipBtn(
                  context.tr("Giải thích trọng tâm bài này"),
                  _sending
                      ? null
                      : () => _send(context.tr("Giải thích trọng tâm bài này")),
                ),
                const SizedBox(width: 8),
                _ChipBtn(
                  context.tr("Cho ví dụ minh họa dễ hiểu"),
                  _sending
                      ? null
                      : () => _send(context.tr("Cho ví dụ minh họa dễ hiểu")),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: _scrollCtrl,
              padding: const EdgeInsets.all(20),
              itemCount: _messages.length + (_sending ? 1 : 0),
              itemBuilder: (context, idx) {
                if (_sending && idx == _messages.length) {
                  return Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.cardDark,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppTheme.borderDark),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          SizedBox(width: 10),
                          Text(
                            context.tr("AI Tutor đang trả lời..."),
                            style: TextStyle(
                              fontSize: 13,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                final m = _messages[idx];
                final isUser = m['role'] == 'user';
                return Align(
                  alignment: isUser
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.78,
                    ),
                    decoration: BoxDecoration(
                      color: isUser
                          ? AppTheme.primaryPurple
                          : AppTheme.cardDark,
                      borderRadius: BorderRadius.circular(16),
                      border: isUser
                          ? null
                          : Border.all(color: AppTheme.borderDark),
                    ),
                    child: Text(
                      idx == 0 ? context.tr(m['text']!) : m['text']!,
                      style: const TextStyle(fontSize: 14, height: 1.4),
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
            decoration: const BoxDecoration(
              color: AppTheme.cardDark,
              border: Border(top: BorderSide(color: AppTheme.borderDark)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _msgCtrl,
                    enabled: !_sending,
                    decoration: InputDecoration(
                      hintText: context.tr("Nhập câu hỏi cho AI..."),
                    ),
                    onSubmitted: (_) => _send(),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton.filled(
                  onPressed: _sending ? null : _send,
                  style: IconButton.styleFrom(
                    backgroundColor: AppTheme.primaryPurple,
                    padding: const EdgeInsets.all(14),
                  ),
                  icon: const Icon(Icons.send_rounded, color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChipBtn extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  const _ChipBtn(this.label, this.onTap);

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text(label, style: const TextStyle(fontSize: 12)),
      backgroundColor: AppTheme.cardDark,
      side: const BorderSide(color: AppTheme.borderDark),
      onPressed: onTap,
    );
  }
}

class AiTutorAnswer {
  const AiTutorAnswer({required this.question, required this.reply, this.note});

  final String question;
  final String reply;
  final NoteModel? note;
}

class AiAnswerDetailScreen extends StatelessWidget {
  const AiAnswerDetailScreen({super.key, required this.answer});

  final AiTutorAnswer answer;

  @override
  Widget build(BuildContext context) {
    final note = answer.note;
    return FigmaScaffold(
      appBar: AppBar(title: Text(context.tr("Chi tiết giải đáp"))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          FigmaSectionCard(
            badge: note?.title,
            title: answer.question,
            subtitle: answer.reply,
          ),
          const SizedBox(height: 20),
          FigmaPrimaryButton(
            label: note == null
                ? context.tr("Tạo bài trắc nghiệm")
                : context.tr("Luyện tập với ghi chú này"),
            onPressed: () => context.push(
              note == null
                  ? '/ai-generator'
                  : '/ai-generator?noteId=${Uri.encodeQueryComponent(note.id)}',
            ),
          ),
        ],
      ),
    );
  }
}

// Frame Figma: AI Study Summary
class AiSummaryScreen extends ConsumerStatefulWidget {
  const AiSummaryScreen({super.key});

  @override
  ConsumerState<AiSummaryScreen> createState() => _AiSummaryScreenState();
}

class _AiSummaryScreenState extends ConsumerState<AiSummaryScreen> {
  String? _selectedNoteId;
  bool _loading = false;
  AiSummaryResult? _result;
  String? _summarizedNoteId;
  String? _errorMessage;

  NoteModel? _selectedNote(List<NoteModel> notes) =>
      notes.where((note) => note.id == _selectedNoteId).firstOrNull ??
      notes.firstOrNull;

  Future<void> _summarize() async {
    final note = _selectedNote(ref.read(notesProvider));
    if (note == null || _loading) return;
    setState(() {
      _loading = true;
      _errorMessage = null;
    });
    try {
      final result = await ref.read(aiStudyServiceProvider).summarizeNote(note);
      if (!mounted) return;
      setState(() {
        _result = result;
        _summarizedNoteId = note.id;
      });
    } catch (error) {
      if (!mounted) return;
      final message = error is AiServiceException
          ? context.tr(error.message)
          : context.tr("Không tóm tắt được ghi chú. Vui lòng thử lại.");
      setState(() => _errorMessage = message);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final notes = ref.watch(notesProvider);
    final selectedNote = _selectedNote(notes);
    final result = _result;
    final badgeColors = [
      AppTheme.accentTeal,
      AppTheme.accentBlue,
      AppTheme.accentAmber,
      AppTheme.primaryPurple,
    ];

    return FigmaScaffold(
      appBar: AppBar(title: const Text('AI Study Summary')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          FigmaHeroBanner(
            badge: 'Gemini AI Summary',
            title: context.tr("Tóm tắt ghi chú thông minh"),
            subtitle: context.tr(
              "Chọn ghi chú muốn ôn nhanh để AI tổng hợp ý chính cốt lõi.",
            ),
          ),
          const SizedBox(height: 16),
          if (notes.isEmpty)
            FigmaSectionCard(
              title: context.tr("Chưa có ghi chú nào"),
              subtitle: context.tr(
                "Hãy tạo một ghi chú trước khi sử dụng AI Study Summary.",
              ),
            )
          else ...[
            Text(
              context.tr("Chọn ghi chú cần tóm tắt"),
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: selectedNote?.id,
              dropdownColor: AppTheme.cardDark,
              items: notes
                  .map(
                    (n) => DropdownMenuItem(
                      value: n.id,
                      child: Text(n.title, overflow: TextOverflow.ellipsis),
                    ),
                  )
                  .toList(),
              onChanged: _loading
                  ? null
                  : (v) => setState(() => _selectedNoteId = v),
            ),
            const SizedBox(height: 16),
            FigmaPrimaryButton(
              label: _loading
                  ? context.tr("AI đang tóm tắt...")
                  : context.tr("Tóm tắt bằng Gemini AI"),
              icon: Icons.summarize_rounded,
              onPressed: _loading || selectedNote == null ? null : _summarize,
            ),
          ],
          if (_errorMessage != null) ...[
            const SizedBox(height: 16),
            FigmaSectionCard(
              badge: context.tr("Lỗi kết nối AI"),
              badgeColor: AppTheme.accentRose,
              title: context.tr("Không thể tóm tắt ghi chú"),
              subtitle: _errorMessage!,
              borderColor: AppTheme.accentRose.withValues(alpha: 0.6),
            ),
          ],
          if (result != null) ...[
            const SizedBox(height: 18),
            FigmaSectionCard(
              badge: context.tr("Tóm tắt tự động"),
              title: selectedNote?.id == _summarizedNoteId
                  ? selectedNote!.title
                  : context.tr("Bản tóm tắt AI"),
              subtitle: result.summary,
            ),
            for (final (index, point) in result.bulletPoints.indexed) ...[
              const SizedBox(height: 10),
              FigmaSectionCard(
                badge: context.tr("Ý chính {0}", [
                  (index + 1).toString().padLeft(2, '0'),
                ]),
                badgeColor: badgeColors[index % badgeColors.length],
                title: context.tr("Điểm cần ghi nhớ"),
                subtitle: point,
              ),
            ],
            const SizedBox(height: 20),
            FigmaPrimaryButton(
              label: context.tr("Tạo bài trắc nghiệm từ ghi chú này"),
              icon: Icons.auto_awesome,
              onPressed: () => context.push(
                selectedNote != null
                    ? '/ai-generator?noteId=${selectedNote.id}'
                    : '/ai-generator',
              ),
            ),
          ],
        ],
      ),
    );
  }
}
