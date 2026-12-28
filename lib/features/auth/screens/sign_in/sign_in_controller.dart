import 'package:flutter/material.dart';

import 'package:vide/features/auth/auth_form_controller.dart';
import 'package:vide/features/auth/auth_controller.dart';
import 'package:vide/features/auth/auth_validation.dart';

class SignInController extends AuthFormController {
  SignInController(this._authController) {
    emailFocus.addListener(() => _markTouched(emailFocus, 'email'));
    passwordFocus.addListener(() => _markTouched(passwordFocus, 'password'));
  }

  final AuthController _authController;
  final email = TextEditingController();
  final password = TextEditingController();
  final emailFocus = FocusNode();
  final passwordFocus = FocusNode();

  bool isPasswordVisible = false;
  bool _attempted = false;
  bool _emailTouched = false;
  bool _passwordTouched = false;

  String? get emailError =>
      _attempted || _emailTouched ? AuthValidation.email(email.text) : null;

  String? get passwordError => _attempted || _passwordTouched
      ? AuthValidation.password(password.text)
      : null;

  bool get canSubmit =>
      AuthValidation.email(email.text) == null &&
      AuthValidation.password(password.text) == null &&
      !isLoading;

  void onEmailChanged(String value) {
    _emailTouched = true;
    clearServerError();
    notifyListeners();
  }

  void onPasswordChanged(String value) {
    _passwordTouched = true;
    clearServerError();
    notifyListeners();
  }

  void togglePasswordVisibility() {
    isPasswordVisible = !isPasswordVisible;
    notifyListeners();
  }

  Future<bool> submit() async {
    _attempted = true;
    clearServerError();
    notifyListeners();
    if (!canSubmit) return false;

    return runRequest(
      () => _authController.signIn(
        email: email.text.trim(),
        password: password.text,
      ),
      unavailableMessage:
          'Sign in is not available in this build yet. Please try again later.',
      unauthorizedMessage: 'Your email or password is incorrect.',
    );
  }

  Future<bool> signInWithGoogle() {
    return runRequest(
      () => _authController.signInWithGoogle(acceptedTerms: false),
      unavailableMessage:
          'Sign in is not available in this build yet. Please try again later.',
    );
  }

  void _markTouched(FocusNode focusNode, String field) {
    if (focusNode.hasFocus) return;
    if (field == 'email') {
      _emailTouched = true;
    } else {
      _passwordTouched = true;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    emailFocus.dispose();
    passwordFocus.dispose();
    super.dispose();
  }
}
