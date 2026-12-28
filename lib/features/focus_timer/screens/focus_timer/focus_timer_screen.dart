import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:vide/features/focus_timer/focus_timer_stats_providers.dart';
import 'package:vide/features/focus_timer/focus_timer_stats_repository.dart';
import 'package:vide/features/focus_timer/focus_timer_weather_provider.dart';
import 'package:vide/features/focus_timer/screens/focus_timer/widgets/focus_timer_ring.dart';
import 'package:vide/providers/focus_timer_controller.dart';
import 'package:vide/theme.dart';
import 'package:vide/widgets/app_draggable_sheet.dart';
import 'package:vide/widgets/app_icon.dart';
import 'package:vide/widgets/app_pressable.dart';
import 'package:vide/widgets/app_shell.dart';
import 'package:vide/widgets/dashboard_header.dart';
import 'package:vide/widgets/focus_timer_control_card.dart';
import 'package:vide/widgets/focus_timer_popover.dart';

class FocusTimerScreen extends ConsumerWidget {
  const FocusTimerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = FocusTimerScope.of(context);
    final weather = ref.watch(focusTimerWeatherProvider);
    final stats = ref.watch(focusTimerStatsProvider);

    return Scaffold(
      backgroundColor: AppColors.of(context).background,
      body: Column(
        children: [
          DashboardHeader(
            title: 'Focus Timer',
            subtitle:
                '${weather.temperature} ${weather.location} · '
                '${_formatToday(DateTime.now())}',
            onMenuTap: () => AppShell.openDrawer(context),
            trailing: _FocusTimerAddButton(
              onTap: () => unawaited(_openSessionControls(context, controller)),
            ),
          ),
          Expanded(
            child: SafeArea(
              top: false,
              child: AnimatedBuilder(
                animation: controller,
                builder: (context, _) =>
                    _buildScrollableContent(context, controller, stats, ref),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScrollableContent(
    BuildContext context,
    FocusTimerController controller,
    AsyncValue<FocusTimerStats> stats,
    WidgetRef ref,
  ) {
    final colors = AppColors.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.space24,
        AppSpacing.space20,
        AppSpacing.space24,
        AppSpacing.space24,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSizes.focusPopoverMaxWidth,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Focus Timer',
                textAlign: TextAlign.center,
                style: AppTextStyles.focusPopoverTitle.copyWith(
                  color: colors.green,
                ),
              ),
              const SizedBox(height: AppSpacing.space8),
              Text(
                'Deep work sprints built for university mastery. Pick '
                'your sprint length and stay locked in.',
                textAlign: TextAlign.center,
                style: AppTextStyles.focusPopoverDescription.copyWith(
                  color: colors.gray,
                ),
              ),
              const SizedBox(height: AppSpacing.space20),
              _FocusSessionCard(controller: controller),
              const SizedBox(height: AppSpacing.space20),
              _FocusPresets(controller: controller),
              const SizedBox(height: AppSpacing.space16),
              _FocusMinuteStepper(controller: controller),
              const SizedBox(height: AppSpacing.space16),
              _FocusTimerActions(controller: controller),
              const SizedBox(height: AppSpacing.space24),
              stats.when(
                data: (value) => _FocusStatsCards(stats: value),
                error: (error, stackTrace) => _FocusStatsError(
                  onRetry: () => ref.invalidate(focusTimerStatsProvider),
                ),
                loading: () => const _FocusStatsCards(stats: FocusTimerStats()),
              ),
              const SizedBox(height: AppSpacing.space20),
              const _FocusTechniqueTip(),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _openSessionControls(
  BuildContext context,
  FocusTimerController controller,
) async {
  final isInactive =
      controller.state == FocusTimerState.idle ||
      controller.state == FocusTimerState.finished;
  final colors = AppColors.of(context);
  await showAppSheet<void>(
    context: context,
    header: Text(
      'Focus session',
      style: AppTextStyles.attachSheetTitle.copyWith(color: colors.ink),
    ),
    bodyBuilder: (sheetContext, _) {
      if (isInactive) {
        return FocusTimerPopover(
          controller: controller,
          onStart: () {
            unawaited(controller.start());
            Navigator.of(sheetContext).pop();
          },
        );
      }

      return FocusTimerControlCard(
        controller: controller,
        onPauseResume: () {
          if (controller.state == FocusTimerState.running) {
            unawaited(controller.pause());
          } else {
            unawaited(controller.resume());
          }
          Navigator.of(sheetContext).pop();
        },
        onEnd: () {
          unawaited(controller.endSession());
          Navigator.of(sheetContext).pop();
        },
      );
    },
  );
}

class _FocusTimerAddButton extends StatelessWidget {
  const _FocusTimerAddButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return AppPressable(
      semanticLabel: 'Focus session controls',
      minimumWidth: AppSizes.buttonMinTapTarget,
      minimumHeight: AppSizes.buttonMinTapTarget,
      onTap: onTap,
      child: Container(
        width: AppSizes.buttonMinTapTarget,
        height: AppSizes.buttonMinTapTarget,
        decoration: BoxDecoration(
          color: colors.green,
          borderRadius: AppRadii.pill,
        ),
        alignment: Alignment.center,
        child: AppIcon(
          AppIcons.plus,
          size: AppSizes.iconAction,
          color: colors.card,
        ),
      ),
    );
  }
}

class _FocusSessionCard extends StatelessWidget {
  const _FocusSessionCard({required this.controller});

  final FocusTimerController controller;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final state = controller.state;
    final isRunning = state == FocusTimerState.running;
    final isPaused = state == FocusTimerState.paused;
    final isCompleted = state == FocusTimerState.finished;
    final status = switch (state) {
      FocusTimerState.idle => 'Ready to Study',
      FocusTimerState.running => 'Focusing',
      FocusTimerState.paused => 'Paused',
      FocusTimerState.finished => 'Completed',
    };
    final statusFill = isRunning
        ? colors.focusTimerRunning
        : isPaused
        ? colors.yellow
        : isCompleted
        ? colors.green
        : colors.hover;
    final statusText = isRunning
        ? colors.onFocusTimerRunning
        : isPaused
        ? colors.onYellow
        : isCompleted
        ? colors.card
        : colors.green;
    final selectedDuration = Duration(minutes: controller.selectedMinutes);
    final remaining = state == FocusTimerState.idle
        ? selectedDuration
        : controller.remaining;
    final progress = isCompleted
        ? 1.0
        : (isRunning || isPaused)
        ? 1 -
              controller.remaining.inMicroseconds /
                  selectedDuration.inMicroseconds
        : 0.0;
    final ringColor = isPaused ? colors.yellow : colors.focusTimerRunning;

    return Container(
      padding: const EdgeInsets.all(AppSizes.focusPopoverPadding),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: AppRadii.focusSessionCard,
        border: Border.all(
          color: colors.line,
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
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.space12,
              vertical: AppSpacing.space6,
            ),
            decoration: BoxDecoration(
              color: statusFill,
              borderRadius: AppRadii.pill,
            ),
            child: Text(
              status,
              style: AppTextStyles.focusPopoverPreset.copyWith(
                color: statusText,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.space16),
          FocusTimerRing(
            progress: progress.clamp(0.0, 1.0).toDouble(),
            color: ringColor,
            isGlowing: isRunning,
            timeLabel: formatFocusDuration(remaining),
            sessionLabel: '${controller.selectedMinutes} MIN SESSION',
          ),
        ],
      ),
    );
  }
}

class _FocusPresets extends StatelessWidget {
  const _FocusPresets({required this.controller});

  final FocusTimerController controller;

  static const _presets = [
    (minutes: 15, label: 'Quick sprint'),
    (minutes: 25, label: 'Pomodoro'),
    (minutes: 45, label: 'Standard lecture'),
    (minutes: 60, label: 'Deep dive'),
  ];

  @override
  Widget build(BuildContext context) {
    final enabled =
        controller.state == FocusTimerState.idle ||
        controller.state == FocusTimerState.finished;
    return Column(
      children: [
        for (var row = 0; row < 2; row++) ...[
          if (row > 0) const SizedBox(height: AppSizes.focusPopoverPresetGap),
          Row(
            children: [
              for (var column = 0; column < 2; column++) ...[
                if (column > 0)
                  const SizedBox(width: AppSizes.focusPopoverPresetGap),
                Expanded(
                  child: _FocusPresetButton(
                    minutes: _presets[row * 2 + column].minutes,
                    label: _presets[row * 2 + column].label,
                    selected:
                        controller.selectedMinutes ==
                        _presets[row * 2 + column].minutes,
                    enabled: enabled,
                    onTap: () => unawaited(
                      controller.selectExactMinutes(
                        _presets[row * 2 + column].minutes,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

class _FocusPresetButton extends StatelessWidget {
  const _FocusPresetButton({
    required this.minutes,
    required this.label,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final int minutes;
  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return AppPressable(
      key: ValueKey('focus-preset-$minutes'),
      semanticLabel: '$minutes minute $label preset',
      minimumWidth: 0,
      minimumHeight: AppSizes.focusPopoverPresetHeight,
      onTap: enabled ? onTap : null,
      child: Container(
        height: AppSizes.focusPopoverPresetHeight,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space8),
        decoration: BoxDecoration(
          color: selected ? colors.hover : colors.card,
          borderRadius: AppRadii.focusPreset,
          border: Border.all(
            color: selected ? colors.green : colors.line,
            width: AppSizes.focusPopoverBorderWidth,
          ),
        ),
        child: Row(
          children: [
            Text(
              '$minutes',
              style: AppTextStyles.focusPopoverPreset.copyWith(
                color: selected ? colors.green : colors.ink,
              ),
            ),
            const SizedBox(width: AppSpacing.space6),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.focusPopoverPreset.copyWith(
                  color: colors.gray,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FocusMinuteStepper extends StatelessWidget {
  const _FocusMinuteStepper({required this.controller});

  final FocusTimerController controller;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final enabled =
        controller.state == FocusTimerState.idle ||
        controller.state == FocusTimerState.finished;
    final canDecrease =
        enabled &&
        controller.selectedMinutes > FocusTimerController.sliderMinimumMinutes;
    final canIncrease =
        enabled &&
        controller.selectedMinutes < FocusTimerController.sliderMaximumMinutes;

    return Row(
      children: [
        _StepperButton(
          icon: AppIcons.minus,
          semanticLabel: 'Decrease focus duration',
          enabled: canDecrease,
          onTap: () => unawaited(
            controller.selectMinutes(
              controller.selectedMinutes - FocusTimerController.minuteStep,
            ),
          ),
        ),
        const SizedBox(width: AppSizes.focusPopoverStepperGap),
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '${controller.selectedMinutes} minutes',
              maxLines: 1,
              style: AppTextStyles.focusPopoverStepperValue.copyWith(
                color: colors.green,
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSizes.focusPopoverStepperGap),
        _StepperButton(
          icon: AppIcons.plus,
          semanticLabel: 'Increase focus duration',
          enabled: canIncrease,
          onTap: () => unawaited(
            controller.selectMinutes(
              controller.selectedMinutes + FocusTimerController.minuteStep,
            ),
          ),
        ),
      ],
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({
    required this.icon,
    required this.semanticLabel,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final String semanticLabel;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return AppPressable(
      semanticLabel: semanticLabel,
      minimumWidth: AppSizes.focusPopoverStepperButtonSize,
      minimumHeight: AppSizes.focusPopoverStepperButtonSize,
      onTap: enabled ? onTap : null,
      child: Container(
        width: AppSizes.focusPopoverStepperButtonSize,
        height: AppSizes.focusPopoverStepperButtonSize,
        decoration: BoxDecoration(
          color: colors.card,
          borderRadius: AppRadii.focusStepper,
          border: Border.all(
            color: colors.line,
            width: AppSizes.focusPopoverBorderWidth,
          ),
        ),
        alignment: Alignment.center,
        child: AppIcon(
          icon,
          size: AppSizes.iconAction,
          color: enabled ? colors.green : colors.gray,
        ),
      ),
    );
  }
}

class _FocusTimerActions extends StatelessWidget {
  const _FocusTimerActions({required this.controller});

  final FocusTimerController controller;

  @override
  Widget build(BuildContext context) {
    final active =
        controller.state == FocusTimerState.running ||
        controller.state == FocusTimerState.paused;
    if (!active) {
      return _TimerActionButton(
        label: 'Start Focus',
        semanticLabel: 'Start focus session',
        primary: true,
        onTap: () => unawaited(controller.start()),
      );
    }

    final isPaused = controller.state == FocusTimerState.paused;
    return Row(
      children: [
        Expanded(
          child: _TimerActionButton(
            label: isPaused ? 'Resume' : 'Pause',
            semanticLabel: isPaused
                ? 'Resume focus session'
                : 'Pause focus session',
            primary: true,
            onTap: () =>
                unawaited(isPaused ? controller.resume() : controller.pause()),
          ),
        ),
        const SizedBox(width: AppSpacing.space12),
        Expanded(
          child: _TimerActionButton(
            label: 'Reset',
            semanticLabel: 'Reset focus session',
            primary: false,
            onTap: () => unawaited(controller.endSession()),
          ),
        ),
      ],
    );
  }
}

class _TimerActionButton extends StatelessWidget {
  const _TimerActionButton({
    required this.label,
    required this.semanticLabel,
    required this.primary,
    required this.onTap,
  });

  final String label;
  final String semanticLabel;
  final bool primary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return AppPressable(
      semanticLabel: semanticLabel,
      minimumWidth: 0,
      minimumHeight: AppSizes.focusPopoverStartButtonHeight,
      onTap: onTap,
      child: Container(
        height: AppSizes.focusPopoverStartButtonHeight,
        decoration: BoxDecoration(
          color: primary ? colors.yellow : colors.card,
          borderRadius: AppRadii.focusAction,
          border: primary
              ? null
              : Border.all(
                  color: colors.line,
                  width: AppSizes.focusPopoverBorderWidth,
                ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: AppTextStyles.focusPopoverAction.copyWith(
            color: primary ? colors.onYellow : colors.green,
          ),
        ),
      ),
    );
  }
}

class _FocusStatsCards extends StatelessWidget {
  const _FocusStatsCards({required this.stats});

  final FocusTimerStats stats;

  @override
  Widget build(BuildContext context) {
    final spacing = AppSpacing.space8;
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = (constraints.maxWidth - spacing * 2) / 3;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            _FocusStatCard(
              width: cardWidth,
              label: 'Total Time Studied',
              value: _formatStudyTime(stats.totalMinutesStudied),
            ),
            _FocusStatCard(
              width: cardWidth,
              label: 'Completed Sprints',
              value: '${stats.completedSprints}',
            ),
            _FocusStatCard(
              width: cardWidth,
              label: 'Study Points',
              value: '${stats.studyPoints}',
            ),
          ],
        );
      },
    );
  }
}

class _FocusStatCard extends StatelessWidget {
  const _FocusStatCard({
    required this.width,
    required this.label,
    required this.value,
  });

  final double width;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Container(
      width: width,
      padding: const EdgeInsets.all(AppSpacing.space8),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: AppRadii.focusPreset,
        border: Border.all(
          color: colors.line,
          width: AppSizes.focusPopoverBorderWidth,
        ),
      ),
      child: Column(
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.focusSessionTitle.copyWith(
              color: colors.green,
            ),
          ),
          const SizedBox(height: AppSpacing.space4),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.uiCaption.copyWith(color: colors.gray),
          ),
        ],
      ),
    );
  }
}

class _FocusStatsError extends StatelessWidget {
  const _FocusStatsError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Column(
      children: [
        Text(
          'Study stats could not be loaded.',
          textAlign: TextAlign.center,
          style: AppTextStyles.uiCaption.copyWith(color: colors.gray),
        ),
        AppPressable(
          semanticLabel: 'Retry loading study stats',
          minimumWidth: AppSizes.buttonMinTapTarget,
          minimumHeight: AppSizes.buttonMinTapTarget,
          onTap: onRetry,
          child: Text(
            'Try again',
            style: AppTextStyles.focusSessionButton.copyWith(
              color: colors.green,
            ),
          ),
        ),
      ],
    );
  }
}

class _FocusTechniqueTip extends StatelessWidget {
  const _FocusTechniqueTip();

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.space16),
      decoration: BoxDecoration(
        color: colors.hover,
        borderRadius: AppRadii.focusSessionCard,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppIcon(
            AppIcons.lightbulb,
            size: AppSizes.iconAction,
            color: colors.green,
          ),
          const SizedBox(width: AppSpacing.space10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Study technique',
                  style: AppTextStyles.focusPopoverPreset.copyWith(
                    color: colors.green,
                  ),
                ),
                const SizedBox(height: AppSpacing.space4),
                Text(
                  'Interleaving: mix related exam topics rather than spending '
                  '4 hours on a single formula.',
                  style: AppTextStyles.uiBody.copyWith(color: colors.ink),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _formatStudyTime(int totalMinutes) {
  final hours = totalMinutes ~/ Duration.minutesPerHour;
  final minutes = totalMinutes % Duration.minutesPerHour;
  if (hours == 0) return '${minutes}m';
  if (minutes == 0) return '${hours}h';
  return '${hours}h ${minutes}m';
}

String _formatToday(DateTime date) {
  const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${weekdays[date.weekday - 1]}, ${date.day} '
      '${months[date.month - 1]} ${date.year}';
}
