import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:vide/theme.dart';
import 'package:vide/widgets/app_pressable.dart';
import 'package:vide/widgets/full_screen_texture_background.dart';

class GetStartedScreen extends StatefulWidget {
  const GetStartedScreen({super.key, required this.onGetStarted});

  final Future<void> Function() onGetStarted;

  @override
  State<GetStartedScreen> createState() => _GetStartedScreenState();
}

class _GetStartedScreenState extends State<GetStartedScreen> {
  bool _isVisible = false;
  bool _isCompleting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _isVisible = true);
    });
  }

  Future<void> _completeIntro() async {
    if (_isCompleting) return;
    setState(() => _isCompleting = true);
    try {
      await widget.onGetStarted();
    } finally {
      if (mounted) setState(() => _isCompleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: colors.green,
        body: Stack(
          fit: StackFit.expand,
          children: [
            const FullScreenTextureBackground(
              imageKey: ValueKey('get-started-texture'),
            ),
            SafeArea(
              child: Stack(
                children: [
                  Center(
                    child: AnimatedSlide(
                      duration: AppMotion.onboardingIllustrationDuration,
                      curve: Curves.easeOutCubic,
                      offset: _isVisible
                          ? Offset.zero
                          : Offset(0, AppMotion.onboardingInactiveSlideOffset),
                      child: AnimatedOpacity(
                        duration: AppMotion.onboardingIllustrationDuration,
                        curve: Curves.easeOut,
                        opacity: _isVisible
                            ? AppOpacity.opaque
                            : AppOpacity.transparent,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Image.asset(
                              AppAssets.authWordmark,
                              width: AppSizes.wordmarkWidth,
                              height: AppSizes.wordmarkHeight,
                              fit: BoxFit.contain,
                            ),
                            const SizedBox(height: AppSpacing.space12),
                            Text(
                              'Built for you',
                              style: AppTextStyles.headingH3.copyWith(
                                color: colors.background,
                                fontWeight: FontWeight.w500,
                                shadows: [
                                  Shadow(
                                    color: colors.ink.withValues(
                                      alpha: AppOpacity.ripple,
                                    ),
                                    blurRadius: AppSpacing.space4,
                                    offset: const Offset(0, AppSpacing.space1),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: AppSpacing.space24,
                    right: AppSpacing.space24,
                    bottom: AppSpacing.space16,
                    child: AppPressable(
                      semanticLabel: 'Get started',
                      minimumWidth: AppSizes.buttonMinTapTarget,
                      minimumHeight: AppSizes.buttonMinTapTarget,
                      onTap: _isCompleting ? null : _completeIntro,
                      child: Container(
                        height: AppSizes.buttonMinTapTarget,
                        decoration: BoxDecoration(
                          color: colors.background,
                          borderRadius: AppRadii.pill,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Get started',
                          style: AppTextStyles.button.copyWith(
                            color: colors.green,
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
      ),
    );
  }
}
