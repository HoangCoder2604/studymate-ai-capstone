import '../../core/l10n/study_localizations.dart';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/figma_scaffold.dart';
import '../../data/providers/study_providers.dart';
import '../../domain/models/study_models.dart';

// Frame Figma: Chi tiết bộ thẻ ghi nhớ
class FlashcardDeckScreen extends ConsumerWidget {
  final String? deckFilter;
  const FlashcardDeckScreen({super.key, this.deckFilter});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allCards = ref.watch(flashcardsProvider);
    final filteredCards = (deckFilter == null || deckFilter!.trim().isEmpty)
        ? allCards
        : allCards.where((c) => c.deckName == deckFilter).toList();
    final cards = filteredCards.isNotEmpty ? filteredCards : allCards;
    final deckTitle = (deckFilter != null && filteredCards.isNotEmpty)
        ? deckFilter!
        : context.tr("Chủ đề tổng hợp");

    return FigmaScaffold(
      appBar: AppBar(title: Text(context.tr("Chi tiết bộ thẻ ghi nhớ"))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          FigmaHeroBanner(
            badge: 'Spaced Repetition',
            title: '${cards.length} ${context.tr("thẻ")} • $deckTitle',
            subtitle: context.tr(
              "Ôn tập chủ động và đánh giá mức độ ghi nhớ từng thẻ.",
            ),
          ),
          const SizedBox(height: 16),
          ...cards.map(
            (c) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: FigmaSectionCard(
                badge:
                    '${context.tr(c.deckName)} • ${context.tr(c.memoryRating)}',
                badgeColor: AppTheme.accentTeal,
                title: c.front,
                subtitle: c.back,
                onTap: () => context.push('/flashcard-study?id=${c.id}'),
              ),
            ),
          ),
          const SizedBox(height: 16),
          FigmaPrimaryButton(
            label: context.tr("Bắt đầu học thẻ"),
            color: AppTheme.accentTeal,
            textColor: Colors.black,
            onPressed: cards.isEmpty
                ? null
                : () {
                    final query = (deckFilter != null && filteredCards.isNotEmpty)
                        ? '?deck=${Uri.encodeComponent(deckFilter!)}'
                        : '';
                    context.push('/flashcard-study$query');
                  },
          ),
          const SizedBox(height: 10),
          FigmaPrimaryButton(
            label: context.tr("Tạo thẻ ghi nhớ mới"),
            color: AppTheme.cardOf(context),
            icon: Icons.add,
            onPressed: () => context.push('/flashcard-create'),
          ),
        ],
      ),
    );
  }
}

// Frame Figma: Thẻ ghi nhớ đang học + Đánh giá mức độ ghi nhớ (Quên / Khó / Tốt / Dễ)
class FlashcardStudyScreen extends ConsumerStatefulWidget {
  const FlashcardStudyScreen({super.key, this.cardId, this.deckFilter});

  final String? cardId;
  final String? deckFilter;

  @override
  ConsumerState<FlashcardStudyScreen> createState() =>
      _FlashcardStudyScreenState();
}

class _FlashcardStudyScreenState extends ConsumerState<FlashcardStudyScreen> {
  int _idx = 0;
  bool _flipped = false;
  bool _saving = false;

