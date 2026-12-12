import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/l10n/study_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/figma_scaffold.dart';
import '../../data/auth/firebase_auth_providers.dart';
import '../../data/providers/study_providers.dart';

class AiTutorChatScreen extends ConsumerStatefulWidget {
  const AiTutorChatScreen({super.key});

  @override
  ConsumerState<AiTutorChatScreen> createState() => _AiTutorChatScreenState();
}

class _AiTutorChatScreenState extends ConsumerState<AiTutorChatScreen> {
  final TextEditingController _msgCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();
  String? _selectedNoteId;
  bool _sending = false;
  bool _loadingHistory = true;
  String? _loadedStorageKey;
  List<Map<String, String>> _messages = [];

  String _storageKeyForUser(String? email) {
    final normalized = (email ?? '').trim().toLowerCase();
    if (normalized.isEmpty || normalized == 'student@studymate.ai') {
      return 'study.ai_chat_history.default_user';
    }
    return 'study.ai_chat_history.$normalized';
  }

  List<Map<String, String>> _defaultWelcomeMessages(BuildContext context) {
    return [
      {
        'role': 'ai',
        'text': context.tr(
          'Xin chào! Mình là Gia sư AI StudyMate. Bạn có thể chọn một ghi chú làm ngữ cảnh bên trên và đặt câu hỏi bất kỳ nhé.',
        ),
      },
    ];
  }

  Future<SharedPreferences> _getPrefs() async {
    final injected = ref.read(studyPreferencesProvider);
    if (injected != null) return injected;
    return SharedPreferences.getInstance();
  }

