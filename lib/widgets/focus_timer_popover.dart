import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:vide/theme.dart';
import 'package:vide/widgets/app_pressable.dart';
import 'package:vide/providers/focus_timer_controller.dart';

class FocusTimerPopover extends StatefulWidget {
  const FocusTimerPopover({
    super.key,
    required this.controller,
    required this.onStart,
  });

  final FocusTimerController controller;
  final VoidCallback onStart;

  @override
  State<FocusTimerPopover> createState() => _FocusTimerPopoverState();
}

class _FocusTimerPopoverState extends State<FocusTimerPopover> {
  final _minutesController = TextEditingController();
  bool _isEditing = false;
  bool _hasInputError = false;

  int get _snappedSliderValue {
    final selected = widget.controller.selectedMinutes
        .clamp(
          FocusTimerController.sliderMinimumMinutes,
          FocusTimerController.sliderMaximumMinutes,
        )
        .toInt();
    final offset = selected - FocusTimerController.sliderMinimumMinutes;
    return FocusTimerController.sliderMinimumMinutes +
        ((offset / FocusTimerController.minuteStep).round() *
            FocusTimerController.minuteStep);
  }

  String _durationLabel(int minutes) {
    if (minutes <= 15) return 'Quick sprint';
    if (minutes <= 45) return 'Locked in';
    if (minutes <= 90) return 'Monk mode';
    return "Ok you're cooked, but respect";
  }

  bool _submitMinutes() {
    final minutes = int.tryParse(_minutesController.text);
    if (minutes == null ||
        minutes < FocusTimerController.minimumMinutes ||
        minutes > FocusTimerController.maximumMinutes) {
      setState(() => _hasInputError = true);
      return false;
    }

    unawaited(widget.controller.selectExactMinutes(minutes));
    setState(() {
      _isEditing = false;
      _hasInputError = false;
    });
    FocusScope.of(context).unfocus();
    return true;
  }

  void _selectSliderMinutes(int minutes) {
    final selected = minutes
        .clamp(
          FocusTimerController.sliderMinimumMinutes,
          FocusTimerController.sliderMaximumMinutes,
        )
        .toInt();
    if (selected != _snappedSliderValue) {
      unawaited(HapticFeedback.lightImpact());
    }
    if (selected != widget.controller.selectedMinutes) {
      unawaited(widget.controller.selectMinutes(selected));
    }
  }

  void _start() {
    if (_isEditing && !_submitMinutes()) return;
    widget.onStart();
  }

  void _handleSliderPosition(double x, double width) {
    final trackStart = AppSpacing.space8;
    final trackWidth = width - trackStart * 2;
    if (trackWidth <= 0) return;

    final fraction = ((x - trackStart) / trackWidth).clamp(0.0, 1.0).toDouble();
    final range =
        FocusTimerController.sliderMaximumMinutes -
        FocusTimerController.sliderMinimumMinutes;
    final stepIndex = (fraction * range / FocusTimerController.minuteStep)
        .round();
    final minutes =
        FocusTimerController.sliderMinimumMinutes +
        stepIndex * FocusTimerController.minuteStep;

    _selectSliderMinutes(minutes);
  }

  Widget _buildDurationValue(AppColors colors) {
    if (_isEditing) {
      return SizedBox(
        width: AppSizes.focusTimerPillMaxWidth,
        height: AppSizes.focusPopoverStepperButtonSize,
        child: TextField(
          controller: _minutesController,
          autofocus: true,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          textAlign: TextAlign.center,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onSubmitted: (_) => _submitMinutes(),
          style: AppTextStyles.focusPopoverStepperValue.copyWith(
            color: colors.green,
          ),
          decoration: const InputDecoration(
            border: InputBorder.none,
            contentPadding: EdgeInsets.zero,
            isCollapsed: true,
          ),
        ),
      );
    }

    return AppPressable(
      semanticLabel: 'Edit focus duration',
      minimumWidth: 0,
      minimumHeight: AppSizes.focusPopoverStepperButtonSize,
      onTap: () {
        _minutesController.text = '${widget.controller.selectedMinutes}';
        setState(() {
          _isEditing = true;
          _hasInputError = false;
        });
      },
      child: Center(
        child: Text(
          '${widget.controller.selectedMinutes} min',
          maxLines: 1,
          style: AppTextStyles.focusPopoverStepperValue.copyWith(
            color: colors.green,
          ),
        ),
      ),
    );
  }