  Future<void> _rateAndNext(String cardId, String rating, int total) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await ref.read(flashcardsProvider.notifier).rateCard(cardId, rating);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr("Không lưu được mức độ ghi nhớ."))),
      );
      return;
    }
    if (!mounted) return;
    setState(() => _saving = false);
    if (_idx < total - 1) {
      setState(() {
        _idx++;
        _flipped = false;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr("Đã hoàn thành lượt ôn tập bộ thẻ!")),
        ),
      );
      if (ModalRoute.of(context)?.isCurrent != true) return;
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/flashcards');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final allCards = ref.watch(flashcardsProvider);
    final cards = widget.cardId != null
        ? allCards.where((card) => card.id == widget.cardId).toList()
        : (widget.deckFilter != null && widget.deckFilter!.trim().isNotEmpty)
            ? allCards
                .where((card) => card.deckName == widget.deckFilter)
                .toList()
            : allCards;
    if (_idx >= cards.length) {
      return FigmaScaffold(
        appBar: AppBar(title: Text(context.tr("Ôn thẻ ghi nhớ"))),
        body: Center(child: Text(context.tr("Không có thẻ ghi nhớ để ôn."))),
      );
    }
    final card = cards[_idx];

    return FigmaScaffold(
      orbColor: AppTheme.accentTeal,
      appBar: AppBar(
        title: Text(
          context.tr("Thẻ đang học ({0}/{1})", [_idx + 1, cards.length]),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Spacer(),
            GestureDetector(
              onTap: _saving
                  ? null
                  : () => setState(() => _flipped = !_flipped),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: _flipped ? pi : 0),
                duration: const Duration(milliseconds: 380),
                builder: (context, angle, _) {
                  final showBack = angle > pi / 2;
                  return Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, 0.001)
                      ..rotateY(angle),
                    child: Container(
                      height: 290,
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppTheme.flashcardCream,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.identity()
                          ..rotateY(showBack ? pi : 0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              showBack
                                  ? context.tr("ĐÁP ÁN & VÍ DỤ")
                                  : context.tr("CÂU HỎI / THUẬT NGỮ"),
                              style: const TextStyle(
                                color: Color(0xFF64748B),
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              showBack ? card.back : card.front,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: const Color(0xFF0F172A),
                                fontSize: showBack ? 17 : 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            if (showBack && card.example.trim().isNotEmpty) ...[
                              const SizedBox(height: 12),
                              Text(
                                card.example,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Color(0xFF475569),
                                  fontSize: 12.5,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const Spacer(),
            if (!_flipped)
              FigmaPrimaryButton(
                label: context.tr("Lật thẻ & xem đáp án"),
                color: AppTheme.accentTeal,
                textColor: Colors.black,
                onPressed: () => setState(() => _flipped = true),
              )
            else ...[
              Text(
                _saving
                    ? context.tr("Đang lưu mức độ ghi nhớ…")
                    : context.tr("Đánh giá mức độ ghi nhớ của bạn:"),
                style: TextStyle(
                  color: AppTheme.textSecondaryOf(context),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _RatingBtn(
                    label: context.tr("Quên"),
                    color: AppTheme.accentRose,
                    onTap: _saving
                        ? null
                        : () => _rateAndNext(card.id, 'Quên', cards.length),
                  ),
                  const SizedBox(width: 8),
                  _RatingBtn(
                    label: context.tr("Khó"),
                    color: AppTheme.accentAmber,
                    onTap: _saving
                        ? null
                        : () => _rateAndNext(card.id, 'Khó', cards.length),
                  ),
                  const SizedBox(width: 8),
                  _RatingBtn(
                    label: context.tr("Tốt"),
                    color: AppTheme.accentBlue,
                    onTap: _saving
                        ? null
                        : () => _rateAndNext(card.id, 'Tốt', cards.length),
                  ),
                  const SizedBox(width: 8),
                  _RatingBtn(
                    label: context.tr("Dễ"),
                    color: AppTheme.accentTeal,
                    onTap: _saving
                        ? null
                        : () => _rateAndNext(card.id, 'Dễ', cards.length),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _RatingBtn extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback? onTap;
  const _RatingBtn({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 13),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Frame Figma: Tạo thẻ ghi nhớ mới
class FlashcardCreateScreen extends ConsumerStatefulWidget {
  const FlashcardCreateScreen({super.key});

  @override
  ConsumerState<FlashcardCreateScreen> createState() =>
      _FlashcardCreateScreenState();
}

class _FlashcardCreateScreenState extends ConsumerState<FlashcardCreateScreen> {
  final _frontCtrl = TextEditingController();
  final _backCtrl = TextEditingController();
  final _exampleCtrl = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _frontCtrl.dispose();
    _backCtrl.dispose();
    _exampleCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final front = _frontCtrl.text.trim();
    final back = _backCtrl.text.trim();
    if (_saving || front.isEmpty || back.isEmpty) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(flashcardsProvider.notifier)
          .addFlashcard('Thẻ tự tạo', front, back, _exampleCtrl.text.trim());
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr("Không lưu được thẻ. Hãy thử lại."))),
      );
      return;
    }
    if (mounted && ModalRoute.of(context)?.isCurrent == true) {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/flashcards');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return FigmaScaffold(
      orbColor: AppTheme.accentTeal,
      appBar: AppBar(title: Text(context.tr("Tạo thẻ ghi nhớ mới"))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          FigmaHeroBanner(
            badge: context.tr("Bộ thẻ cá nhân"),
            title: context.tr("Thêm câu hỏi, đáp án và ví dụ"),
            subtitle: context.tr(
              "Tự tạo flashcard giúp ghi nhớ sâu hơn trong lúc ôn bài.",
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _frontCtrl,
            decoration: InputDecoration(
              labelText: context.tr("Mặt trước (Câu hỏi / Thuật ngữ)"),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _backCtrl,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: context.tr("Mặt sau (Định nghĩa / Đáp án)"),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _exampleCtrl,
            decoration: InputDecoration(
              labelText: context.tr("Ví dụ minh họa"),
            ),
          ),
          const SizedBox(height: 24),
          FigmaPrimaryButton(
            label: _saving
                ? context.tr("Đang lưu thẻ…")
                : context.tr("Lưu thẻ ghi nhớ"),
            color: AppTheme.accentTeal,
            textColor: Colors.black,
            onPressed: _saving ? null : _save,
          ),
        ],
      ),
    );
  }
}

// Frames Figma: Từ vựng học thuật & Luyện từ vựng
class AcademicVocabScreen extends StatefulWidget {
  const AcademicVocabScreen({super.key});

  @override
  State<AcademicVocabScreen> createState() => _AcademicVocabScreenState();
}

class _AcademicVocabScreenState extends State<AcademicVocabScreen> {
  static const _roundSize = 5;
  final _scrollController = ScrollController();
  AssetBundle? _assetBundle;
  late Future<void> _loading;
  late Map<String, List<VocabItem>> _topics;
  late String _topic;
  late List<VocabItem> _words;
  late List<VocabItem> _options;
  int _practiceIndex = 0;
  int? _selectedOption;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bundle = DefaultAssetBundle.of(context);
    if (identical(bundle, _assetBundle)) return;
    _assetBundle = bundle;
    _loading = _loadVocabulary(bundle);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadVocabulary(AssetBundle bundle) async {
    final json =
        jsonDecode(await bundle.loadString('assets/vocabulary.json'))
            as Map<String, dynamic>;
    final topics = json.map(
      (topic, entries) => MapEntry(
        topic,
        (entries as List<dynamic>)
            .map((entry) => VocabItem.fromJson(entry as Map<String, dynamic>))
            .toList(),
      ),
    );
    final hasInvalidTopic = topics.values.any((words) {
      final spellings = {for (final word in words) word.word.toLowerCase()};
      final meanings = {for (final word in words) word.meaning.toLowerCase()};
      return words.length < 4 ||
          spellings.contains('') ||
          meanings.contains('') ||
          spellings.length != words.length ||
          meanings.length != words.length;
    });
    if (topics.isEmpty || hasInvalidTopic) {
      throw const FormatException(
        'Each vocabulary topic must contain at least four distinct words and meanings.',
      );
    }
    if (!mounted || !identical(bundle, _assetBundle)) return;
    _topics = topics;
    _startRound(topics.keys.first);
  }

  void _startRound(String topic) {
    _topic = topic;
    final shuffled = [..._topics[topic]!]..shuffle();
    _words = shuffled.take(_roundSize).toList();
    _practiceIndex = 0;
    _prepareQuestion();
  }

  void _prepareQuestion() {
    final current = _words[_practiceIndex];
    final distractors =
        _topics[_topic]!.where((word) => word != current).toList()..shuffle();
    _options = [current, ...distractors.take(3)]..shuffle();
    _selectedOption = null;
  }

  @override
  Widget build(BuildContext context) {
    return FigmaScaffold(
      appBar: AppBar(title: Text(context.tr("Từ vựng học thuật & Luyện tập"))),
      body: FutureBuilder<void>(
        future: _loading,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(context.tr('Không tải được bộ từ vựng.')),
                  TextButton(
                    onPressed: () => setState(
                      () => _loading = _loadVocabulary(_assetBundle!),
                    ),
                    child: Text(context.tr('Thử lại')),
                  ),
                ],
              ),
            );
          }
          return _buildPractice(context);
        },
      ),
    );
  }

  Widget _buildPractice(BuildContext context) {
    final current = _words[_practiceIndex];
    final lastWord = _practiceIndex == _words.length - 1;

    return ListView(
      controller: _scrollController,
      padding: const EdgeInsets.all(20),
      children: [
        FigmaHeroBanner(
          badge: 'Academic English',
          title: context.tr("Bộ từ vựng tiếng Anh chuyên ngành"),
          subtitle: context.tr(
            "Chọn nghĩa tiếng Việt phù hợp nhất cho từ vựng dưới đây.",
          ),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          initialValue: _topic,
          isExpanded: true,
          decoration: InputDecoration(labelText: context.tr('Chủ đề từ vựng')),
          items: [
            for (final topic in _topics.keys)
              DropdownMenuItem(value: topic, child: Text(context.tr(topic))),
          ],
          onChanged: (topic) {
            if (topic == null || topic == _topic) return;
            setState(() => _startRound(topic));
          },
        ),
        const SizedBox(height: 16),
        FigmaSectionCard(
          badge: context.tr("Luyện từ vựng ({0}/{1})", [
            _practiceIndex + 1,
            _words.length,
          ]),
          badgeColor: AppTheme.accentTeal,
          title: '${current.word}  ${current.phonetic}',
          subtitle: context.tr("Ví dụ: \"{0}\"", [current.example]),
        ),
        const SizedBox(height: 14),
        ...List.generate(_options.length, (i) {
          final isPicked = _selectedOption == i;
          final isRight = _options[i] == current;
          Color border = AppTheme.borderOf(context);
          if (_selectedOption != null) {
            if (isRight) border = AppTheme.accentTeal;
            if (isPicked && !isRight) border = AppTheme.accentRose;
          }
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: FigmaSectionCard(
              badge: String.fromCharCode(65 + i),
              badgeColor: border == AppTheme.borderOf(context)
                  ? AppTheme.primaryPurple
                  : border,
              title: _options[i].meaning,
              subtitle: _selectedOption != null && isRight
                  ? context.tr("Đáp án chính xác!")
                  : context.tr("Chạm để chọn đáp án"),
              borderColor: border,
              onTap: () => setState(() => _selectedOption = i),
            ),
          );
        }),
        const SizedBox(height: 14),
        FigmaPrimaryButton(
          label: context.tr(lastWord ? 'Luyện lượt mới' : 'Từ tiếp theo'),
          onPressed: () {
            setState(() {
              if (lastWord) {
                _startRound(_topic);
              } else {
                _practiceIndex++;
                _prepareQuestion();
              }
            });
            _scrollController.jumpTo(0);
          },
        ),
      ],
    );
  }
}
