import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:vide/theme.dart';
import 'package:vide/widgets/app_icon.dart';
import 'package:vide/widgets/app_draggable_sheet.dart';
import 'package:vide/widgets/app_pressable.dart';
import 'package:vide/widgets/app_text_field.dart';
import 'package:vide/widgets/full_screen_texture_background.dart';

enum AuthSheetProfile { signIn, createAccount, resetPassword, content }

class AuthScreenLayout extends StatefulWidget {
  const AuthScreenLayout({
    super.key,
    required this.child,
    this.profile = AuthSheetProfile.content,
    this.onBack,
  });

  final Widget child;
  final AuthSheetProfile profile;
  final VoidCallback? onBack;

  @override
  State<AuthScreenLayout> createState() => _AuthScreenLayoutState();
}

class _AuthScreenLayoutState extends State<AuthScreenLayout> {
  double _sheetFraction = 0.68;

  void _handleSheetFractionChanged(double fraction) {
    if ((fraction - _sheetFraction).abs() < 0.001) return;
    if (mounted) setState(() => _sheetFraction = fraction);
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final media = MediaQuery.of(context);
    final bottomInset = media.viewInsets.bottom;

    return Scaffold(
      backgroundColor: colors.green,
      resizeToAvoidBottomInset: false,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const FullScreenTextureBackground(),
            SafeArea(
              bottom: false,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final availableHeight = math.max(0.0, constraints.maxHeight);
                  final greenHeight = math.max(
                    0.0,
                    availableHeight -
                        bottomInset -
                        (availableHeight - bottomInset) * _sheetFraction,
                  );
                  final logoRegionTop =
                      AppSpacing.space16 +
                      AppSizes.headerIconTapTarget +
                      AppSpacing.space12;
                  final logoRegionHeight = math.max(
                    0.0,
                    greenHeight - logoRegionTop,
                  );
                  final logoScale =
                      (0.82 +
                              (logoRegionHeight /
                                      math.max(
                                        availableHeight - bottomInset,
                                        1,
                                      )) *
                                  0.18)
                          .clamp(0.82, 1.0)
                          .toDouble();
                  final logoHeight = math.min(
                    AppSizes.wordmarkHeight * logoScale,
                    logoRegionHeight,
                  );
                  final fittedScale =
                      logoHeight / math.max(AppSizes.wordmarkHeight, 1);
                  final logoWidth = AppSizes.wordmarkWidth * fittedScale;
                  final logoTop =
                      logoRegionTop +
                      math.max(0.0, (logoRegionHeight - logoHeight) / 2);

                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      if (widget.onBack case final onBack?)
                        Positioned(
                          top: AppSpacing.space16,
                          left: AppSpacing.space24,
                          child: AuthBackButton(onTap: onBack),
                        ),
                      Positioned(
                        top: logoTop,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: Image.asset(
                            AppAssets.authWordmark,
                            key: const ValueKey('auth-wordmark'),
                            width: logoWidth,
                            height: logoHeight,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      Positioned.fill(
                        child: AnimatedPadding(
                          duration: AppMotion.authKeyboardDuration,
                          curve: Curves.easeOut,
                          padding: EdgeInsets.only(bottom: bottomInset),
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              return Align(
                                alignment: Alignment.bottomCenter,
                                child: AuthBottomSheet(
                                  key: ValueKey(widget.profile),
                                  profile: widget.profile,
                                  onSheetFractionChanged:
                                      _handleSheetFractionChanged,
                                  child: widget.child,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AuthBackButton extends StatelessWidget {
  const AuthBackButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return AppPressable(
      semanticLabel: 'Back',
      minimumWidth: AppSizes.headerIconTapTarget,
      minimumHeight: AppSizes.headerIconTapTarget,
      onTap: onTap,
      child: Center(
        child: SizedBox(
          width: AppSizes.chatComposerButtonSize,
          height: AppSizes.chatComposerButtonSize,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colors.background.withValues(
                alpha: AppOpacity.authBackFill,
              ),
              borderRadius: AppRadii.drawerNav,
              border: Border.all(
                color: colors.background.withValues(
                  alpha: AppOpacity.focusPopoverBorder,
                ),
                width: AppSizes.focusPopoverBorderWidth,
              ),
            ),
            child: Center(
              child: AppIcon(
                AppIcons.arrowLeft,
                size: AppSizes.iconAction,
                color: colors.background,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AuthBottomSheet extends StatefulWidget {
  const AuthBottomSheet({
    super.key,
    required this.child,
    this.profile = AuthSheetProfile.content,
    this.maxHeight,
    this.onSheetFractionChanged,
  });

  final double? maxHeight;
  final Widget child;
  final AuthSheetProfile profile;
  final ValueChanged<double>? onSheetFractionChanged;

  @override
  State<AuthBottomSheet> createState() => _AuthBottomSheetState();
}

class _AuthBottomSheetState extends State<AuthBottomSheet> {
  late final DraggableScrollableController _sheetController =
      DraggableScrollableController();

  @override
  void dispose() {
    _sheetController.dispose();
    super.dispose();
  }

  double get _currentSize =>
      _sheetController.isAttached ? _sheetController.size : 0;

  void _handleDragUpdate(
    DragUpdateDetails details,
    double viewportHeight,
    double minSize,
    double maxSize,
  ) {
    if (!_sheetController.isAttached) return;
    final next = calculateAppSheetDragSize(
      dragStartSize: _currentSize,
      verticalDelta: details.delta.dy,
      viewportHeight: viewportHeight,
      minSize: minSize,
      maxSize: maxSize,
    );
    _sheetController.jumpTo(next);
    widget.onSheetFractionChanged?.call(next);
  }

  Future<void> _handleDragEnd(
    DragEndDetails details,
    List<double> snapSizes,
  ) async {
    if (!_sheetController.isAttached) return;
    final target = calculateAppSheetSnapSize(
      currentSize: _currentSize,
      snapSizes: snapSizes,
    );
    await _sheetController.animateTo(
      target,
      duration: AppMotion.sheetOpenDuration,
      curve: Curves.easeOut,
    );
    widget.onSheetFractionChanged?.call(target);
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final media = MediaQuery.of(context);
    final bottomPadding = math.max(AppSpacing.space16, media.padding.bottom);
    final forcedMaxHeight = widget.maxHeight;

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableHeight = math.max(0.0, constraints.maxHeight);
        if (widget.profile == AuthSheetProfile.resetPassword) {
          final logoSafeMaxHeight = math.max(
            0.0,
            availableHeight -
                AppSpacing.space16 -
                AppSizes.headerIconTapTarget -
                AppSpacing.space12 -
                AppSizes.wordmarkHeight * 0.82,
          );
          return Align(
            alignment: Alignment.bottomCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: math.min(
                  availableHeight * AppSizes.authSheetMaxHeightFactor,
                  logoSafeMaxHeight,
                ),
              ),
              child: Material(
                key: const Key('auth-sheet-surface'),
                color: colors.background,
                borderRadius: AppRadii.sheetsTopLarge,
                clipBehavior: Clip.antiAlias,
                child: ListView(
                  shrinkWrap: true,
                  primary: false,
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.space24,
                    AppSpacing.space24,
                    AppSpacing.space24,
                    math.max(AppSpacing.space16, media.padding.bottom),
                  ),
                  children: [widget.child],
                ),
              ),
            ),
          );
        }
        var maxHeight = switch (widget.profile) {
          AuthSheetProfile.createAccount => availableHeight * 0.84,
          AuthSheetProfile.signIn => availableHeight * 0.92,
          AuthSheetProfile.resetPassword =>
            availableHeight * AppSizes.authSheetMaxHeightFactor,
          AuthSheetProfile.content =>
            availableHeight * AppSizes.authSheetMaxHeightFactor,
        };
        if (forcedMaxHeight != null) {
          maxHeight = math.min(forcedMaxHeight, availableHeight);
        }
        final logoSafeMaxHeight = math.max(
          0.0,
          availableHeight -
              AppSpacing.space16 -
              AppSizes.headerIconTapTarget -
              AppSpacing.space12 -
              AppSizes.wordmarkHeight * 0.82,
        );
        maxHeight = math.min(logoSafeMaxHeight, maxHeight);
        final sheetStartHeight = math.min(
          availableHeight * AppSizes.authSheetMaxHeightFactor,
          maxHeight,
        );
        final minFraction = availableHeight > 0
            ? math.min(1.0, sheetStartHeight / availableHeight)
            : 0.0;
        final maxFraction = availableHeight > 0
            ? math.min(1.0, maxHeight / availableHeight)
            : 0.0;
        final lowerFraction = math.min(minFraction, maxFraction);
        final upperFraction = math.max(minFraction, maxFraction);
        final snapSizes = (upperFraction - lowerFraction).abs() < 0.001
            ? <double>[lowerFraction]
            : <double>[lowerFraction, upperFraction];

        return SizedBox(
          height: availableHeight,
          width: constraints.maxWidth,
          child: NotificationListener<DraggableScrollableNotification>(
            onNotification: (notification) {
              widget.onSheetFractionChanged?.call(notification.extent);
              return true;
            },
            child: DraggableScrollableSheet(
              expand: false,
              initialChildSize: minFraction,
              minChildSize: minFraction,
              maxChildSize: maxFraction,
              snap: true,
              snapSizes: snapSizes,
              snapAnimationDuration: AppMotion.sheetOpenDuration,
              shouldCloseOnMinExtent: false,
              controller: _sheetController,
              builder: (context, scrollController) {
                return Material(
                  key: const Key('auth-sheet-surface'),
                  color: colors.background,
                  borderRadius: AppRadii.sheetsTopLarge,
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onVerticalDragUpdate: (details) => _handleDragUpdate(
                          details,
                          availableHeight,
                          minFraction,
                          maxFraction,
                        ),
                        onVerticalDragEnd: (details) =>
                            _handleDragEnd(details, snapSizes),
                        child: Container(
                          key: const Key('auth-sheet-handle'),
                          height:
                              AppSpacing.space8 +
                              AppSizes.sheetHandleHeight +
                              AppSpacing.space20,
                          alignment: Alignment.topCenter,
                          padding: const EdgeInsets.only(
                            top: AppSpacing.space8,
                          ),
                          child: Container(
                            width: AppSizes.sheetHandleWidth,
                            height: AppSizes.sheetHandleHeight,
                            decoration: BoxDecoration(
                              color: colors.gray.withValues(
                                alpha: AppOpacity.subtle,
                              ),
                              borderRadius: AppRadii.pill,
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: SingleChildScrollView(
                                controller: scrollController,
                                keyboardDismissBehavior:
                                    ScrollViewKeyboardDismissBehavior.onDrag,
                                padding: EdgeInsets.fromLTRB(
                                  AppSpacing.space24,
                                  AppSpacing.space8,
                                  AppSpacing.space24,
                                  bottomPadding,
                                ),
                                child: KeyedSubtree(child: widget.child),
                              ),
                            ),
                            Positioned(
                              top: 0,
                              left: 0,
                              right: 0,
                              height: AppSpacing.space16,
                              child: IgnorePointer(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        colors.background,
                                        colors.background.withValues(
                                          alpha: AppOpacity.transparent,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class AuthSheetHeader extends StatelessWidget {
  const AuthSheetHeader({
    super.key,
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(color: colors.ink),
        ),
        const SizedBox(height: AppSpacing.space4),
        Text(
          subtitle,
          style: AppTextStyles.uiBody.copyWith(color: colors.gray),
        ),
      ],
    );
  }
}

class AuthTextField extends StatefulWidget {
  const AuthTextField({
    super.key,
    required this.label,
    required this.controller,
    required this.focusNode,
    this.errorText,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.onChanged,
    this.onSubmitted,
    this.suffix,
    this.enabled = true,
    this.height = AppSizes.authFieldHeight,
    this.verticalContentPadding = AppSpacing.authInputVerticalPadding,
  });

  final String label;
  final TextEditingController controller;
  final FocusNode focusNode;
  final String? errorText;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final Widget? suffix;
  final bool enabled;
  final double height;
  final double verticalContentPadding;

  @override
  State<AuthTextField> createState() => _AuthTextFieldState();
}

class _AuthTextFieldState extends State<AuthTextField> {
  void _handleFocusChanged() {
    if (!widget.focusNode.hasFocus) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !widget.focusNode.hasFocus) return;
      Scrollable.ensureVisible(
        context,
        duration: AppMotion.authKeyboardDuration,
        curve: Curves.easeOut,
        alignment: 0.5,
      );
    });
  }

  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_handleFocusChanged);
  }

  @override
  void didUpdateWidget(covariant AuthTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (identical(oldWidget.focusNode, widget.focusNode)) return;
    oldWidget.focusNode.removeListener(_handleFocusChanged);
    widget.focusNode.addListener(_handleFocusChanged);
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_handleFocusChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          widget.label,
          style: AppTextStyles.uiLabel.copyWith(color: colors.gray),
        ),
        const SizedBox(height: AppSpacing.space6),
        SizedBox(
          height: widget.height,
          child: AppTextField(
            controller: widget.controller,
            focusNode: widget.focusNode,
            obscureText: widget.obscureText,
            keyboardType: widget.keyboardType,
            textInputAction: widget.textInputAction,
            textCapitalization: widget.textCapitalization,
            autofillHints: widget.autofillHints,
            onChanged: widget.onChanged,
            onSubmitted: widget.onSubmitted,
            suffixIcon: widget.suffix,
            enabled: widget.enabled,
            borderRadius: AppRadii.menu,
            verticalContentPadding: widget.verticalContentPadding,
          ),
        ),
        if (widget.errorText != null) ...[
          const SizedBox(height: AppSpacing.space4),
          Text(
            widget.errorText!,
            style: AppTextStyles.uiCaption.copyWith(color: colors.error),
          ),
        ],
      ],
    );
  }
}

class AuthInlineError extends StatelessWidget {
  const AuthInlineError({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.space12),
      child: Semantics(
        liveRegion: true,
        child: Text(
          message,
          style: AppTextStyles.uiBody.copyWith(color: colors.error),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

class AuthGoogleSection extends StatelessWidget {
  const AuthGoogleSection({
    super.key,
    required this.onPressed,
    this.isLoading = false,
    this.errorText,
    this.buttonHeight = AppSizes.authButtonHeight,
  });

  final VoidCallback onPressed;
  final bool isLoading;
  final String? errorText;
  final double buttonHeight;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Divider(
                color: colors.line,
                thickness: AppSizes.focusPopoverBorderWidth,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.space12,
              ),
              child: Text(
                'or',
                style: AppTextStyles.uiCaption.copyWith(color: colors.gray),
              ),
            ),
            Expanded(
              child: Divider(
                color: colors.line,
                thickness: AppSizes.focusPopoverBorderWidth,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.space16),
        Semantics(
          button: true,
          enabled: !isLoading,
          label: 'Continue with Google',
          child: GestureDetector(
            onTap: isLoading ? null : onPressed,
            child: SizedBox(
              height: buttonHeight,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.card,
                  borderRadius: AppRadii.pill,
                  border: Border.all(color: colors.line),
                ),
                child: Center(
                  child: isLoading
                      ? SizedBox(
                          width: AppSizes.buttonSpinnerSize,
                          height: AppSizes.buttonSpinnerSize,
                          child: CircularProgressIndicator(
                            strokeWidth: AppSizes.buttonSpinnerStroke,
                            color: colors.green,
                          ),
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Image.asset(
                              'assets/images/icons/google_logo.png',
                              width: AppSizes.iconAction,
                              height: AppSizes.iconAction,
                              fit: BoxFit.contain,
                            ),
                            const SizedBox(width: AppSpacing.space10),
                            Text(
                              'Continue with Google',
                              style: AppTextStyles.button.copyWith(
                                color: colors.ink,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: AppSpacing.space8),
          Text(
            errorText!,
            textAlign: TextAlign.center,
            style: AppTextStyles.uiCaption.copyWith(color: colors.error),
          ),
        ],
      ],
    );
  }
}

class AuthPromptLink extends StatelessWidget {
  const AuthPromptLink({
    super.key,
    required this.prompt,
    required this.label,
    required this.onTap,
  });

  final String prompt;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Wrap(
      alignment: WrapAlignment.center,
      children: [
        Text(prompt, style: AppTextStyles.uiBody.copyWith(color: colors.gray)),
        GestureDetector(
          onTap: onTap,
          child: Text(
            label,
            style: AppTextStyles.uiBodyMedium.copyWith(color: colors.green),
          ),
        ),
      ],
    );
  }
}

class AuthVisibilityButton extends StatelessWidget {
  const AuthVisibilityButton({
    super.key,
    required this.isVisible,
    required this.onPressed,
    this.enabled = true,
  });

  final bool isVisible;
  final VoidCallback onPressed;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return IconButton(
      onPressed: enabled ? onPressed : null,
      tooltip: isVisible ? 'Hide password' : 'Show password',
      padding: EdgeInsets.zero,
      visualDensity: VisualDensity.compact,
      icon: AppIcon(
        isVisible ? AppIcons.eyeSlash : AppIcons.eye,
        size: AppSizes.authVisibilityIcon,
        color: colors.gray,
      ),
    );
  }
}

class AuthTermsRow extends StatelessWidget {
  const AuthTermsRow({
    super.key,
    required this.accepted,
    required this.onChanged,
    required this.onTermsTap,
    required this.onPrivacyTap,
    this.enabled = true,
    this.errorText,
  });

  final bool accepted;
  final ValueChanged<bool> onChanged;
  final VoidCallback onTermsTap;
  final VoidCallback onPrivacyTap;
  final bool enabled;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          checked: accepted,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: enabled ? () => onChanged(!accepted) : null,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                AnimatedSwitcher(
                  duration: AppMotion.buttonPressDuration,
                  switchInCurve: Curves.easeOut,
                  switchOutCurve: Curves.easeIn,
                  transitionBuilder: (child, animation) =>
                      ScaleTransition(scale: animation, child: child),
                  child: AppIcon(
                    AppIcons.checkActive,
                    key: ValueKey('auth-terms-tick-$accepted'),
                    size: AppSizes.iconAction,
                    color: accepted ? colors.green : colors.line,
                  ),
                ),
                const SizedBox(width: AppSpacing.space8),
                Expanded(
                  child: Wrap(
                    children: [
                      Text(
                        'I accept ',
                        key: const Key('auth-terms-accept-label'),
                        style: AppTextStyles.label.copyWith(
                          color: colors.green,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      GestureDetector(
                        onTap: onTermsTap,
                        child: Text(
                          'Terms',
                          style: AppTextStyles.label.copyWith(
                            color: colors.green,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        ' & ',
                        style: AppTextStyles.label.copyWith(
                          color: colors.green,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      GestureDetector(
                        onTap: onPrivacyTap,
                        child: Text(
                          'Privacy Policy',
                          style: AppTextStyles.label.copyWith(
                            color: colors.green,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: AppSpacing.space4),
          Text(
            errorText!,
            style: AppTextStyles.uiCaption.copyWith(color: colors.error),
          ),
        ],
      ],
    );
  }
}

class AuthBackLink extends StatelessWidget {
  const AuthBackLink({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AppIcon(
            AppIcons.arrowLeft,
            size: AppSizes.iconAction,
            color: colors.gray,
          ),
          const SizedBox(width: AppSpacing.space6),
          Text(label, style: AppTextStyles.uiBody.copyWith(color: colors.gray)),
        ],
      ),
    );
  }
}
