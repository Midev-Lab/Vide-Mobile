import 'package:flutter/material.dart';

import 'package:vide/theme.dart';
import 'package:vide/widgets/app_pressable.dart';
import 'package:vide/providers/focus_timer_controller.dart';

class FocusTimerControlCard extends StatelessWidget {
  const FocusTimerControlCard({
    super.key,
    required this.controller,
    required this.onPauseResume,
    required this.onEnd,
  });

  final FocusTimerController controller;
  final VoidCallback onPauseResume;
  final VoidCallback onEnd;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final colors = AppColors.of(context);
        final isPaused = controller.state == FocusTimerState.paused;

        return Material(
          type: MaterialType.transparency,
          child: Container(
            decoration: BoxDecoration(
              color: colors.card,
              borderRadius: AppRadii.focusSessionCard,
              border: Border.all(
                color: colors.green.withValues(
                  alpha: AppOpacity.focusPopoverBorder,
                ),
                width: AppSizes.focusPopoverBorderWidth,
              ),
              boxShadow: [
                BoxShadow(
                  color: colors.green.withValues(
                    alpha: AppOpacity.focusSessionCardShadow,
                  ),
                  blurRadius: AppSizes.focusPopoverShadowBlur,
                  offset: Offset(0, AppSizes.focusPopoverShadowOffset),
                ),
              ],
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSizes.focusPopoverPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Focus session',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.focusSessionTitle.copyWith(
                      color: colors.green,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space16),
                  Semantics(
                    liveRegion: true,
                    label:
                        'Focus timer, ${describeFocusDuration(controller.accessibleRemaining)} remaining.',
                    child: ExcludeSemantics(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          formatFocusDuration(controller.remaining),
                          maxLines: 1,
                          style: AppTextStyles.focusSessionTimer.copyWith(
                            color: colors.green,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space24),
                  AppPressable(
                    semanticLabel: isPaused
                        ? 'Resume focus session'
                        : 'Pause focus session',
                    onTap: onPauseResume,
                    minimumHeight: AppSizes.focusSessionButtonHeight,
                    child: Container(
                      height: AppSizes.focusSessionButtonHeight,
                      decoration: BoxDecoration(
                        color: colors.green,
                        borderRadius: AppRadii.focusSessionAction,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        isPaused ? 'Resume' : 'Pause',
                        style: AppTextStyles.focusSessionButton.copyWith(
                          color: colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space12),
                  AppPressable(
                    semanticLabel: 'End session',
                    onTap: onEnd,
                    minimumHeight: AppSizes.focusSessionButtonHeight,
                    child: Container(
                      height: AppSizes.focusSessionButtonHeight,
                      decoration: BoxDecoration(
                        borderRadius: AppRadii.focusSessionAction,
                        border: Border.all(
                          color: colors.error.withValues(
                            alpha: AppOpacity.focusSessionEndBorder,
                          ),
                          width: AppSizes.focusPopoverBorderWidth,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'End session',
                        style: AppTextStyles.focusSessionButton.copyWith(
                          color: colors.error,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
