import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import 'tutorial_controller.dart';

class SpotlightTutorialOverlay extends ConsumerStatefulWidget {
  const SpotlightTutorialOverlay({super.key});

  @override
  ConsumerState<SpotlightTutorialOverlay> createState() =>
      _SpotlightTutorialOverlayState();
}

class _SpotlightTutorialOverlayState
    extends ConsumerState<SpotlightTutorialOverlay> {
  Rect? _targetRect;
  int _lastMeasuredStep = -1;

  void _scheduleMeasure(TutorialStepItem step, int stepIndex) {
    if (_lastMeasuredStep == stepIndex) return;
    _lastMeasuredStep = stepIndex;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final key = step.targetKey;
      if (key == null) {
        setState(() => _targetRect = null);
        return;
      }
      final targetContext = key.currentContext;
      if (targetContext != null) {
        try {
          await Scrollable.ensureVisible(
            targetContext,
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            alignment: 0.35,
          );
        } catch (_) {
          // Bottom navigation items are outside Scrollables.
        }
      }
      if (!mounted) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _updateRect(key);
      });
    });
  }

  void _updateRect(GlobalKey key) {
    final renderObject = key.currentContext?.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) {
      setState(() => _targetRect = null);
      return;
    }
    final overlayBox = context.findRenderObject();
    if (overlayBox is! RenderBox) return;
    final offset = renderObject.localToGlobal(
      Offset.zero,
      ancestor: overlayBox,
    );
    final raw = offset & renderObject.size;
    setState(() => _targetRect = raw.inflate(6));
  }

  @override
  Widget build(BuildContext context) {
    final tutorial = ref.watch(tutorialControllerProvider);
    final steps = ref.watch(tutorialStepsProvider);
    if (!tutorial.isActive || steps.isEmpty) {
      _lastMeasuredStep = -1;
      return const SizedBox.shrink();
    }

    final safeIndex = tutorial.stepIndex.clamp(0, steps.length - 1);
    final step = steps[safeIndex];
    _scheduleMeasure(step, safeIndex);

    final size = MediaQuery.sizeOf(context);
    final padding = MediaQuery.paddingOf(context);
    final rect = _targetRect;
    final isIntro = step.targetKey == null || rect == null;

    return Positioned.fill(
      child: Material(
        type: MaterialType.transparency,
        child: Stack(
          children: [
            // Absorb all touches behind the tutorial so new users finish/skip first.
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {},
                child: CustomPaint(
                  painter: _SpotlightBackdropPainter(
                    spotlight: rect,
                    accentColor: step.accentColor,
                  ),
                ),
              ),
            ),
            if (isIntro)
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _TutorialTooltipCard(
                    step: step,
                    stepIndex: safeIndex,
                    totalSteps: steps.length,
                  ),
                ),
              )
            else
              _PositionedTooltip(
                screenSize: size,
                safePadding: padding,
                spotlight: rect,
                child: _TutorialTooltipCard(
                  step: step,
                  stepIndex: safeIndex,
                  totalSteps: steps.length,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PositionedTooltip extends StatelessWidget {
  const _PositionedTooltip({
    required this.screenSize,
    required this.safePadding,
    required this.spotlight,
    required this.child,
  });

  final Size screenSize;
  final EdgeInsets safePadding;
  final Rect spotlight;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final spaceBelow =
        screenSize.height - safePadding.bottom - spotlight.bottom;
    final spaceAbove = spotlight.top - safePadding.top;
    final placeBelow = spaceBelow >= 230 || spaceBelow >= spaceAbove;
    const horizontalPadding = 16.0;

    if (placeBelow) {
      final top = math.min(
        spotlight.bottom + 14,
        math.max(safePadding.top + 12, screenSize.height - 280),
      );
      return Positioned(
        left: horizontalPadding,
        right: horizontalPadding,
        top: top,
        child: child,
      );
    }

    final bottom = math.min(
      screenSize.height - spotlight.top + 14,
      math.max(safePadding.bottom + 12, screenSize.height - 280),
    );
    return Positioned(
      left: horizontalPadding,
      right: horizontalPadding,
      bottom: bottom,
      child: child,
    );
  }
}

class _TutorialTooltipCard extends ConsumerWidget {
  const _TutorialTooltipCard({
    required this.step,
    required this.stepIndex,
    required this.totalSteps,
  });

  final TutorialStepItem step;
  final int stepIndex;
  final int totalSteps;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(tutorialControllerProvider.notifier);
    final isFirst = stepIndex == 0;
    final isLast = stepIndex == totalSteps - 1;

    return Container(
      key: const Key('tutorial_tooltip_card'),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: step.accentColor.withValues(alpha: 0.75),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: step.accentColor.withValues(alpha: 0.25),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: step.accentColor.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(step.icon, color: step.accentColor, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isFirst
                          ? step.badge
                          : 'Bước $stepIndex / ${totalSteps - 1} • ${step.badge}',
                      style: TextStyle(
                        color: step.accentColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      step.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: controller.skip,
                style: TextButton.styleFrom(
                  foregroundColor: AppTheme.textSecondary,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: const Size(0, 32),
                ),
                child: const Text('Bỏ qua', style: TextStyle(fontSize: 12.5)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            step.description,
            style: const TextStyle(
              color: Color(0xFFD6DCE8),
              fontSize: 13.5,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(totalSteps, (index) {
                  final active = index == stepIndex;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(right: 5),
                    width: active ? 18 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: active ? step.accentColor : AppTheme.borderDark,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  );
                }),
              ),
              const Spacer(),
              if (!isFirst)
                TextButton(
                  onPressed: controller.previousStep,
                  style: TextButton.styleFrom(
                    foregroundColor: AppTheme.textSecondary,
                  ),
                  child: const Text('Quay lại'),
                ),
              const SizedBox(width: 6),
              ElevatedButton(
                onPressed: controller.nextStep,
                style: ElevatedButton.styleFrom(
                  backgroundColor: step.accentColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  step.primaryActionLabel ??
                      (isLast ? 'Bắt đầu sử dụng' : 'Tiếp theo'),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SpotlightBackdropPainter extends CustomPainter {
  const _SpotlightBackdropPainter({
    required this.spotlight,
    required this.accentColor,
  });

  final Rect? spotlight;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final full = Path()..addRect(Offset.zero & size);
    final paint = Paint()..color = Colors.black.withValues(alpha: 0.78);

    if (spotlight == null) {
      canvas.drawPath(full, paint);
      return;
    }

    final cutoutRRect = RRect.fromRectAndRadius(
      spotlight!,
      const Radius.circular(16),
    );
    final path = Path()
      ..fillType = PathFillType.evenOdd
      ..addPath(full, Offset.zero)
      ..addRRect(cutoutRRect);
    canvas.drawPath(path, paint);

    final glowPaint = Paint()
      ..color = accentColor.withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    canvas.drawRRect(cutoutRRect, glowPaint);
  }

  @override
  bool shouldRepaint(covariant _SpotlightBackdropPainter oldDelegate) {
    return oldDelegate.spotlight != spotlight ||
        oldDelegate.accentColor != accentColor;
  }
}
