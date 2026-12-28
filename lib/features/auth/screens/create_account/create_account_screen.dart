import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:vide/features/auth/auth_providers.dart';
import 'package:vide/features/auth/auth_validation.dart';
import 'package:vide/features/auth/screens/create_account/create_account_controller.dart';
import 'package:vide/features/auth/shared/auth_screen_widgets.dart';
import 'package:vide/theme.dart';
import 'package:vide/utils/app_routes.dart';
import 'package:vide/widgets/app_button.dart';

class CreateAccountScreen extends ConsumerStatefulWidget {
  const CreateAccountScreen({super.key, this.showBackButton = false});

  final bool showBackButton;

  @override
  ConsumerState<CreateAccountScreen> createState() =>
      _CreateAccountScreenState();
}

class _CreateAccountScreenState extends ConsumerState<CreateAccountScreen> {
  late final CreateAccountController _controller;
  String? _googleError;

  @override
  void initState() {
    super.initState();
    _controller = CreateAccountController(ref.read(authControllerProvider))
      ..addListener(_handleControllerChanged);
  }

  void _handleControllerChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _onCreateAccountPressed() async {
    final didCreateAccount = await _controller.submit();
    if (didCreateAccount && mounted) {
      TextInput.finishAutofillContext();
      context.goNamed(AppRoutes.chatName);
    }
  }

  Future<void> _onGooglePressed() async {
    if (!_controller.termsAccepted) {
      _controller.setTermsAccepted(false);
      setState(() {
        _googleError = 'Accept the terms and privacy policy to continue.';
      });
      return;
    }

    setState(() {
      _googleError = null;
    });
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
    final colors = AppColors.of(context);

    return AuthScreenLayout(
      profile: AuthSheetProfile.createAccount,
      onBack: widget.showBackButton ? () => context.pop() : null,
      child: AutofillGroup(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AuthSheetHeader(
              title: 'Create your account',
              subtitle: 'Start studying with VIDE for free',
            ),
            const SizedBox(height: AppSpacing.space20),
            AuthTextField(
              label: 'First name',
              controller: controller.firstName,
              focusNode: controller.firstNameFocus,
              height: AppSizes.buttonMinTapTarget,
              verticalContentPadding: AppSpacing.space10,
              errorText: controller.firstNameError,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              onChanged: controller.onFirstNameChanged,
              onSubmitted: (_) =>
                  FocusScope.of(context).requestFocus(controller.lastNameFocus),
              enabled: !controller.isLoading,
            ),
            const SizedBox(height: AppSpacing.space14),
            AuthTextField(
              label: 'Last name',
              controller: controller.lastName,
              focusNode: controller.lastNameFocus,
              height: AppSizes.buttonMinTapTarget,
              verticalContentPadding: AppSpacing.space10,
              errorText: controller.lastNameError,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              onChanged: controller.onLastNameChanged,
              onSubmitted: (_) =>
                  FocusScope.of(context).requestFocus(controller.emailFocus),
              enabled: !controller.isLoading,
            ),
            const SizedBox(height: AppSpacing.space14),
            AuthTextField(
              label: 'Email',
              controller: controller.email,
              focusNode: controller.emailFocus,
              height: AppSizes.buttonMinTapTarget,
              verticalContentPadding: AppSpacing.space10,
              errorText: controller.emailError,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.newUsername],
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
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.newPassword],
              onChanged: controller.onPasswordChanged,
              onSubmitted: (_) => FocusScope.of(
                context,
              ).requestFocus(controller.confirmPasswordFocus),
              enabled: !controller.isLoading,
              suffix: AuthVisibilityButton(
                isVisible: controller.isPasswordVisible,
                enabled: !controller.isLoading,
                onPressed: controller.togglePasswordVisibility,
              ),
            ),
            const SizedBox(height: AppSpacing.space4),
            Text(
              'Use at least ${AuthValidation.minimumPasswordLength} characters.',
              style: AppTextStyles.uiCaption.copyWith(color: colors.gray),
            ),
            const SizedBox(height: AppSpacing.space14),
            AuthTextField(
              label: 'Confirm password',
              controller: controller.confirmPassword,
              focusNode: controller.confirmPasswordFocus,
              height: AppSizes.buttonMinTapTarget,
              verticalContentPadding: AppSpacing.space10,
              errorText: controller.confirmPasswordError,
              obscureText: !controller.isConfirmPasswordVisible,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.newPassword],
              onChanged: controller.onConfirmPasswordChanged,
              onSubmitted: (_) => _onCreateAccountPressed(),
              enabled: !controller.isLoading,
              suffix: AuthVisibilityButton(
                isVisible: controller.isConfirmPasswordVisible,
                enabled: !controller.isLoading,
                onPressed: controller.toggleConfirmPasswordVisibility,
              ),
            ),
            const SizedBox(height: AppSpacing.space12),
            AuthTermsRow(
              accepted: controller.termsAccepted,
              onChanged: (value) {
                controller.setTermsAccepted(value);
                setState(() => _googleError = null);
              },
              onTermsTap: () => context.goNamed(AppRoutes.termsName),
              onPrivacyTap: () => context.goNamed(AppRoutes.privacyName),
              errorText: controller.termsError,
            ),
            const SizedBox(height: AppSpacing.space16),
            AppButton(
              label: 'Create account',
              height: AppSizes.buttonMinTapTarget,
              isLoading: controller.isLoading,
              onPressed: controller.isLoading ? null : _onCreateAccountPressed,
            ),
            if (controller.serverError case final error?) ...[
              AuthInlineError(message: error),
            ],
            const SizedBox(height: AppSpacing.space16),
            AuthGoogleSection(
              isLoading: controller.isLoading,
              errorText: _googleError,
              buttonHeight: AppSizes.buttonMinTapTarget,
              onPressed: _onGooglePressed,
            ),
            const SizedBox(height: AppSpacing.space16),
            Center(
              child: AuthPromptLink(
                prompt: 'Already have an account? ',
                label: 'Sign in',
                onTap: widget.showBackButton
                    ? () => context.pop()
                    : () => context.goNamed(AppRoutes.signInName),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
