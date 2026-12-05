import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_pressable.dart';
import '../state/focus_timer_controller.dart';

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
            padding: const EdgeInsets.all(AppSpacing.space16),
            decoration: BoxDecoration(
              color: colors.card,
              borderRadius: AppRadii.focusPopover,
              border: Border.all(
                color: colors.green.withValues(
                  alpha: AppOpacity.focusPopoverBorder,
                ),
                width: AppSizes.focusPopoverBorderWidth,
              ),
              boxShadow: [
                BoxShadow(
                  color: colors.green.withValues(
                    alpha: AppOpacity.focusPopoverShadow,
                  ),
                  blurRadius: AppSizes.focusPopoverShadowBlur,
                  offset: Offset(0, AppSizes.focusPopoverShadowOffset),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Focus session',
                  style: AppTextStyles.focusPopoverTitle.copyWith(
                    color: colors.green,
                  ),
                ),
                const SizedBox(height: AppSpacing.space8),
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
                        style: AppTextStyles.focusPopoverTimerValue.copyWith(
                          color: colors.green,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.space12),
                AppButton(
                  label: isPaused ? 'Resume' : 'Pause',
                  onPressed: onPauseResume,
                ),
                const SizedBox(height: AppSpacing.space8),
                AppPressable(
                  semanticLabel: 'End session',
                  onTap: onEnd,
                  minimumHeight: AppSizes.buttonMinTapTarget,
                  child: Container(
                    height: AppSizes.buttonHeight,
                    decoration: BoxDecoration(
                      borderRadius: AppRadii.focusAction,
                      border: Border.all(color: colors.error),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'End session',
                      style: AppTextStyles.button.copyWith(color: colors.error),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