  Future<void> _loadHistoryForEmail(String? email) async {
    final key = _storageKeyForUser(email);
    if (_loadedStorageKey == key && !_loadingHistory) return;
    _loadedStorageKey = key;

    final prefs = await _getPrefs();
    final raw =
        prefs.getString(key) ??
        prefs.getString('study.ai_chat_history.default_user');

    final restored = <Map<String, String>>[];
    if (raw != null && raw.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List && decoded.isNotEmpty) {
          for (final item in decoded) {
            if (item is Map) {
              restored.add({
                'role': item['role']?.toString() ?? 'ai',
                'text': item['text']?.toString() ?? '',
              });
            }
          }
        }
      } catch (_) {}
    }

    if (!mounted) return;
    setState(() {
      _messages = restored.isNotEmpty
          ? restored
          : _defaultWelcomeMessages(context);
      _loadingHistory = false;
    });
    _scrollToBottom();
  }

  Future<void> _persistHistory() async {
    final prefs = await _getPrefs();
    final email = ref.read(accountEmailProvider);
    final key = _storageKeyForUser(email);
    final encoded = jsonEncode(_messages);
    await prefs.setString(key, encoded);
    await prefs.setString('study.ai_chat_history.default_user', encoded);
  }

  Future<void> _clearHistory() async {
    setState(() {
      _messages = _defaultWelcomeMessages(context);
    });
    await _persistHistory();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _send([String? quickPrompt]) async {
    if (_sending) return;
    final text = (quickPrompt ?? _msgCtrl.text).trim();
    if (text.isEmpty) return;
    _msgCtrl.clear();

    final notes = ref.read(notesProvider);
    final selectedNote = _selectedNoteId == null
        ? null
        : notes.where((n) => n.id == _selectedNoteId).firstOrNull;

    final historyPayload = _messages
        .where((m) => (m['text'] ?? '').trim().isNotEmpty)
        .map((m) => {'role': m['role'] ?? 'user', 'text': m['text'] ?? ''})
        .toList();

    setState(() {
      _sending = true;
      _messages.add({'role': 'user', 'text': text});
    });
    await _persistHistory();
    _scrollToBottom();

    try {
      final reply = await ref
          .read(aiStudyServiceProvider)
          .chatWithTutor(
            message: text,
            noteContext: selectedNote == null
                ? null
                : '${selectedNote.title}: ${selectedNote.content}',
            history: historyPayload,
          );
      if (!mounted) return;
      setState(() {
        _messages.add({'role': 'ai', 'text': reply});
      });
      await _persistHistory();
    } catch (e) {
      if (!mounted) return;
      final fallback = e is AiServiceException
          ? e.message
          : context.tr('Không thể kết nối Gia sư AI lúc này. Hãy thử lại.');
      setState(() {
        _messages.add({'role': 'ai', 'text': fallback});
      });
      await _persistHistory();
    } finally {
      if (mounted) {
        setState(() => _sending = false);
        _scrollToBottom();
      }
    }
  }

  void _showLatestAnswerSheet() {
    String? lastQuestion;
    String? lastAnswer;
    for (int i = _messages.length - 1; i >= 0; i--) {
      if (_messages[i]['role'] == 'ai' && i > 0) {
        lastQuestion = _messages[i - 1]['text'];
        lastAnswer = _messages[i]['text'];
        break;
      }
    }

    if (lastQuestion == null || lastAnswer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.tr('Hãy đặt câu hỏi cho AI trước để xem chi tiết.'),
          ),
        ),
      );
      return;
    }

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppTheme.cardOf(context),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.tr('Chi tiết giải đáp AI'),
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                context.tr('Câu hỏi của bạn:'),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textSecondaryOf(context),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                lastQuestion!,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                context.tr('Giải đáp từ Gia sư AI:'),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.accentTeal,
                ),
              ),
              const SizedBox(height: 6),
              SelectableText(
                lastAnswer!,
                style: const TextStyle(fontSize: 14, height: 1.5),
              ),
              const SizedBox(height: 20),
              FigmaPrimaryButton(
                label: context.tr('Đóng'),
                onPressed: () => Navigator.pop(ctx),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final email = ref.watch(accountEmailProvider);
    if (_loadedStorageKey != _storageKeyForUser(email)) {
      Future.microtask(() => _loadHistoryForEmail(email));
    }

    final notes = ref.watch(notesProvider);
    final validSelectedId = notes.any((n) => n.id == _selectedNoteId)
        ? _selectedNoteId
        : null;

    return FigmaScaffold(
      appBar: AppBar(
        title: const Text('AI Tutor Chat'),
        actions: [
          if (_messages.length > 1)
            IconButton(
              tooltip: context.tr('Xóa lịch sử trò chuyện'),
              icon: const Icon(Icons.delete_outline_rounded, size: 20),
              onPressed: _sending ? null : _clearHistory,
            ),
          TextButton(
            onPressed: _showLatestAnswerSheet,
            child: Text(
              context.tr('Chi tiết giải đáp'),
              style: TextStyle(
                color: AppTheme.textSecondaryOf(context),
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: _loadingHistory
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
                  child: DropdownButtonFormField<String?>(
                    value: validSelectedId,
                    isExpanded: true,
                    dropdownColor: AppTheme.cardOf(context),
                    decoration: InputDecoration(
                      labelText: context.tr('Ngữ cảnh ghi chú (tùy chọn)'),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                    ),
                    items: [
                      DropdownMenuItem<String?>(
                        value: null,
                        child: Text(
                          context.tr('Tất cả ghi chú (không giới hạn)'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      ...notes.map(
                        (n) => DropdownMenuItem<String?>(
                          value: n.id,
                          child: Text(
                            n.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                    onChanged: (val) => setState(() => _selectedNoteId = val),
                  ),
                ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      _QuickChip(
                        label: context.tr('Giải thích trọng tâm bài này'),
                        onTap: () => _send('Giải thích trọng tâm bài này'),
                      ),
                      const SizedBox(width: 8),
                      _QuickChip(
                        label: context.tr('Cho ví dụ minh họa dễ hiểu'),
                        onTap: () => _send('Cho ví dụ minh họa dễ hiểu'),
                      ),
                      const SizedBox(width: 8),
                      _QuickChip(
                        label: context.tr('Tóm tắt ý chính ngắn gọn'),
                        onTap: () => _send('Tóm tắt ý chính ngắn gọn'),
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
                              color: AppTheme.cardOf(context),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: AppTheme.borderOf(context),
                              ),
                            ),
                            child: Text(
                              context.tr('Gia sư AI đang suy nghĩ…'),
                              style: TextStyle(
                                fontSize: 13.5,
                                fontStyle: FontStyle.italic,
                                color: AppTheme.textSecondaryOf(context),
                              ),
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
                                : AppTheme.cardOf(context),
                            borderRadius: BorderRadius.circular(16),
                            border: isUser
                                ? null
                                : Border.all(color: AppTheme.borderOf(context)),
                          ),
                          child: Text(
                            m['text'] ?? '',
                            style: TextStyle(
                              fontSize: 14,
                              height: 1.4,
                              color: isUser
                                  ? Colors.white
                                  : AppTheme.textPrimaryOf(context),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                  decoration: BoxDecoration(
                    color: AppTheme.cardOf(context),
                    border: Border(
                      top: BorderSide(color: AppTheme.borderOf(context)),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _msgCtrl,
                          decoration: InputDecoration(
                            hintText: context.tr('Nhập câu hỏi cho AI...'),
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
                        icon: const Icon(
                          Icons.send_rounded,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _QuickChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _QuickChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          color: AppTheme.textPrimaryOf(context),
        ),
      ),
      backgroundColor: AppTheme.cardOf(context),
      side: BorderSide(color: AppTheme.borderOf(context)),
      onPressed: onTap,
    );
  }
}