  Widget _buildSlider(AppColors colors) {
    final selected = _snappedSliderValue;

    return Semantics(
      slider: true,
      label: 'Focus session length',
      value: '${widget.controller.selectedMinutes} minutes',
      increasedValue:
          '${(selected + FocusTimerController.minuteStep).clamp(FocusTimerController.sliderMinimumMinutes, FocusTimerController.sliderMaximumMinutes)} minutes',
      decreasedValue:
          '${(selected - FocusTimerController.minuteStep).clamp(FocusTimerController.sliderMinimumMinutes, FocusTimerController.sliderMaximumMinutes)} minutes',
      onIncrease: () =>
          _selectSliderMinutes(selected + FocusTimerController.minuteStep),
      onDecrease: () =>
          _selectSliderMinutes(selected - FocusTimerController.minuteStep),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SizedBox(
            height: AppSizes.focusPopoverStepperButtonSize,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (details) => _handleSliderPosition(
                details.localPosition.dx,
                constraints.maxWidth,
              ),
              onHorizontalDragStart: (details) => _handleSliderPosition(
                details.localPosition.dx,
                constraints.maxWidth,
              ),
              onHorizontalDragUpdate: (details) => _handleSliderPosition(
                details.localPosition.dx,
                constraints.maxWidth,
              ),
              child: CustomPaint(
                painter: _FocusDurationSliderPainter(
                  selectedMinutes: selected,
                  colors: colors,
                ),
                child: const SizedBox.expand(),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _idleContent(BuildContext context) {
    final colors = AppColors.of(context);
    final durationLabel = _hasInputError
        ? 'Enter a value from 1 to 180 minutes'
        : _durationLabel(widget.controller.selectedMinutes);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Focus session',
          style: AppTextStyles.focusPopoverTitle.copyWith(color: colors.green),
        ),
        const SizedBox(height: AppSpacing.space8),
        Text(
          'Pick a length and start. The timer stays in the top bar while you study.',
          style: AppTextStyles.focusPopoverDescription.copyWith(
            color: colors.gray,
          ),
        ),
        const SizedBox(height: AppSpacing.space20),
        Center(child: _buildDurationValue(colors)),
        const SizedBox(height: AppSpacing.space4),
        Center(
          child: Text(
            durationLabel,
            textAlign: TextAlign.center,
            style: AppTextStyles.uiCaption.copyWith(
              color: _hasInputError ? colors.error : colors.gray,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.space8),
        _buildSlider(colors),
        const SizedBox(height: AppSpacing.space20),
        AppPressable(
          semanticLabel: 'Start focus session',
          onTap: _start,
          minimumHeight: AppSizes.buttonMinTapTarget,
          child: Container(
            height: AppSizes.focusPopoverStartButtonHeight,
            decoration: BoxDecoration(
              color: colors.yellow,
              borderRadius: AppRadii.focusAction,
            ),
            alignment: Alignment.center,
            child: Text(
              'Start focus',
              style: AppTextStyles.focusPopoverAction.copyWith(
                color: colors.onYellow,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final colors = AppColors.of(context);
        return Material(
          type: MaterialType.transparency,
          child: DefaultTextStyle(
            style: AppTextStyles.uiBody.copyWith(color: colors.green),
            child: Container(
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
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSizes.focusPopoverPadding),
                child: _idleContent(context),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _minutesController.dispose();
    super.dispose();
  }
}

class _FocusDurationSliderPainter extends CustomPainter {
  const _FocusDurationSliderPainter({
    required this.selectedMinutes,
    required this.colors,
  });

  final int selectedMinutes;
  final AppColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final startX = AppSpacing.space8;
    final endX = size.width - AppSpacing.space8;
    final width = endX - startX;
    final centerY = size.height / 2;
    final range =
        FocusTimerController.sliderMaximumMinutes -
        FocusTimerController.sliderMinimumMinutes;
    final selectedOffset =
        (selectedMinutes - FocusTimerController.sliderMinimumMinutes) / range;
    final selectedX = startX + width * selectedOffset;

    canvas.drawLine(
      Offset(startX, centerY),
      Offset(endX, centerY),
      Paint()
        ..color = colors.line
        ..strokeWidth = AppSizes.focusPopoverBorderWidth * 2,
    );
    canvas.drawLine(
      Offset(startX, centerY),
      Offset(selectedX, centerY),
      Paint()
        ..color = colors.green
        ..strokeWidth = AppSizes.focusPopoverBorderWidth * 2,
    );

    for (
      var minutes = FocusTimerController.sliderMinimumMinutes;
      minutes <= FocusTimerController.sliderMaximumMinutes;
      minutes += FocusTimerController.minuteStep
    ) {
      final fraction =
          (minutes - FocusTimerController.sliderMinimumMinutes) / range;
      final x = startX + width * fraction;
      final isMajorTick = minutes <= 60 && minutes % 15 == 0;
      final tickHeight = isMajorTick ? AppSpacing.space12 : AppSpacing.space5;
      canvas.drawLine(
        Offset(x, centerY - tickHeight / 2),
        Offset(x, centerY + tickHeight / 2),
        Paint()
          ..color = minutes <= selectedMinutes ? colors.green : colors.gray
          ..strokeWidth = AppSizes.focusPopoverBorderWidth,
      );
    }

    canvas.drawCircle(
      Offset(selectedX, centerY),
      AppSpacing.space6,
      Paint()..color = colors.card,
    );
    canvas.drawCircle(
      Offset(selectedX, centerY),
      AppSpacing.space6,
      Paint()
        ..color = colors.green
        ..style = PaintingStyle.stroke
        ..strokeWidth = AppSizes.focusPopoverBorderWidth * 2,
    );
  }

  @override
  bool shouldRepaint(covariant _FocusDurationSliderPainter oldDelegate) {
    return oldDelegate.selectedMinutes != selectedMinutes ||
        oldDelegate.colors != colors;
  }
}
