import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:vide/features/auth/auth_providers.dart';
import 'package:vide/features/auth/screens/sign_in/sign_in_controller.dart';
import 'package:vide/features/auth/shared/auth_screen_widgets.dart';
import 'package:vide/theme.dart';
import 'package:vide/utils/app_routes.dart';
import 'package:vide/widgets/app_button.dart';

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key, this.showBackButton = false});

  final bool showBackButton;

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  late final SignInController _controller;

  @override
  void initState() {
    super.initState();
    _controller = SignInController(ref.read(authControllerProvider))
      ..addListener(_handleControllerChanged);
  }

  void _handleControllerChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _onSignInPressed() async {
    final didSignIn = await _controller.submit();
    if (didSignIn && mounted) {
      TextInput.finishAutofillContext();
      context.goNamed(AppRoutes.chatName);
    }
  }

  Future<void> _onGooglePressed() async {
    final didSignIn = await _controller.signInWithGoogle();
    if (didSignIn && mounted) context.goNamed(AppRoutes.chatName);
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_handleControllerChanged)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;

    return AuthScreenLayout(
      profile: AuthSheetProfile.signIn,
      onBack: widget.showBackButton ? () => context.pop() : null,
      child: AutofillGroup(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AuthSheetHeader(
              title: 'Hi there',
              subtitle: 'Welcome back to VIDE',
            ),
            const SizedBox(height: AppSpacing.space20),
            AuthTextField(
              label: 'Email',
              controller: controller.email,
              focusNode: controller.emailFocus,
              height: AppSizes.buttonMinTapTarget,
              verticalContentPadding: AppSpacing.space10,
              errorText: controller.emailError,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.username],
              onChanged: controller.onEmailChanged,
              onSubmitted: (_) =>
                  FocusScope.of(context).requestFocus(controller.passwordFocus),
              enabled: !controller.isLoading,
            ),
            const SizedBox(height: AppSpacing.space14),
            AuthTextField(
              label: 'Password',
              controller: controller.password,
              focusNode: controller.passwordFocus,
              height: AppSizes.buttonMinTapTarget,
              verticalContentPadding: AppSpacing.space10,
              errorText: controller.passwordError,
              obscureText: !controller.isPasswordVisible,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              onChanged: controller.onPasswordChanged,
              onSubmitted: (_) => _onSignInPressed(),
              enabled: !controller.isLoading,
              suffix: AuthVisibilityButton(
                isVisible: controller.isPasswordVisible,
                enabled: !controller.isLoading,
                onPressed: controller.togglePasswordVisibility,
              ),
            ),
            const SizedBox(height: AppSpacing.space8),
            Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                onTap: () => context.goNamed(AppRoutes.resetPasswordName),
                child: Text(
                  'Forgot password?',
                  style: AppTextStyles.label.copyWith(
                    color: AppColors.of(context).green,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.space16),
            AppButton(
              label: 'Sign in',
              height: AppSizes.buttonMinTapTarget,
              isLoading: controller.isLoading,
              onPressed: controller.isLoading ? null : _onSignInPressed,
            ),
            if (controller.serverError case final error?) ...[
              AuthInlineError(message: error),
            ],
            const SizedBox(height: AppSpacing.space16),
            AuthGoogleSection(
              isLoading: controller.isLoading,
              errorText: null,
              buttonHeight: AppSizes.buttonMinTapTarget,
              onPressed: _onGooglePressed,
            ),
            const SizedBox(height: AppSpacing.space16),
            Center(
              child: AuthPromptLink(
                prompt: 'New to VIDE? ',
                label: 'Create an account',
                onTap: () => context.pushNamed(
                  AppRoutes.createAccountName,
                  extra: AppRoutes.createAccountFromSignInExtra,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
