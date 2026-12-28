import 'package:flutter/material.dart';

import 'package:vide/features/auth/auth_form_controller.dart';
import 'package:vide/features/auth/auth_repository.dart';
import 'package:vide/features/auth/auth_validation.dart';

class ResetPasswordController extends AuthFormController {
  ResetPasswordController(this._repository) {
    emailFocus.addListener(() {
      if (emailFocus.hasFocus) return;
      _emailTouched = true;
      notifyListeners();
    });
  }

  final AuthRepository _repository;
  final email = TextEditingController();
  final emailFocus = FocusNode();

  bool _emailTouched = false;
  bool _attempted = false;

  String? get emailError =>
      _attempted || _emailTouched ? AuthValidation.email(email.text) : null;

  bool get canSubmit => AuthValidation.email(email.text) == null && !isLoading;

  void onEmailChanged(String value) {
    _emailTouched = true;
    clearServerError();
    notifyListeners();
  }

  Future<bool> submit() async {
    _attempted = true;
    clearServerError();
    notifyListeners();
    if (!canSubmit) return false;

    return runRequest(
      () => _repository.requestPasswordReset(email: email.text.trim()),
      unavailableMessage:
          'Password reset is not available in this build yet. Please try again later.',
    );
  }

  @override
  void dispose() {
    email.dispose();
    emailFocus.dispose();
    super.dispose();
  }
}
