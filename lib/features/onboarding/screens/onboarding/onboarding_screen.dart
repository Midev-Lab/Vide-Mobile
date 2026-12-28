import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import 'package:vide/theme.dart';
import 'package:vide/providers/focus_timer_controller.dart';
import 'package:vide/utils/app_routes.dart';
import 'package:vide/widgets/app_button.dart';
import 'package:vide/widgets/app_icon.dart';
import 'package:vide/widgets/app_pressable.dart';
import 'package:vide/widgets/full_screen_texture_background.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _pages = [
    _OnboardingPageData(
      title: 'Study smarter with VIDE',
      subtitle: 'Ask anything and get it explained your way.',
      illustration: _OnboardingIllustration.chat,
    ),
    _OnboardingPageData(
      title: 'Test what you know',
      subtitle: 'Turn your notes into practice.',
      illustration: _OnboardingIllustration.cards,
    ),
    _OnboardingPageData(
      title: 'Stay focused',
      subtitle: 'Run focus sessions and keep your momentum.',
      illustration: _OnboardingIllustration.timer,
    ),
  ];

  final PageController _pageController = PageController();
  int _pageIndex = 0;
  bool _isNavigating = false;

  Future<void> _finish(String destination) async {
    if (_isNavigating) return;
    setState(() => _isNavigating = true);
    if (!mounted) return;
    context.goNamed(
      destination,
      extra: destination == AppRoutes.getStartedName
          ? AppRoutes.getStartedFlowExtra
          : null,
    );
  }

  Future<void> _next() async {
    if (_pageIndex < _pages.length - 1) {
      await _pageController.nextPage(
        duration: AppMotion.onboardingIllustrationDuration,
        curve: Curves.easeOutCubic,
      );
      return;
    }
    await _finish(AppRoutes.getStartedName);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final media = MediaQuery.of(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: colors.background,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        extendBody: true,
        backgroundColor: colors.green,
        body: LayoutBuilder(
          builder: (context, constraints) {
            final headerHeight =
                constraints.maxHeight * AppSizes.onboardingHeroHeightFactor;
            return Stack(
              fit: StackFit.expand,
              children: [
                const FullScreenTextureBackground(
                  imageKey: Key('onboarding-texture'),
                ),
                Column(
                  children: [
                    SizedBox(
                      height: headerHeight,
                      width: double.infinity,
                      child: Stack(
                        children: [
                          Padding(
                            padding: EdgeInsets.only(top: media.padding.top),
                            child: Center(
                              child: Image.asset(
                                AppAssets.authWordmark,
                                width: AppSizes.wordmarkWidth,
                                height: AppSizes.wordmarkHeight,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                          Positioned(
                            top: media.padding.top + AppSpacing.space8,
                            right: AppSpacing.space16,
                            child: AppPressable(
                              semanticLabel: 'Skip onboarding',
                              minimumWidth: AppSizes.buttonMinTapTarget,
                              minimumHeight: AppSizes.buttonMinTapTarget,
                              onTap: _isNavigating
                                  ? null
                                  : () => _finish(AppRoutes.getStartedName),
                              child: Center(
                                child: Text(
                                  'Skip',
                                  style: AppTextStyles.uiBodyMedium.copyWith(
                                    color: colors.background,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Container(
                        key: const Key('onboarding-cream-panel'),
                        decoration: BoxDecoration(
                          color: colors.background,
                          borderRadius: AppRadii.sheetsTopLarge,
                        ),
                        child: SafeArea(
                          top: false,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.space24,
                              AppSpacing.space20,
                              AppSpacing.space24,
                              AppSpacing.space16,
                            ),
                            child: Column(
                              children: [
                                Expanded(
                                  child: PageView.builder(
                                    controller: _pageController,
                                    itemCount: _pages.length,
                                    onPageChanged: (index) =>
                                        setState(() => _pageIndex = index),
                                    itemBuilder: (context, index) =>
                                        _OnboardingPage(
                                          data: _pages[index],
                                          isCurrent: index == _pageIndex,
                                        ),
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.space8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: List.generate(
                                    _pages.length,
                                    (index) => Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.space4,
                                      ),
                                      child: AnimatedContainer(
                                        duration:
                                            AppMotion.onboardingDotDuration,
                                        curve: Curves.easeOut,
                                        width: index == _pageIndex
                                            ? AppSizes.onboardingActiveDotWidth
                                            : AppSizes.onboardingDotSize,
                                        height: AppSizes.onboardingDotSize,
                                        decoration: BoxDecoration(
                                          color: index == _pageIndex
                                              ? colors.green
                                              : colors.line,
                                          borderRadius: AppRadii.pill,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.space20),
                                AppButton(
                                  label: 'Next',
                                  height: AppSizes.buttonMinTapTarget,
                                  onPressed: _isNavigating ? null : _next,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _OnboardingPageData {
  const _OnboardingPageData({
    required this.title,
    required this.subtitle,
    required this.illustration,
  });

  final String title;
  final String subtitle;
  final _OnboardingIllustration illustration;
}

enum _OnboardingIllustration { chat, cards, timer }

class _OnboardingPage extends StatefulWidget {
  const _OnboardingPage({required this.data, required this.isCurrent});

  final _OnboardingPageData data;
  final bool isCurrent;

  @override
  State<_OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<_OnboardingPage> {
  bool _isVisible = false;

  @override
  void initState() {
    super.initState();
    if (widget.isCurrent) _showAfterFrame();
  }

  @override
  void didUpdateWidget(covariant _OnboardingPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isCurrent == oldWidget.isCurrent) return;
    if (widget.isCurrent) {
      _showAfterFrame();
    } else {
      setState(() => _isVisible = false);
    }
  }

  void _showAfterFrame() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _isVisible = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final illustrationHeight = math.min(
          AppSizes.onboardingIllustrationHeight,
          constraints.maxHeight * AppSizes.onboardingIllustrationPageFactor,
        );
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              height: illustrationHeight,
              width: double.infinity,
              child: AnimatedSlide(
                duration: AppMotion.onboardingIllustrationDuration,
                curve: Curves.easeOutCubic,
                offset: _isVisible
                    ? Offset.zero
                    : Offset(0, AppMotion.onboardingInactiveSlideOffset),
                child: AnimatedOpacity(
                  duration: AppMotion.onboardingDotDuration,
                  opacity: _isVisible ? 1 : AppOpacity.transparent,
                  child: _Illustration(
                    kind: widget.data.illustration,
                    isCurrent: widget.isCurrent,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.onboardingIllustrationTextGap),
            Text(
              widget.data.title,
              textAlign: TextAlign.center,
              style: AppTextStyles.headingH1.copyWith(color: colors.ink),
            ),
            const SizedBox(height: AppSpacing.space8),
            Text(
              widget.data.subtitle,
              textAlign: TextAlign.center,
              style: AppTextStyles.uiBody.copyWith(color: colors.gray),
            ),
          ],
        );
      },
    );
  }
}

class _Illustration extends StatelessWidget {
  const _Illustration({required this.kind, required this.isCurrent});

  final _OnboardingIllustration kind;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final illustrationWidth =
            constraints.maxWidth * AppSizes.onboardingIllustrationWidthFactor;
        return Center(
          child: SizedBox(
            width: illustrationWidth,
            height: constraints.maxHeight,
            child: switch (kind) {
              _OnboardingIllustration.chat => const _ChatIllustration(),
              _OnboardingIllustration.cards => const _CardsIllustration(),
              _OnboardingIllustration.timer => _TimerIllustration(
                isCurrent: isCurrent,
              ),
            },
          ),
        );
      },
    );
  }
}

class _ChatIllustration extends StatelessWidget {
  const _ChatIllustration();

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Center(
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: _SpeechBubble(
                label: 'Can you explain?',
                backgroundColor: colors.card,
                foregroundColor: colors.ink,
                borderColor: colors.line,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.space12),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: _SpeechBubble(
                      label: 'Of course!',
                      backgroundColor: colors.green,
                      foregroundColor: colors.background,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space4),
                  AppIcon(
                    AppIcons.sparkle,
                    size: AppSizes.iconSmall,
                    color: colors.green,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SpeechBubble extends StatelessWidget {
  const _SpeechBubble({
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
    this.borderColor,
  });

  final String label;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space12,
        vertical: AppSpacing.space8,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: AppRadii.cards,
        border: borderColor == null ? null : Border.all(color: borderColor!),
      ),
      child: Text(
        label,
        style: AppTextStyles.uiBodyMedium.copyWith(color: foregroundColor),
      ),
    );
  }
}

class _CardsIllustration extends StatelessWidget {
  const _CardsIllustration();

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Center(
      child: SizedBox(
        width: double.infinity,
        height: AppSizes.onboardingCardHeight + AppSpacing.space8,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              top: AppSpacing.space8,
              left: AppSpacing.space16,
              right: AppSpacing.space16,
              child: _PracticeCardBack(color: colors.hover),
            ),
            Positioned(
              top: AppSpacing.space4,
              left: AppSpacing.space8,
              right: AppSpacing.space8,
              child: _PracticeCardBack(color: colors.line),
            ),
            Positioned(top: 0, left: 0, right: 0, child: _QuizQuestionCard()),
          ],
        ),
      ),
    );
  }
}

class _PracticeCardBack extends StatelessWidget {
  const _PracticeCardBack({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppSizes.onboardingCardHeight,
      decoration: BoxDecoration(
        color: color,
        borderRadius: AppRadii.cards,
        border: Border.all(color: AppColors.of(context).line),
      ),
    );
  }
}

class _QuizQuestionCard extends StatelessWidget {
  const _QuizQuestionCard();

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Container(
      height: AppSizes.onboardingCardHeight,
      padding: const EdgeInsets.all(AppSpacing.space12),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: AppRadii.cards,
        border: Border.all(color: colors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Which planet is the largest?',
            style: AppTextStyles.uiLabel.copyWith(color: colors.ink),
          ),
          const _QuizAnswerOption(label: 'Earth'),
          const _QuizAnswerOption(label: 'Jupiter', isCorrect: true),
          const _QuizAnswerOption(label: 'Mars'),
        ],
      ),
    );
  }
}

class _QuizAnswerOption extends StatelessWidget {
  const _QuizAnswerOption({required this.label, this.isCorrect = false});

  final String label;
  final bool isCorrect;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space8,
        vertical: AppSpacing.space4,
      ),
      decoration: BoxDecoration(
        color: isCorrect ? colors.green : colors.background,
        borderRadius: AppRadii.option,
        border: Border.all(color: isCorrect ? colors.green : colors.line),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: AppTextStyles.uiCaption.copyWith(
                color: isCorrect ? colors.background : colors.ink,
              ),
            ),
          ),
          if (isCorrect)
            AppIcon(
              AppIcons.checkActive,
              size: AppSizes.iconSmall,
              color: colors.background,
            ),
        ],
      ),
    );
  }
}

class _TimerIllustration extends StatefulWidget {
  const _TimerIllustration({required this.isCurrent});

  final bool isCurrent;

  @override
  State<_TimerIllustration> createState() => _TimerIllustrationState();
}

class _TimerIllustrationState extends State<_TimerIllustration> {
  static const _initialDuration = Duration(minutes: 25);
  Timer? _timer;
  int _remainingSeconds = _initialDuration.inSeconds;

  @override
  void initState() {
    super.initState();
    if (widget.isCurrent) _startCountdown();
  }

  @override
  void didUpdateWidget(covariant _TimerIllustration oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isCurrent == widget.isCurrent) return;
    if (widget.isCurrent) {
      _startCountdown();
    } else {
      _timer?.cancel();
      _timer = null;
    }
  }

  void _startCountdown() {
    _timer ??= Timer.periodic(AppMotion.focusTimerTickInterval, (timer) {
      if (_remainingSeconds <= 0) {
        timer.cancel();
        _timer = null;
        return;
      }
      setState(() => _remainingSeconds--);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final remainingDuration = Duration(seconds: _remainingSeconds);
    return Center(
      child: SizedBox(
        width: AppSizes.onboardingTimerSize,
        height: AppSizes.onboardingTimerSize,
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox.expand(
              child: CircularProgressIndicator(
                value: _remainingSeconds / _initialDuration.inSeconds,
                strokeWidth: AppSizes.onboardingTimerStrokeWidth,
                backgroundColor: colors.line,
                color: colors.green,
                strokeCap: StrokeCap.round,
              ),
            ),
            Text(
              formatFocusDuration(remainingDuration),
              style: AppTextStyles.headingH2.copyWith(color: colors.green),
            ),
          ],
        ),
      ),
    );
  }
}
