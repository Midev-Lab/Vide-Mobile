import 'package:flutter/material.dart';

import 'package:vide/features/auth/auth_form_controller.dart';
import 'package:vide/features/auth/auth_controller.dart';
import 'package:vide/features/auth/auth_validation.dart';

class CreateAccountController extends AuthFormController {
  CreateAccountController(this._authController) {
    firstNameFocus.addListener(() => _markTouched(firstNameFocus, 'firstName'));
    lastNameFocus.addListener(() => _markTouched(lastNameFocus, 'lastName'));
    emailFocus.addListener(() => _markTouched(emailFocus, 'email'));
    passwordFocus.addListener(() => _markTouched(passwordFocus, 'password'));
    confirmPasswordFocus.addListener(
      () => _markTouched(confirmPasswordFocus, 'confirmPassword'),
    );
  }

  final AuthController _authController;
  final firstName = TextEditingController();
  final lastName = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  final confirmPassword = TextEditingController();
  final firstNameFocus = FocusNode();
  final lastNameFocus = FocusNode();
  final emailFocus = FocusNode();
  final passwordFocus = FocusNode();
  final confirmPasswordFocus = FocusNode();

  bool isPasswordVisible = false;
  bool isConfirmPasswordVisible = false;
  bool termsAccepted = false;
  bool _attempted = false;
  final Set<String> _touched = {};

  String? get firstNameError =>
      _hasError('firstName') ? AuthValidation.name(firstName.text) : null;

  String? get lastNameError =>
      _hasError('lastName') ? AuthValidation.name(lastName.text) : null;

  String? get emailError =>
      _hasError('email') ? AuthValidation.email(email.text) : null;

  String? get passwordError =>
      _hasError('password') ? AuthValidation.password(password.text) : null;

  String? get confirmPasswordError => _hasError('confirmPassword')
      ? AuthValidation.confirmPassword(confirmPassword.text, password.text)
      : null;

  String? get termsError => (_attempted || _fieldsAreValid) && !termsAccepted
      ? 'Accept the terms and privacy policy to continue.'
      : null;

  bool get _fieldsAreValid =>
      AuthValidation.name(firstName.text) == null &&
      AuthValidation.name(lastName.text) == null &&
      AuthValidation.email(email.text) == null &&
      AuthValidation.password(password.text) == null &&
      AuthValidation.confirmPassword(confirmPassword.text, password.text) ==
          null;

  bool get canSubmit => _fieldsAreValid && termsAccepted && !isLoading;

  void onFirstNameChanged(String value) => _onFieldChanged('firstName');
  void onLastNameChanged(String value) => _onFieldChanged('lastName');
  void onEmailChanged(String value) => _onFieldChanged('email');
  void onPasswordChanged(String value) => _onFieldChanged('password');
  void onConfirmPasswordChanged(String value) =>
      _onFieldChanged('confirmPassword');

  void togglePasswordVisibility() {
    isPasswordVisible = !isPasswordVisible;
    notifyListeners();
  }

  void toggleConfirmPasswordVisibility() {
    isConfirmPasswordVisible = !isConfirmPasswordVisible;
    notifyListeners();
  }

  void setTermsAccepted(bool value) {
    termsAccepted = value;
    clearServerError();
    notifyListeners();
  }

  Future<bool> submit() async {
    _attempted = true;
    _touched.addAll({
      'firstName',
      'lastName',
      'email',
      'password',
      'confirmPassword',
    });
    clearServerError();
    notifyListeners();
    if (!canSubmit) return false;

    return runRequest(
      () => _authController.createAccount(
        firstName: firstName.text.trim(),
        lastName: lastName.text.trim(),
        email: email.text.trim(),
        password: password.text,
      ),
      unavailableMessage:
          'Account creation is not available in this build yet. Please try again later.',
      conflictMessage: 'An account with this email already exists.',
    );
  }

  Future<bool> signInWithGoogle() {
    return runRequest(
      () => _authController.signInWithGoogle(acceptedTerms: true),
      unavailableMessage:
          'Sign in is not available in this build yet. Please try again later.',
    );
  }

  bool _hasError(String field) => _attempted || _touched.contains(field);

  void _onFieldChanged(String field) {
    _touched.add(field);
    clearServerError();
    notifyListeners();
  }

  void _markTouched(FocusNode focusNode, String field) {
    if (focusNode.hasFocus) return;
    _touched.add(field);
    notifyListeners();
  }

  @override
  void dispose() {
    firstName.dispose();
    lastName.dispose();
    email.dispose();
    password.dispose();
    confirmPassword.dispose();
    firstNameFocus.dispose();
    lastNameFocus.dispose();
    emailFocus.dispose();
    passwordFocus.dispose();
    confirmPasswordFocus.dispose();
    super.dispose();
  }
}
