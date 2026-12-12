import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/figma_scaffold.dart';
import '../../data/providers/study_providers.dart';

class FlashcardScreen extends ConsumerStatefulWidget {
  const FlashcardScreen({super.key});

  @override
  ConsumerState<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends ConsumerState<FlashcardScreen> {
  int _idx = 0;
  bool _flipped = false;

  @override
  Widget build(BuildContext context) {
    final cards = ref.watch(flashcardsProvider);
    if (cards.isEmpty) {
      return const FigmaScaffold(
        body: Center(child: Text('Chưa có thẻ ghi nhớ.')),
      );
    }
    final card = cards[_idx];

    return FigmaScaffold(
      orbColor: AppTheme.accentTeal,
      appBar: AppBar(title: Text('Thẻ ghi nhớ (${_idx + 1}/${cards.length})')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Spacer(),
            GestureDetector(
              onTap: () => setState(() => _flipped = !_flipped),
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
                      height: 300,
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
                                  ? 'ĐÁP ÁN & GIẢI THÍCH'
                                  : 'CÂU HỎI / THUẬT NGỮ',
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
                            const SizedBox(height: 20),
                            Text(
                              card.example,
                              style: const TextStyle(
                                color: Color(0xFF64748B),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const Spacer(),
            FigmaPrimaryButton(
              label: 'Lật thẻ & xem đáp án',
              color: AppTheme.accentTeal,
              onPressed: () => setState(() => _flipped = !_flipped),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: FigmaPrimaryButton(
                    label: 'Thẻ trước',
                    color: AppTheme.cardOf(context),
                    onPressed: _idx > 0
                        ? () => setState(() {
                            _idx--;
                            _flipped = false;
                          })
                        : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FigmaPrimaryButton(
                    label: 'Thẻ tiếp theo',
                    onPressed: _idx < cards.length - 1
                        ? () => setState(() {
                            _idx++;
                            _flipped = false;
                          })
                        : null,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
