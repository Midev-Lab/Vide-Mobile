import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:vide/features/auth/auth_providers.dart';
import 'package:vide/features/auth/screens/reset_password/reset_password_controller.dart';
import 'package:vide/features/auth/shared/auth_screen_widgets.dart';
import 'package:vide/theme.dart';
import 'package:vide/utils/app_routes.dart';
import 'package:vide/widgets/app_icon.dart';
import 'package:vide/widgets/app_button.dart';

class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  late final ResetPasswordController _controller;

  @override
  void initState() {
    super.initState();
    _controller = ResetPasswordController(ref.read(authRepositoryProvider));
    _controller.addListener(_handleControllerChanged);
  }

  void _handleControllerChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _submit() async {
    final didRequestReset = await _controller.submit();
    if (!mounted || !didRequestReset) return;
    TextInput.finishAutofillContext();
    context.goNamed(
      AppRoutes.resetLinkSentName,
      extra: _controller.email.text.trim(),
    );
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
      profile: AuthSheetProfile.resetPassword,
      onBack: () => context.goNamed(AppRoutes.signInName),
      child: AutofillGroup(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: AppSizes.resetEnvelopeTileSize,
                height: AppSizes.resetEnvelopeTileSize,
                decoration: BoxDecoration(
                  color: AppColors.of(context).hover,
                  borderRadius: AppRadii.menu,
                ),
                child: Center(
                  child: AppIcon(
                    AppIcons.envelope,
                    size: AppSizes.resetEnvelopeIconSize,
                    color: AppColors.of(context).green,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.space12),
            const AuthSheetHeader(
              title: 'Reset password',
              subtitle: "We'll email you a link to set a new password.",
            ),
            const SizedBox(height: AppSpacing.space16),
            AuthTextField(
              label: 'Email',
              controller: controller.email,
              focusNode: controller.emailFocus,
              errorText: controller.emailError,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.email],
              onChanged: controller.onEmailChanged,
              onSubmitted: (_) => _submit(),
              enabled: !controller.isLoading,
            ),
            const SizedBox(height: AppSpacing.space16),
            AppButton(
              label: 'Send reset link',
              height: AppSizes.authButtonHeight,
              onPressed: controller.isLoading ? null : _submit,
              isLoading: controller.isLoading,
            ),
            if (controller.serverError case final error?) ...[
              AuthInlineError(message: error),
            ],
            const SizedBox(height: AppSpacing.space16),
            AuthBackLink(
              label: 'Back to sign in',
              onTap: () => context.goNamed(AppRoutes.signInName),
            ),
          ],
        ),
      ),
    );
  }
}
