import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show PlatformException;

import 'package:vide/features/auth/auth_repository.dart';
import 'package:vide/providers/chat_session_controller.dart';
import 'package:vide/services/app_storage_service.dart';
import 'package:vide/services/token_manager_service.dart';
import 'package:vide/utils/app_config.dart';

enum AuthStatus { loading, signedOut, signedIn }

class AuthController extends ChangeNotifier {
  AuthController({
    required this.repository,
    required this.tokenManager,
    AppStorageService? storage,
  }) : _storage = storage ?? AppStorageService();

  final AuthRepository repository;
  final TokenManagerService tokenManager;
  final AppStorageService _storage;

  AuthStatus _status = AuthStatus.loading;
  String? _message;
  AuthStatus get status => _status;
  String? get message => _message;
  bool _introStateLoaded = false;
  bool _hasCompletedIntro = false;
  bool get introStateLoaded => _introStateLoaded;
  bool get hasCompletedIntro => _hasCompletedIntro;
  bool _debugIntroCompletedForRun = false;
  bool _debugAuthCompletedForRun = false;
  bool get shouldShowIntro =>
      !_hasCompletedIntro ||
      (kDebugMode &&
          AppConfig.forceIntroInDebug &&
          !_debugIntroCompletedForRun);
  bool get isDebugIntroFlowActive =>
      kDebugMode &&
      AppConfig.forceIntroInDebug &&
      !_debugAuthCompletedForRun;
  bool get shouldRouteAsSignedIn =>
      _status == AuthStatus.signedIn && !isDebugIntroFlowActive;
  bool _restoreStarted = false;

  Future<void> restoreSession() async {
    if (_restoreStarted) return;
    _restoreStarted = true;
    var sessionFound = false;

    try {
      _hasCompletedIntro =
          await _storage.getBool(AppConfig.hasCompletedIntroKey) ?? false;
      _introStateLoaded = true;
      notifyListeners();

      final installationId = await _storage.getOrCreateInstallationId();
      await tokenManager.bindToInstallation(installationId);
      await tokenManager.loadTokens();
      final refreshToken = await tokenManager.getRefreshToken();
      if (refreshToken == null) {
        await _clearSession();
        ChatSessionController.instance.clear();
        _setState(AuthStatus.signedOut);
        return;
      }

      sessionFound = true;
      final lastActiveAt = await _storage.getLastActiveAt();
      final now = DateTime.now();
      if (lastActiveAt != null &&
          now.difference(lastActiveAt) >= AppConfig.inactivityLogoutDuration) {
        await _expireSession(sessionFound);
        return;
      }

      if (!tokenManager.hasValidAccessToken) {
        await repository.refresh();
      }
      if (!tokenManager.hasValidAccessToken) {
        throw StateError('The session refresh did not provide a valid token.');
      }

      _setState(AuthStatus.signedIn);
    } on DioException {
      await _expireSession(sessionFound);
    } on UnimplementedError {
      await _expireSession(sessionFound);
    } on FormatException {
      await _expireSession(sessionFound);
    } on PlatformException {
      await _expireSession(sessionFound);
    } on StateError {
      await _expireSession(sessionFound);
    } on TypeError {
      await _expireSession(sessionFound);
    } finally {
      if (_status == AuthStatus.loading) {
        _setState(AuthStatus.signedOut);
      }
      if (_introStateLoaded) {
        await _storage.setLastActiveAt(DateTime.now());
      }
    }
  }

  Future<void> signIn({required String email, required String password}) async {
    clearMessage();
    await _prepareInstallation();
    await repository.login(email: email, password: password);
    await _requireEstablishedSession();
    await _storage.setLastActiveAt(DateTime.now());
    _debugAuthCompletedForRun = true;
    _setState(AuthStatus.signedIn);
  }

