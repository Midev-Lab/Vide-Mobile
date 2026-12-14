import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:vide/theme.dart';
import 'package:vide/widgets/app_icon.dart';
import 'package:vide/widgets/app_pressable.dart';
import 'package:vide/providers/focus_timer_controller.dart';
import 'package:vide/widgets/focus_timer_control_card.dart';
import 'package:vide/widgets/focus_timer_popover.dart';

class FocusTimerHeaderControl extends StatefulWidget {
  const FocusTimerHeaderControl({super.key});

  @override
  State<FocusTimerHeaderControl> createState() =>
      _FocusTimerHeaderControlState();
}

class _FocusTimerHeaderControlState extends State<FocusTimerHeaderControl>
    with TickerProviderStateMixin {
  final _anchorKey = GlobalKey();
  late final AnimationController _popoverController;
  late final AnimationController _pulseController;
  late final CurvedAnimation _popoverFade;
  late final Animation<double> _popoverScale;
  FocusTimerController? _focusTimerController;
  OverlayEntry? _popoverEntry;

  @override
  void initState() {
    super.initState();
    _popoverController = AnimationController(
      vsync: this,
      duration: AppMotion.focusPopoverOpenDuration,
    );
    _pulseController = AnimationController(
      vsync: this,
      duration: AppMotion.focusTimerTickInterval,
    );
    _popoverFade = CurvedAnimation(
      parent: _popoverController,
      curve: Curves.easeOutCubic,
    );
    _popoverScale = Tween<double>(
      begin: AppMotion.focusPopoverStartScale,
      end: AppMotion.buttonRestScale,
    ).animate(_popoverFade);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final controller = FocusTimerScope.of(context);
    if (identical(controller, _focusTimerController)) return;
    _focusTimerController?.removeListener(_handleTimerChanged);
    _focusTimerController = controller;
    controller.addListener(_handleTimerChanged);
    _updatePulse(controller.state);
  }

  void _handleTimerChanged() {
    final state = _focusTimerController?.state;
    if (state == FocusTimerState.finished) {
      _dismissPopover();
    }
    if (state != null) _updatePulse(state);
  }

  void _updatePulse(FocusTimerState state) {
    if (state == FocusTimerState.running) {
      if (!_pulseController.isAnimating) _pulseController.repeat(reverse: true);
    } else if (_pulseController.isAnimating) {
      _pulseController
        ..stop()
        ..value = 0;
    }
  }

  void _togglePopover() {
    if (_popoverEntry == null) {
      _showPopover();
    } else {
      _dismissPopover();
    }
  }

  void _handleTap() {
    unawaited(HapticFeedback.lightImpact());
    _togglePopover();
  }

  void _showPopover() {
    final renderObject = _anchorKey.currentContext?.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) {
      throw StateError('Focus timer anchor is not available.');
    }

    final controller = _focusTimerController!;
    final isIdle =
        controller.state == FocusTimerState.idle ||
        controller.state == FocusTimerState.finished;
    final visualHeight = isIdle
        ? AppSizes.focusTimerButtonSize
        : AppSizes.focusTimerPillHeight;
    final anchorTop = renderObject.localToGlobal(Offset.zero).dy;
    final anchorBottom =
        anchorTop +
        (renderObject.size.height - visualHeight) / 2 +
        visualHeight;
    final screenSize = MediaQuery.sizeOf(context);
    final horizontalMargin = isIdle
        ? AppSizes.focusPopoverHorizontalMargin
        : AppSizes.focusSessionCardSideMargin;
    final width = math
        .min(
          screenSize.width - horizontalMargin * 2,
          AppSizes.focusPopoverMaxWidth,
        )
        .toDouble();
    final top = anchorBottom + AppSizes.focusPopoverAnchorGap;
    final maxHeight = math
        .max(0, screenSize.height - top - AppSizes.focusPopoverBottomMargin)
        .toDouble();
    final entry = OverlayEntry(
      builder: (_) {
        return Positioned.fill(
          child: Stack(
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _dismissPopover,
                child: const SizedBox.expand(),
              ),
              Positioned(
                top: top,
                left: isIdle ? null : (screenSize.width - width) / 2,
                right: isIdle ? horizontalMargin : null,
                child: FadeTransition(
                  opacity: _popoverFade,
                  child: ScaleTransition(
                    scale: _popoverScale,
                    alignment: Alignment.topRight,
                    child: SizedBox(
                      width: width,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxHeight: maxHeight),
                        child: isIdle
                            ? FocusTimerPopover(
                                controller: controller,
                                onStart: () {
                                  unawaited(controller.start());
                                  _dismissPopover();
                                },
                              )
                            : FocusTimerControlCard(
                                controller: controller,
                                onPauseResume: () {
                                  if (controller.state ==
                                      FocusTimerState.running) {
                                    unawaited(controller.pause());
                                  } else {
                                    unawaited(controller.resume());
                                  }
                                  _dismissPopover();
                                },
                                onEnd: _confirmEndSession,
                              ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );

    _popoverEntry = entry;
    Overlay.of(context, rootOverlay: true).insert(entry);
    _popoverController.forward(from: 0);
  }

  void _dismissPopover() {
    final entry = _popoverEntry;
    if (entry == null) return;
    _popoverEntry = null;
    _popoverController.stop();
    entry.remove();
    entry.dispose();
  }

  Widget _timerContents(BuildContext context, FocusTimerController controller) {
    final colors = AppColors.of(context);
    final isIdle =
        controller.state == FocusTimerState.idle ||
        controller.state == FocusTimerState.finished;

    if (isIdle) {
      return SizedBox(
        key: const ValueKey(FocusTimerState.idle),
        width: AppSizes.buttonMinTapTarget,
        height: AppSizes.buttonMinTapTarget,
        child: Center(
          child: Container(
            width: AppSizes.focusTimerButtonSize,
            height: AppSizes.focusTimerButtonSize,
            decoration: BoxDecoration(
              color: colors.card,
              shape: BoxShape.circle,
              border: Border.all(color: colors.line),
            ),
            alignment: Alignment.center,
            child: AppIcon(
              AppIcons.timer,
              size: AppSizes.navIcon,
              color: colors.green,
            ),
          ),
        ),
      );
    }

    final isPaused = controller.state == FocusTimerState.paused;
    final fill = isPaused ? colors.yellow : colors.focusTimerRunning;
    final foreground = isPaused ? colors.onYellow : colors.onFocusTimerRunning;

    return SizedBox(
      key: ValueKey(controller.state),
      height: AppSizes.buttonMinTapTarget,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSizes.focusTimerPillMaxWidth,
          ),
          child: Container(
            height: AppSizes.focusTimerPillHeight,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.focusTimerPillHorizontalPadding,
            ),
            decoration: BoxDecoration(
              color: fill,
              borderRadius: AppRadii.focusTimerPill,
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isPaused)
                    AppIcon(
                      AppIcons.pause,
                      size: AppSizes.focusTimerPillIconSize,
                      color: foreground,
                    )
                  else
                    AnimatedBuilder(
                      animation: _pulseController,
                      builder: (context, child) => Opacity(
                        opacity: Tween<double>(
                          begin: AppOpacity.secondary,
                          end: AppOpacity.opaque,
                        ).evaluate(_pulseController),
                        child: Transform.scale(
                          scale: Tween<double>(
                            begin: AppMotion.focusPopoverStartScale,
                            end: AppMotion.buttonRestScale,
                          ).evaluate(_pulseController),
                          child: child,
                        ),
                      ),
                      child: Container(
                        key: const ValueKey('focus-timer-running-dot'),
                        width: AppSizes.iconSmall,
                        height: AppSizes.iconSmall,
                        decoration: BoxDecoration(
                          color: colors.onFocusTimerRunning,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  const SizedBox(width: AppSpacing.focusTimerPillIconGap),
                  Text(
                    formatFocusDuration(controller.remaining),
                    maxLines: 1,
                    style: AppTextStyles.focusTimerPill.copyWith(
                      color: foreground,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = _focusTimerController!;

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final idle =
            controller.state == FocusTimerState.idle ||
            controller.state == FocusTimerState.finished;
        return Semantics(
          button: true,
          liveRegion: true,
          label: controller.semanticLabel,
          onTap: _handleTap,
          onLongPress: idle ? null : _confirmEndSession,
          child: ExcludeSemantics(
            child: GestureDetector(
              key: _anchorKey,
              behavior: HitTestBehavior.opaque,
              onTap: _handleTap,
              onLongPress: idle ? null : _confirmEndSession,
              child: AnimatedSwitcher(
                duration: AppMotion.focusTimerSwitcherDuration,
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(scale: animation, child: child),
                ),
                child: _timerContents(context, controller),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmEndSession() async {
    _dismissPopover();
    final colors = AppColors.of(context);
    final shouldEnd = await showDialog<bool>(
      context: context,
      barrierColor: colors.scrim,
      builder: (dialogContext) => Dialog(
        backgroundColor: colors.card,
        insetPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space24,
          vertical: AppSpacing.space24,
        ),
        shape: RoundedRectangleBorder(borderRadius: AppRadii.focusSessionCard),
        child: SizedBox(
          width: math.min(
            MediaQuery.sizeOf(dialogContext).width - AppSpacing.space24 * 2,
            AppSizes.focusDialogMaxWidth,
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.space24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'End this focus session?',
                  style: AppTextStyles.focusSessionTitle.copyWith(
                    color: colors.green,
                  ),
                ),
                const SizedBox(height: AppSpacing.space8),
                Text(
                  'Your timer will stop.',
                  style: AppTextStyles.focusSessionDialogBody.copyWith(
                    color: colors.ink.withValues(alpha: AppOpacity.subtle),
                  ),
                ),
                const SizedBox(height: AppSpacing.space24),
                Row(
                  children: [
                    Expanded(
                      child: AppPressable(
                        semanticLabel: 'Cancel ending focus session',
                        onTap: () => Navigator.of(dialogContext).pop(false),
                        minimumHeight: AppSizes.focusSessionButtonHeight,
                        child: Container(
                          height: AppSizes.focusSessionButtonHeight,
                          decoration: BoxDecoration(
                            borderRadius: AppRadii.focusSessionAction,
                            border: Border.all(
                              color: colors.line,
                              width: AppSizes.focusPopoverBorderWidth,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'Cancel',
                            style: AppTextStyles.focusSessionButton.copyWith(
                              color: colors.green,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space12),
                    Expanded(
                      child: AppPressable(
                        semanticLabel: 'End focus session',
                        onTap: () => Navigator.of(dialogContext).pop(true),
                        minimumHeight: AppSizes.focusSessionButtonHeight,
                        child: Container(
                          height: AppSizes.focusSessionButtonHeight,
                          decoration: BoxDecoration(
                            color: colors.error,
                            borderRadius: AppRadii.focusSessionAction,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'End',
                            style: AppTextStyles.focusSessionButton.copyWith(
                              color: colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (!mounted || shouldEnd != true) return;
    await _focusTimerController!.endSession();
    _dismissPopover();
  }

  @override
  void dispose() {
    _focusTimerController?.removeListener(_handleTimerChanged);
    final entry = _popoverEntry;
    if (entry != null) {
      entry.remove();
      entry.dispose();
    }
    _popoverFade.dispose();
    _popoverController.dispose();
    _pulseController.dispose();
    super.dispose();
  }
}
