import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:vide/core/theme/theme.dart';
import 'package:vide/shared/widgets/app_draggable_sheet.dart';
import 'package:vide/shared/widgets/app_icon.dart';
import 'package:vide/shared/widgets/app_pressable.dart';

enum StudyMode {
  casual(
    'casual',
    'Casual',
    'Normal chat, banter & downtime',
    AppIcons.coffee,
    AppIcons.coffeeFill,
  ),
  tutor(
    'tutor',
    'Tutor',
    'Clear, step-by-step explanations with examples',
    AppIcons.chalkboardTeacher,
    AppIcons.chalkboardTeacherFill,
  ),
  socratic(
    'socratic',
    'Socratic',
    'Guides you to answers via structured hints',
    AppIcons.chatCircleDots,
    AppIcons.chatCircleDotsFill,
  ),
  quizMaster(
    'quiz_master',
    'Quiz master',
    'Drills you with MCQs & theory checks',
    AppIcons.listChecks,
    AppIcons.listChecksFill,
  ),
  examCoach(
    'exam_coach',
    'Exam coach',
    'Strict university grading & mark scheme focus',
    AppIcons.clipboardText,
    AppIcons.clipboardTextFill,
  ),
  simplify(
    'simplify',
    'Simplify',
    'Plain-language breakdown with analogies',
    AppIcons.lightbulb,
    AppIcons.lightbulbFill,
  );

  const StudyMode(
    this.id,
    this.title,
    this.description,
    this.icon,
    this.filledIcon,
  );

  final String id;
  final String title;
  final String description;
  final IconData icon;
  final IconData filledIcon;
}

StudyMode? studyModeFromTitle(String title) {
  for (final mode in StudyMode.values) {
    if (mode.title == title) return mode;
  }
  return null;
}

Future<StudyMode?> showStudyModeSheet({
  required BuildContext context,
  required String selectedMode,
}) {
  final colors = AppColors.of(context);
  return showAppSheet<StudyMode>(
    context: context,
    initialSize: 0.5,
    maxSize: 0.92,
    minSize: 0.25,
    snapSizes: const [0.5, 0.92],
    barrierColor: colors.scrim,
    header: _StudyModeHeader(onClose: () => Navigator.of(context).pop()),
    bodyOverlayBuilder: (context, controller) =>
        _StudyModeBottomFade(scrollController: controller),
    bodyBuilder: (context, controller) => StudyModeSheet(
      selectedMode: selectedMode,
      onSelected: (mode) => Navigator.of(context).pop(mode),
    ),
  );
}