  Future<void> signInWithGoogle({required bool acceptedTerms}) async {
    clearMessage();
    await _prepareInstallation();
    await repository.signInWithGoogle(acceptedTerms: acceptedTerms);
    await _requireEstablishedSession();
    await _storage.setLastActiveAt(DateTime.now());
    _debugAuthCompletedForRun = true;
    _setState(AuthStatus.signedIn);
  }

  Future<void> createAccount({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    clearMessage();
    await _prepareInstallation();
    await repository.register(
      firstName: firstName,
      lastName: lastName,
      email: email,
      password: password,
    );
    await _requireEstablishedSession();
    await _storage.setLastActiveAt(DateTime.now());
    _debugAuthCompletedForRun = true;
    _setState(AuthStatus.signedIn);
  }

  Future<void> completeIntro() async {
    if (!_hasCompletedIntro) {
      if (!await _storage.setBool(AppConfig.hasCompletedIntroKey, true)) {
        throw StateError('Unable to save the intro completion state.');
      }
    }
    _hasCompletedIntro = true;
    _introStateLoaded = true;
    _debugIntroCompletedForRun = true;
  }

  Future<void> resetIntroForDebug() async {
    _requireDebugBuild();
    if (!await _storage.setBool(AppConfig.hasCompletedIntroKey, false)) {
      throw StateError('Unable to reset the intro completion state.');
    }
    _hasCompletedIntro = false;
    _introStateLoaded = true;
    _debugIntroCompletedForRun = false;
    _debugAuthCompletedForRun = false;
    notifyListeners();
  }

  Future<void> simulateEightDayAbsenceForDebug() async {
    _requireDebugBuild();
    await _storage.setLastActiveAt(
      DateTime.now().subtract(
        AppConfig.inactivityLogoutDuration + const Duration(days: 1),
      ),
    );
    await handleAppResumed();
  }

  Future<void> recordBackgroundActivity() async {
    if (_status == AuthStatus.loading) return;
    await _storage.setLastActiveAt(DateTime.now());
  }

  Future<void> handleAppResumed() async {
    if (_status == AuthStatus.loading || !_introStateLoaded) return;
    final now = DateTime.now();
    if (_status == AuthStatus.signedIn) {
      final lastActiveAt = await _storage.getLastActiveAt();
      if (lastActiveAt != null &&
          now.difference(lastActiveAt) >= AppConfig.inactivityLogoutDuration) {
        await _expireSession(true);
        await _storage.setLastActiveAt(now);
        return;
      }
    }
    await _storage.setLastActiveAt(now);
  }

  Future<void> signOut() async {
    try {
      await _clearSession();
    } finally {
      ChatSessionController.instance.clear();
      _setState(AuthStatus.signedOut);
    }
  }

  void handleSessionExpired() {
    ChatSessionController.instance.clear();
    _setState(
      AuthStatus.signedOut,
      message: 'Session expired, please sign in again.',
    );
  }

  void clearMessage() {
    if (_message == null) return;
    _message = null;
    notifyListeners();
  }

  Future<void> _requireEstablishedSession() async {
    if (!tokenManager.hasValidAccessToken ||
        await tokenManager.getRefreshToken() == null) {
      throw StateError('The auth response did not establish a saved session.');
    }
  }

  Future<void> _prepareInstallation() async {
    final installationId = await _storage.getOrCreateInstallationId();
    await tokenManager.bindToInstallation(installationId);
  }

  void _requireDebugBuild() {
    if (!kDebugMode) {
      throw StateError('This action is only available in debug builds.');
    }
  }

  Future<void> _expireSession(bool sessionFound) async {
    try {
      await _clearSession();
    } finally {
      ChatSessionController.instance.clear();
      _setState(
        AuthStatus.signedOut,
        message: sessionFound ? 'Session expired, please sign in again.' : null,
      );
    }
  }

  Future<void> _clearSession() => tokenManager.clearAll();

  void _setState(AuthStatus next, {String? message}) {
    if (_status == next && _message == message) return;
    _status = next;
    _message = message;
    notifyListeners();
  }
}
