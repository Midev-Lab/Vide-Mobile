import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:vide/features/auth/auth_providers.dart';
import 'package:vide/features/auth/shared/auth_screen_widgets.dart';
import 'package:vide/theme.dart';
import 'package:vide/utils/app_routes.dart';
import 'package:vide/widgets/app_button.dart';
import 'package:vide/widgets/app_pressable.dart';

class ResetLinkSentScreen extends ConsumerStatefulWidget {
  const ResetLinkSentScreen({super.key, required this.email});

  final String email;

  @override
  ConsumerState<ResetLinkSentScreen> createState() =>
      _ResetLinkSentScreenState();
}

class _ResetLinkSentScreenState extends ConsumerState<ResetLinkSentScreen> {
  Timer? _countdownTimer;
  late int _remainingSeconds;
  bool _isResending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = AppMotion.resetResendInterval.inSeconds;
    _startCountdown();
  }

  void _startCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(AppMotion.focusTimerTickInterval, (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_remainingSeconds <= 1) {
        timer.cancel();
        setState(() => _remainingSeconds = 0);
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  Future<void> _resend() async {
    if (_remainingSeconds > 0 || _isResending) return;
    setState(() {
      _isResending = true;
      _error = null;
    });
    try {
      await ref
          .read(authRepositoryProvider)
          .requestPasswordReset(email: widget.email);
      if (!mounted) return;
      setState(() {
        _remainingSeconds = AppMotion.resetResendInterval.inSeconds;
        _isResending = false;
      });
      _startCountdown();
    } on UnimplementedError {
      if (!mounted) return;
      setState(() {
        _error =
            'Password reset is not available in this build yet. Please try again later.';
        _isResending = false;
      });
    } on DioException catch (error) {
      if (!mounted) return;
      setState(() {
        _error =
            error.type == DioExceptionType.connectionError ||
                error.type == DioExceptionType.connectionTimeout ||
                error.type == DioExceptionType.receiveTimeout ||
                error.type == DioExceptionType.sendTimeout
            ? 'Could not connect. Check your internet connection and try again.'
            : 'We could not resend the email. Please try again.';
        _isResending = false;
      });
    }
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final remainingText =
        '${(_remainingSeconds ~/ 60).toString().padLeft(2, '0')}:'
        '${(_remainingSeconds % 60).toString().padLeft(2, '0')}';

    return AuthScreenLayout(
      profile: AuthSheetProfile.resetPassword,
      onBack: () => context.goNamed(AppRoutes.signInName),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AuthSheetHeader(
            title: 'Check your email',
            subtitle: 'We sent a link to reset your password.',
          ),
          const SizedBox(height: AppSpacing.space12),
          Text(
            widget.email.isEmpty ? 'your email address' : widget.email,
            style: AppTextStyles.uiBodyMedium.copyWith(color: colors.ink),
          ),
          const SizedBox(height: AppSpacing.space20),
          AppButton(
            label: 'Back to sign in',
            height: AppSizes.authButtonHeight,
            onPressed: () => context.goNamed(AppRoutes.signInName),
          ),
          const SizedBox(height: AppSpacing.space12),
          Center(
            child: _isResending
                ? SizedBox(
                    width: AppSizes.buttonSpinnerSize,
                    height: AppSizes.buttonSpinnerSize,
                    child: CircularProgressIndicator(
                      strokeWidth: AppSizes.buttonSpinnerStroke,
                      color: colors.green,
                    ),
                  )
                : AppPressable(
                    semanticLabel: _remainingSeconds > 0
                        ? 'Resend email in $remainingText'
                        : 'Resend reset email',
                    minimumWidth: AppSizes.buttonMinTapTarget,
                    minimumHeight: AppSizes.buttonMinTapTarget,
                    onTap: _remainingSeconds == 0 ? _resend : null,
                    child: Center(
                      child: Text(
                        _remainingSeconds == 0
                            ? 'Resend email'
                            : 'Resend in $remainingText',
                        style: AppTextStyles.uiBodyMedium.copyWith(
                          color: _remainingSeconds == 0
                              ? colors.green
                              : colors.gray,
                        ),
                      ),
                    ),
                  ),
          ),
          if (_error case final error?) ...[
            const SizedBox(height: AppSpacing.space8),
            AuthInlineError(message: error),
          ],
        ],
      ),
    );
  }
}
