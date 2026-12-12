import '../../core/l10n/study_localizations.dart';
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
    required this.safePadding,
    required this.spotlight,
    required this.child,
  });

  final EdgeInsets safePadding;
  final Rect spotlight;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: CustomSingleChildLayout(
        delegate: _TooltipLayout(safePadding, spotlight),
        child: SingleChildScrollView(child: child),
      ),
    );
  }
}

class _TooltipLayout extends SingleChildLayoutDelegate {
  const _TooltipLayout(this.safePadding, this.spotlight);

  final EdgeInsets safePadding;
  final Rect spotlight;
  static const horizontalPadding = 16.0;
  static const gap = 12.0;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    return BoxConstraints(
      minWidth: math.max(0.0, constraints.maxWidth - 2 * horizontalPadding),
      maxWidth: math.max(0.0, constraints.maxWidth - 2 * horizontalPadding),
      maxHeight: math.max(
        0.0,
        constraints.maxHeight - safePadding.vertical - 2 * gap,
      ),
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final top = safePadding.top + gap;
    final bottom = size.height - safePadding.bottom - gap;
    final below = spotlight.bottom + gap;
    final above = spotlight.top - gap;
    final preferred =
        bottom - below >= childSize.height || bottom - below >= above - top
        ? below
        : above - childSize.height;
    return Offset(
      horizontalPadding,
      preferred.clamp(top, math.max(top, bottom - childSize.height)).toDouble(),
    );
  }

  @override
  bool shouldRelayout(_TooltipLayout old) =>
      safePadding != old.safePadding || spotlight != old.spotlight;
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
        color: AppTheme.cardOf(context),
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
                          ? context.tr(step.badge)
                          : context.tr("Bước {0} / {1} • {2}", [
                              stepIndex,
                              totalSteps - 1,
                              context.tr(step.badge),
                            ]),
                      style: TextStyle(
                        color: step.accentColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      context.tr(step.title),
                      style: TextStyle(
                        color: AppTheme.textPrimaryOf(context),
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
                  foregroundColor: AppTheme.textSecondaryOf(context),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: const Size(0, 32),
                ),
                child: Text(
                  context.tr("Bỏ qua"),
                  style: TextStyle(fontSize: 12.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            context.tr(step.description),
            style: TextStyle(
              color: AppTheme.textSecondaryOf(context),
              fontSize: 13.5,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6,
            runSpacing: 4,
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
                      color: active ? step.accentColor : AppTheme.borderOf(context),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  );
                }),
              ),
              if (!isFirst)
                TextButton(
                  onPressed: controller.previousStep,
                  style: TextButton.styleFrom(
                    foregroundColor: AppTheme.textSecondaryOf(context),
                  ),
                  child: Text(context.tr("Quay lại")),
                ),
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
                  context.tr(
                    step.primaryActionLabel ??
                        (isLast ? 'Bắt đầu sử dụng' : 'Tiếp theo'),
                  ),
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
