import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:vide/theme.dart';

class FocusTimerRing extends StatelessWidget {
  const FocusTimerRing({
    super.key,
    required this.progress,
    required this.color,
    required this.isGlowing,
    required this.timeLabel,
    required this.sessionLabel,
  });

  final double progress;
  final Color color;
  final bool isGlowing;
  final String timeLabel;
  final String sessionLabel;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final diameter = math
            .min(constraints.maxWidth, AppSizes.focusPopoverMaxWidth)
            .toDouble();
        return SizedBox.square(
          dimension: diameter,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: progress),
            duration: AppMotion.focusTimerTickInterval,
            curve: Curves.linear,
            builder: (context, animatedProgress, _) {
              final colors = AppColors.of(context);
              return CustomPaint(
                painter: _FocusTimerRingPainter(
                  progress: animatedProgress,
                  trackColor: colors.line,
                  progressColor: color,
                  isGlowing: isGlowing,
                ),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.space12),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            timeLabel,
                            maxLines: 1,
                            style: AppTextStyles.focusSessionTimer.copyWith(
                              color: colors.green,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.space4),
                        Text(
                          sessionLabel,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.focusPopoverMeta.copyWith(
                            color: colors.gray,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _FocusTimerRingPainter extends CustomPainter {
  const _FocusTimerRingPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
    required this.isGlowing,
  });

  final double progress;
  final Color trackColor;
  final Color progressColor;
  final bool isGlowing;

  @override
  void paint(Canvas canvas, Size size) {
    final strokeWidth = AppSpacing.space5;
    final radius = (size.shortestSide - strokeWidth) / 2;
    final center = Offset(size.width / 2, size.height / 2);
    final bounds = Rect.fromCircle(center: center, radius: radius);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );

    if (progress <= 0) return;

    final sweep = math.pi * 2 * progress.clamp(0.0, 1.0).toDouble();
    final arcStart = -math.pi / 2;
    if (isGlowing) {
      canvas.drawArc(
        bounds,
        arcStart,
        sweep,
        false,
        Paint()
          ..color = progressColor.withValues(
            alpha: AppOpacity.focusPopoverShadow,
          )
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = strokeWidth + AppSpacing.space8
          ..maskFilter = const MaskFilter.blur(
            BlurStyle.normal,
            AppSpacing.space8,
          ),
      );
    }

    canvas.drawArc(
      bounds,
      arcStart,
      sweep,
      false,
      Paint()
        ..color = progressColor
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = strokeWidth,
    );
  }

  @override
  bool shouldRepaint(covariant _FocusTimerRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.progressColor != progressColor ||
        oldDelegate.isGlowing != isGlowing;
  }
}
