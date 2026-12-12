import '../../core/l10n/study_localizations.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/figma_scaffold.dart';
import '../../data/auth/firebase_auth_providers.dart';
import '../../data/providers/study_providers.dart';
import '../../domain/models/study_models.dart';
import 'ai_file_picker.dart';

class _ChatThread {
  final String id;
  final String title;
  final String? noteId;
  final int updatedAtMillis;
  final List<Map<String, String>> messages;

  const _ChatThread({
    required this.id,
    required this.title,
    this.noteId,
    required this.updatedAtMillis,
    required this.messages,
  });

  _ChatThread copyWith({
    String? title,
    String? noteId,
    bool clearNoteId = false,
    int? updatedAtMillis,
    List<Map<String, String>>? messages,
  }) {
    return _ChatThread(
      id: id,
      title: title ?? this.title,
      noteId: clearNoteId ? null : (noteId ?? this.noteId),
      updatedAtMillis: updatedAtMillis ?? this.updatedAtMillis,
      messages: messages ?? this.messages,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'noteId': noteId,
    'updatedAtMillis': updatedAtMillis,
    'messages': messages,
  };

  factory _ChatThread.fromJson(Map<String, dynamic> json) {
    final rawMsgs = json['messages'];
    final msgs = <Map<String, String>>[];
    if (rawMsgs is List) {
      for (final item in rawMsgs) {
        if (item is Map) {
          msgs.add({
            'role': item['role']?.toString() ?? 'ai',
            'text': item['text']?.toString() ?? '',
          });
        }
      }
    }
    return _ChatThread(
      id: json['id']?.toString() ?? 'thread_${DateTime.now().millisecondsSinceEpoch}',
      title: json['title']?.toString() ?? 'Cuộc trò chuyện mới',
      noteId: json['noteId']?.toString(),
      updatedAtMillis: (json['updatedAtMillis'] is int)
          ? json['updatedAtMillis'] as int
          : DateTime.now().millisecondsSinceEpoch,
      messages: msgs,
    );
  }
}

// Frame Figma: AI Tutor Chat (Đa phiên hội thoại giống ChatGPT / Gemini)
class AiTutorChatScreen extends ConsumerStatefulWidget {
  const AiTutorChatScreen({super.key});

  @override
  ConsumerState<AiTutorChatScreen> createState() => _AiTutorChatScreenState();
}

class _AiTutorChatScreenState extends ConsumerState<AiTutorChatScreen> {
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  List<_ChatThread> _threads = [];
  String? _activeThreadId;
  List<Map<String, String>> _messages = [];
  String? _selectedNoteId;
  AiUploadedFile? _attachedFile;
  AiTutorAnswer? _lastAnswer;
  bool _sending = false;
  bool _loadingHistory = true;
  String? _loadedKey;

  String _storageKey(String? uid, String? email) {
    final cleanUid = (uid ?? '').trim();
    if (cleanUid.isNotEmpty) {
      return 'chat_threads_v2_uid_$cleanUid';
    }
    final cleanEmail = (email ?? '').trim().toLowerCase();
    if (cleanEmail.isNotEmpty && cleanEmail != 'student@studymate.ai') {
      return 'chat_threads_v2_email_$cleanEmail';
    }
    return 'chat_threads_v2_last_active';
  }

  List<Map<String, String>> _welcomeMessages() => [
    {
      'role': 'ai',
      'text':
          'Xin chào! Mình là Gia sư AI StudyMate. Bạn có thể chọn một ghi chú làm ngữ cảnh bên trên và đặt câu hỏi bất kỳ nhé.',
    },
  ];

  _ChatThread _createBlankThread() {
    final now = DateTime.now().millisecondsSinceEpoch;
    return _ChatThread(
      id: 'chat_$now',
      title: 'Cuộc trò chuyện mới',
      updatedAtMillis: now,
      messages: _welcomeMessages(),
    );
  }

  Future<SharedPreferences> _prefs() async {
    return ref.read(studyPreferencesProvider) ??
        await SharedPreferences.getInstance();
  }

  AiTutorAnswer? _extractLastAnswer(List<Map<String, String>> msgs) {
    for (int i = msgs.length - 1; i >= 1; i--) {
      if (msgs[i]['role'] == 'ai' && msgs[i - 1]['role'] == 'user') {
        return AiTutorAnswer(
          question: msgs[i - 1]['text'] ?? '',
          reply: msgs[i]['text'] ?? '',
        );
      }
    }
    return null;
  }