class _StudyModeHeader extends StatelessWidget {
  const _StudyModeHeader({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Study Mode',
                    style: AppTextStyles.headingH2.copyWith(
                      color: colors.green,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space2),
                  Text(
                    'Choose how VIDE structures your learning',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.attachSheetHeaderSubtitle.copyWith(
                      color: colors.gray,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.space8),
            AppPressable(
              onTap: onClose,
              semanticLabel: 'Close study mode',
              enableHaptics: false,
              minimumWidth: AppSizes.headerIconTapTarget,
              minimumHeight: AppSizes.headerIconTapTarget,
              child: SizedBox(
                width: AppSizes.headerIconTapTarget,
                height: AppSizes.headerIconTapTarget,
                child: Center(
                  child: AppIcon(
                    AppIcons.x,
                    size: AppSizes.navIcon,
                    color: colors.gray,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.space16),
        Divider(
          height: AppSizes.focusPopoverBorderWidth,
          thickness: AppSizes.focusPopoverBorderWidth,
          color: colors.line,
        ),
      ],
    );
  }
}

class StudyModeSheet extends StatefulWidget {
  const StudyModeSheet({
    super.key,
    required this.selectedMode,
    required this.onSelected,
  });

  final String selectedMode;
  final ValueChanged<StudyMode> onSelected;

  @override
  State<StudyModeSheet> createState() => _StudyModeSheetState();
}

class _StudyModeSheetState extends State<StudyModeSheet> {
  late StudyMode _selectedMode;
  Timer? _closeTimer;

  @override
  void initState() {
    super.initState();
    _selectedMode =
        studyModeFromTitle(widget.selectedMode) ?? StudyMode.values.first;
  }

  @override
  void dispose() {
    _closeTimer?.cancel();
    super.dispose();
  }

  void _handleTap(StudyMode mode) {
    _closeTimer?.cancel();
    HapticFeedback.selectionClick();

    if (mode == _selectedMode) {
      if (mounted) Navigator.of(context).pop();
      return;
    }

    setState(() => _selectedMode = mode);
    _closeTimer = Timer(AppMotion.chatComposerDuration, () {
      if (!mounted) return;
      widget.onSelected(mode);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.space8),
        for (var index = 0; index < StudyMode.values.length; index++) ...[
          if (index > 0) const SizedBox(height: AppSpacing.space10),
          _StudyModeCard(
            mode: StudyMode.values[index],
            isActive: StudyMode.values[index] == _selectedMode,
            onTap: () => _handleTap(StudyMode.values[index]),
          ),
        ],
      ],
    );
  }
}

class _StudyModeBottomFade extends StatefulWidget {
  const _StudyModeBottomFade({required this.scrollController});

  final ScrollController scrollController;

  @override
  State<_StudyModeBottomFade> createState() => _StudyModeBottomFadeState();
}

class _StudyModeBottomFadeState extends State<_StudyModeBottomFade> {
  bool _isVisible = false;

  @override
  void initState() {
    super.initState();
    widget.scrollController.addListener(_handleScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateVisibility());
  }

  @override
  void didUpdateWidget(covariant _StudyModeBottomFade oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (identical(oldWidget.scrollController, widget.scrollController)) return;
    oldWidget.scrollController.removeListener(_handleScroll);
    widget.scrollController.addListener(_handleScroll);
    _updateVisibility();
  }

  @override
  void dispose() {
    widget.scrollController.removeListener(_handleScroll);
    super.dispose();
  }

  void _handleScroll() => _updateVisibility();

  void _updateVisibility() {
    final controller = widget.scrollController;
    if (!controller.hasClients) return;
    final position = controller.position;
    final hasMoreBelow =
        position.pixels + position.viewportDimension <
        position.maxScrollExtent - AppSizes.focusPopoverBorderWidth;
    if (hasMoreBelow == _isVisible) return;
    if (mounted) setState(() => _isVisible = hasMoreBelow);
  }

  @override
  Widget build(BuildContext context) {
    if (!_isVisible) return const SizedBox.shrink();

    final colors = AppColors.of(context);
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      height: AppSizes.drawerListFadeHeight,
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [
                colors.card,
                colors.card.withValues(alpha: AppOpacity.transparent),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StudyModeCard extends StatelessWidget {
  const _StudyModeCard({
    required this.mode,
    required this.isActive,
    required this.onTap,
  });

  final StudyMode mode;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final duration = AppMotion.focusPopoverOpenDuration;

    return AppPressable(
      onTap: onTap,
      enableHaptics: false,
      semanticLabel: '${mode.title}, ${isActive ? 'selected' : 'not selected'}',
      child: AnimatedContainer(
        duration: duration,
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space16,
          vertical: AppSpacing.space14,
        ),
        decoration: BoxDecoration(
          color: isActive ? colors.hover : colors.card,
          borderRadius: AppRadii.cards,
          border: Border.all(
            color: isActive ? colors.green : colors.line,
            width: isActive
                ? AppSizes.attachSheetBorderWidth
                : AppSizes.focusPopoverBorderWidth,
          ),
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: duration,
              curve: Curves.easeOut,
              width: AppSizes.attachSheetAddChatIconCircle,
              height: AppSizes.attachSheetAddChatIconCircle,
              decoration: BoxDecoration(
                color: isActive
                    ? colors.green
                    : colors.green.withValues(
                        alpha: AppOpacity.attachSheetIconFill,
                      ),
                borderRadius: AppRadii.drawerNav,
              ),
              child: Center(
                child: AppIcon(
                  isActive ? mode.filledIcon : mode.icon,
                  size: AppSizes.chatComposerIconSize,
                  color: isActive ? colors.white : colors.green,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.space12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    mode.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.dashboardTitle.copyWith(
                      color: colors.ink,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space2),
                  Text(
                    mode.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.uiBody.copyWith(color: colors.gray),
                  ),
                ],
              ),
            ),
            if (isActive) ...[
              const SizedBox(width: AppSpacing.space8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.space10,
                  vertical: AppSpacing.space4,
                ),
                decoration: BoxDecoration(
                  color: colors.green,
                  borderRadius: AppRadii.row,
                ),
                child: Text(
                  'Active',
                  style: AppTextStyles.uiLabel.copyWith(
                    color: colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