  Future<void> _loadThreads(String? uid, String? email) async {
    final key = _storageKey(uid, email);
    if (_loadedKey == key && !_loadingHistory) return;
    _loadedKey = key;

    final prefs = await _prefs();
    final raw =
        prefs.getString(key) ?? prefs.getString('chat_threads_v2_last_active');

    final restored = <_ChatThread>[];
    if (raw != null && raw.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          for (final item in decoded) {
            if (item is Map) {
              final thread = _ChatThread.fromJson(
                Map<String, dynamic>.from(item),
              );
              if (thread.messages.isNotEmpty) {
                restored.add(thread);
              }
            }
          }
        }
      } catch (_) {}
    }

    restored.sort((a, b) => b.updatedAtMillis.compareTo(a.updatedAtMillis));
    final initialThread =
        restored.isNotEmpty ? restored.first : _createBlankThread();
    final threadList = restored.isNotEmpty ? restored : [initialThread];

    if (!mounted) return;
    setState(() {
      _threads = threadList;
      _activeThreadId = initialThread.id;
      _messages = List<Map<String, String>>.from(initialThread.messages);
      _selectedNoteId = initialThread.noteId;
      _lastAnswer = _extractLastAnswer(initialThread.messages);
      _loadingHistory = false;
    });
    _scrollToBottom();
  }

  Future<void> _persistThreads() async {
    final prefs = await _prefs();
    final uid = ref.read(accountUidProvider);
    final email = ref.read(accountEmailProvider);
    final key = _storageKey(uid, email);
    final encoded = jsonEncode(_threads.map((t) => t.toJson()).toList());
    await prefs.setString(key, encoded);
    await prefs.setString('chat_threads_v2_last_active', encoded);
  }

  String _deriveTitleFromPrompt(String prompt, String existingTitle) {
    if (existingTitle != 'Cuộc trò chuyện mới') return existingTitle;
    final clean = prompt.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (clean.length <= 42) return clean;
    return '${clean.substring(0, 42)}…';
  }

  Future<void> _syncCurrentMessagesToActiveThread({String? firstUserPrompt}) async {
    final activeId = _activeThreadId;
    if (activeId == null) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    final idx = _threads.indexWhere((t) => t.id == activeId);
    if (idx == -1) return;

    final current = _threads[idx];
    final nextTitle = firstUserPrompt != null
        ? _deriveTitleFromPrompt(firstUserPrompt, current.title)
        : current.title;

    final updated = current.copyWith(
      title: nextTitle,
      noteId: _selectedNoteId,
      clearNoteId: _selectedNoteId == null,
      updatedAtMillis: now,
      messages: List<Map<String, String>>.from(_messages),
    );

    final nextList = [..._threads];
    nextList.removeAt(idx);
    nextList.insert(0, updated);

    setState(() {
      _threads = nextList;
    });
    await _persistThreads();
  }

  Future<void> _startNewChat() async {
    if (_sending) return;
    // Nếu phiên hiện tại đang trống (chưa nhắn tin nào) thì giữ nguyên
    final currentIdx = _threads.indexWhere((t) => t.id == _activeThreadId);
    if (currentIdx != -1 && _threads[currentIdx].messages.length <= 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr("Bạn đang ở một cuộc trò chuyện mới rồi.")),
          duration: const Duration(seconds: 1),
        ),
      );
      return;
    }

    final fresh = _createBlankThread();
    setState(() {
      _threads = [fresh, ..._threads];
      _activeThreadId = fresh.id;
      _messages = List<Map<String, String>>.from(fresh.messages);
      _selectedNoteId = null;
      _lastAnswer = null;
    });
    await _persistThreads();
  }

  void _switchToThread(_ChatThread thread) {
    if (_sending) return;
    setState(() {
      _activeThreadId = thread.id;
      _messages = List<Map<String, String>>.from(thread.messages);
      _selectedNoteId = thread.noteId;
      _lastAnswer = _extractLastAnswer(thread.messages);
    });
    _scrollToBottom();
  }

  Future<void> _deleteThread(String threadId) async {
    final nextList = _threads.where((t) => t.id != threadId).toList();
    if (nextList.isEmpty) {
      final fresh = _createBlankThread();
      nextList.add(fresh);
    }
    final nextActive = (_activeThreadId == threadId)
        ? nextList.first
        : nextList.firstWhere(
            (t) => t.id == _activeThreadId,
            orElse: () => nextList.first,
          );

    setState(() {
      _threads = nextList;
      _activeThreadId = nextActive.id;
      _messages = List<Map<String, String>>.from(nextActive.messages);
      _selectedNoteId = nextActive.noteId;
      _lastAnswer = _extractLastAnswer(nextActive.messages);
    });
    await _persistThreads();
  }

  String _formatRelativeTime(int millis) {
    final dt = DateTime.fromMillisecondsSinceEpoch(millis);
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Vừa xong';
    if (diff.inHours < 1) return '${diff.inMinutes} phút trước';
    if (diff.inDays < 1) return '${diff.inHours} giờ trước';
    return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}';
  }

  void _showHistorySheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppTheme.cardOf(context),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            context.tr("Lịch sử trò chuyện AI"),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        FilledButton.icon(
                          onPressed: () async {
                            Navigator.pop(sheetCtx);
                            await _startNewChat();
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: AppTheme.primaryPurple,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                          icon: const Icon(
                            Icons.add_rounded,
                            size: 18,
                            color: Colors.white,
                          ),
                          label: Text(
                            context.tr("Đoạn chat mới"),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      context.tr(
                        "Chọn một mục bên dưới để mở lại toàn bộ nội dung đã trao đổi.",
                      ),
                      style: TextStyle(
                        fontSize: 12.5,
                        color: AppTheme.textSecondaryOf(context),
                      ),
                    ),
                    const SizedBox(height: 14),
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.of(context).size.height * 0.55,
                      ),
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: _threads.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (_, idx) {
                          final item = _threads[idx];
                          final isSelected = item.id == _activeThreadId;
                          final userMsgCount = item.messages
                              .where((m) => m['role'] == 'user')
                              .length;
                          final lastPreview = item.messages.isNotEmpty
                              ? (item.messages.last['text'] ?? '')
                              : '';

                          return InkWell(
                            onTap: () {
                              _switchToThread(item);
                              Navigator.pop(sheetCtx);
                            },
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppTheme.primaryPurple.withValues(
                                        alpha: 0.14,
                                      )
                                    : AppTheme.bgOf(context),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: isSelected
                                      ? AppTheme.primaryPurple
                                      : AppTheme.borderOf(context),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.chat_bubble_outline_rounded,
                                    size: 18,
                                    color: isSelected
                                        ? AppTheme.primaryPurple
                                        : AppTheme.textSecondaryOf(context),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: isSelected
                                                ? FontWeight.w800
                                                : FontWeight.w600,
                                            color: AppTheme.textPrimaryOf(
                                              context,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          userMsgCount == 0
                                              ? context.tr("Chưa có tin nhắn")
                                              : '$userMsgCount câu hỏi • ${_formatRelativeTime(item.updatedAtMillis)} • $lastPreview',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: AppTheme.textSecondaryOf(
                                              context,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: context.tr("Xóa mục này"),
                                    icon: Icon(
                                      Icons.delete_outline_rounded,
                                      size: 18,
                                      color: AppTheme.textSecondaryOf(context),
                                    ),
                                    onPressed: () async {
                                      await _deleteThread(item.id);
                                      setSheetState(() {});
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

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

  Future<void> _pickFile() async {
    if (_sending) return;
    try {
      final picked = await ref.read(aiFilePickerProvider).pickDocument();
      if (!mounted || picked == null) return;
      setState(() => _attachedFile = picked);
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

  Future<void> _send([String? quickPrompt]) async {
    final attached = _attachedFile;
    final rawText = (quickPrompt ?? _msgCtrl.text).trim();
    final text = rawText.isNotEmpty
        ? rawText
        : (attached != null
              ? context.tr(
                  'Hãy tóm tắt và giải thích nội dung chính của tài liệu này.',
                )
              : '');
    if (text.isEmpty || _sending) return;
    _msgCtrl.clear();

    final notes = ref.read(notesProvider);
    final selectedNote = _selectedNoteId == null
        ? null
        : notes.where((n) => n.id == _selectedNoteId).firstOrNull;
    final history = List<Map<String, String>>.from(_messages);
    final displayText = attached == null
        ? text
        : '📎 ${attached.name}\n$text';

    setState(() {
      _sending = true;
      _attachedFile = null;
      _messages.add({'role': 'user', 'text': displayText});
    });
    await _syncCurrentMessagesToActiveThread(firstUserPrompt: text);
    _scrollToBottom();

    try {
      final contextParts = <String>[];
      if (selectedNote != null) {
        contextParts.add(
          'Tiêu đề: ${selectedNote.title}\n'
          'Ý chính: ${selectedNote.keyTakeaway}\n'
          'Nội dung: ${selectedNote.content}',
        );
      }
      if (attached != null) {
        contextParts.add(
          'Tài liệu đính kèm (${attached.name}):\n${attached.extractedText}',
        );
      }
      final combinedContext = contextParts.isEmpty
          ? null
          : contextParts.join('\n\n---\n\n');
      final contextText = combinedContext != null &&
              combinedContext.length > aiMaxExtractedChars
          ? combinedContext.substring(0, aiMaxExtractedChars)
          : combinedContext;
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
          question: displayText,
          reply: reply,
          note: selectedNote,
        );
      });
      await _syncCurrentMessagesToActiveThread();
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
    final uid = ref.watch(accountUidProvider);
    final email = ref.watch(accountEmailProvider);
    if (_loadedKey != _storageKey(uid, email)) {
      Future.microtask(() => _loadThreads(uid, email));
    }

    final notes = ref.watch(notesProvider);
    final selectedId = notes.any((n) => n.id == _selectedNoteId)
        ? _selectedNoteId
        : null;
    final lastAnswer = _lastAnswer;
    final activeThread = _threads
        .where((t) => t.id == _activeThreadId)
        .firstOrNull;

    return FigmaScaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: InkWell(
          onTap: _showHistorySheet,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    activeThread?.title ?? 'AI Tutor Chat',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.keyboard_arrow_down_rounded, size: 20),
              ],
            ),
          ),
        ),
        actions: [
          IconButton(
            tooltip: context.tr("Danh sách lịch sử chat"),
            icon: Badge(
              isLabelVisible: _threads.length > 1,
              label: Text('${_threads.length}'),
              child: const Icon(Icons.history_rounded, size: 21),
            ),
            onPressed: _sending ? null : _showHistorySheet,
          ),
          IconButton(
            tooltip: context.tr("Cuộc trò chuyện mới"),
            icon: const Icon(Icons.edit_square, size: 20),
            onPressed: _sending ? null : _startNewChat,
          ),
          if (lastAnswer != null)
            IconButton(
              tooltip: context.tr("Chi tiết giải đáp"),
              icon: const Icon(Icons.article_outlined, size: 20),
              onPressed: _sending
                  ? null
                  : () => context.push('/ai-answer-detail', extra: lastAnswer),
            ),
        ],
      ),
      body: _loadingHistory
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                if (notes.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
                    child: DropdownButtonFormField<String?>(
                      initialValue: selectedId,
                      isExpanded: true,
                      dropdownColor: AppTheme.cardOf(context),
                      decoration: InputDecoration(
                        labelText: context.tr("Ngữ cảnh ghi chú (tùy chọn)"),
                        isDense: true,
                      ),
                      items: [
                        DropdownMenuItem<String?>(
                          value: null,
                          child: Text(
                            context.tr("Không gắn ghi chú cụ thể"),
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
                      onChanged: _sending
                          ? null
                          : (v) async {
                              setState(() => _selectedNoteId = v);
                              await _syncCurrentMessagesToActiveThread();
                            },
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
                      _ChipBtn(
                        context.tr("Giải thích trọng tâm bài này"),
                        _sending
                            ? null
                            : () => _send(
                                context.tr("Giải thích trọng tâm bài này"),
                              ),
                      ),
                      const SizedBox(width: 8),
                      _ChipBtn(
                        context.tr("Cho ví dụ minh họa dễ hiểu"),
                        _sending
                            ? null
                            : () => _send(
                                context.tr("Cho ví dụ minh họa dễ hiểu"),
                              ),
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
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  context.tr("AI Tutor đang trả lời..."),
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: AppTheme.textSecondaryOf(context),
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
                                : AppTheme.cardOf(context),
                            borderRadius: BorderRadius.circular(16),
                            border: isUser
                                ? null
                                : Border.all(color: AppTheme.borderOf(context)),
                          ),
                          child: Text(
                            idx == 0 ? context.tr(m['text']!) : m['text']!,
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
                  padding: const EdgeInsets.fromLTRB(12, 10, 14, 16),
                  decoration: BoxDecoration(
                    color: AppTheme.cardOf(context),
                    border: Border(
                      top: BorderSide(color: AppTheme.borderOf(context)),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_attachedFile != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Container(
                            key: const Key('ai_chat_attached_file_chip'),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryPurple.withValues(
                                alpha: 0.14,
                              ),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: AppTheme.primaryPurple.withValues(
                                  alpha: 0.45,
                                ),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.description_outlined,
                                  size: 16,
                                  color: AppTheme.primaryPurple,
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    '${_attachedFile!.name} (${_attachedFile!.formattedSize})',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                InkWell(
                                  onTap: _sending
                                      ? null
                                      : () =>
                                            setState(() => _attachedFile = null),
                                  child: const Icon(
                                    Icons.close_rounded,
                                    size: 16,
                                    color: AppTheme.accentRose,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      Row(
                        children: [
                          IconButton(
                            key: const Key('ai_chat_attach_file_btn'),
                            tooltip: context.tr('Đính kèm file'),
                            onPressed: _sending ? null : _pickFile,
                            icon: const Icon(
                              Icons.attach_file_rounded,
                              color: AppTheme.primaryPurple,
                            ),
                          ),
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
                            icon: const Icon(
                              Icons.send_rounded,
                              color: Colors.white,
                            ),
                          ),
                        ],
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
      backgroundColor: AppTheme.cardOf(context),
      side: BorderSide(color: AppTheme.borderOf(context)),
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
  bool _useUploadedFile = false;
  AiUploadedFile? _uploadedFile;
  bool _loading = false;
  AiSummaryResult? _result;
  String? _summarizedTitle;
  String? _summarizedNoteId;
  String? _errorMessage;

  NoteModel? _selectedNote(List<NoteModel> notes) =>
      notes.where((note) => note.id == _selectedNoteId).firstOrNull ??
      notes.firstOrNull;

  Future<void> _pickFile() async {
    if (_loading) return;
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

  Future<void> _summarize() async {
    final uploaded = _useUploadedFile ? _uploadedFile : null;
    final note = _useUploadedFile
        ? uploaded?.toVirtualNote(subjectName: context.tr('Tài liệu tải lên'))
        : _selectedNote(ref.read(notesProvider));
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
        _summarizedTitle = note.title;
        _summarizedNoteId = _useUploadedFile ? null : note.id;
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
    final canSummarize =
        !_loading &&
        (_useUploadedFile ? _uploadedFile != null : selectedNote != null);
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
              "Chọn ghi chú hoặc tải file tài liệu để AI tổng hợp ý chính cốt lõi.",
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: Center(child: Text(context.tr('Từ ghi chú'))),
                  selected: !_useUploadedFile,
                  selectedColor: AppTheme.primaryPurple,
                  backgroundColor: AppTheme.cardOf(context),
                  onSelected: _loading
                      ? null
                      : (_) => setState(() => _useUploadedFile = false),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ChoiceChip(
                  key: const Key('ai_summary_upload_tab'),
                  label: Center(child: Text(context.tr('Tải file'))),
                  selected: _useUploadedFile,
                  selectedColor: AppTheme.primaryPurple,
                  backgroundColor: AppTheme.cardOf(context),
                  onSelected: _loading
                      ? null
                      : (_) => setState(() => _useUploadedFile = true),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_useUploadedFile) ...[
            AiFileUploadCard(
              file: _uploadedFile,
              busy: _loading,
              onPick: _pickFile,
              onClear: () => setState(() => _uploadedFile = null),
            ),
            const SizedBox(height: 16),
            FigmaPrimaryButton(
              label: _loading
                  ? context.tr("AI đang tóm tắt...")
                  : context.tr("Tóm tắt bằng Gemini AI"),
              icon: Icons.summarize_rounded,
              onPressed: canSummarize ? _summarize : null,
            ),
          ] else if (notes.isEmpty)
            FigmaSectionCard(
              title: context.tr("Chưa có ghi chú nào"),
              subtitle: context.tr(
                "Hãy tạo ghi chú hoặc chuyển sang mục Tải file để dùng AI Study Summary.",
              ),
            )
          else ...[
            Text(
              context.tr("Chọn ghi chú cần tóm tắt"),
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: selectedNote?.id,
              isExpanded: true,
              dropdownColor: AppTheme.cardOf(context),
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
              onPressed: canSummarize ? _summarize : null,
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
              title: _summarizedTitle ?? context.tr("Bản tóm tắt AI"),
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
                _summarizedNoteId != null
                    ? '/ai-generator?noteId=$_summarizedNoteId'
                    : '/ai-generator',
              ),
            ),
          ],
        ],
      ),
    );
  }
}
