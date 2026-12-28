import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:vide/features/auth/auth_controller.dart';
import 'package:vide/features/auth/auth_repository.dart';
import 'package:vide/services/app_storage_service.dart';
import 'package:vide/services/token_manager_service.dart';
import 'package:vide/utils/app_config.dart';

void main() {
  late TokenManagerService tokenManager;
  late _FakeAuthRepository repository;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
    tokenManager = TokenManagerService();
    final storage = AppStorageService();
    await tokenManager.bindToInstallation(
      await storage.getOrCreateInstallationId(),
    );
    repository = _FakeAuthRepository(tokenManager);
  });

  tearDown(() {
    tokenManager.dispose();
  });

  AuthController createController() =>
      AuthController(repository: repository, tokenManager: tokenManager);

  test(
    'restores directly to signed in when both saved tokens are valid',
    () async {
      await tokenManager.setAccessToken('access-token', expiresInSeconds: 600);
      await tokenManager.setRefreshToken('refresh-token');
      final controller = createController();

      await controller.restoreSession();

      expect(controller.status, AuthStatus.signedIn);
      expect(repository.refreshCalls, 0);
      controller.dispose();
    },
  );

  test('starts signed out when there is no saved session', () async {
    final controller = createController();

    await controller.restoreSession();

    expect(controller.status, AuthStatus.signedOut);
    expect(controller.message, isNull);
    controller.dispose();
  });

  test('refreshes one expired saved access token before signing in', () async {
    await tokenManager.setAccessToken('expired-token', expiresInSeconds: -1);
    await tokenManager.setRefreshToken('refresh-token');
    final controller = createController();

    await controller.restoreSession();

    expect(repository.refreshCalls, 1);
    expect(tokenManager.accessToken, 'refreshed-access-token');
    expect(controller.status, AuthStatus.signedIn);
    controller.dispose();
  });

  test('clears tokens and reports expiry when refresh fails', () async {
    await tokenManager.setAccessToken('expired-token', expiresInSeconds: -1);
    await tokenManager.setRefreshToken('refresh-token');
    repository.failRefresh = true;
    final controller = createController();

    await controller.restoreSession();

    expect(controller.status, AuthStatus.signedOut);
    expect(controller.message, 'Session expired, please sign in again.');
    expect(await tokenManager.getRefreshToken(), isNull);
    controller.dispose();
  });

  test('sign out clears the saved session', () async {
    await tokenManager.setAccessToken('access-token');
    await tokenManager.setRefreshToken('refresh-token');
    final controller = createController();

    await controller.signOut();

    expect(controller.status, AuthStatus.signedOut);
    expect(tokenManager.accessToken, isNull);
    expect(await tokenManager.getRefreshToken(), isNull);
    controller.dispose();
  });

  test('launch clears a session after seven days before refreshing it', () async {
    await tokenManager.setAccessToken('access-token', expiresInSeconds: 600);
    await tokenManager.setRefreshToken('refresh-token');
    final storage = AppStorageService();
    await storage.setLastActiveAt(
      DateTime.now().subtract(
        AppConfig.inactivityLogoutDuration + const Duration(seconds: 1),
      ),
    );
    final controller = createController();

    await controller.restoreSession();

    expect(controller.status, AuthStatus.signedOut);
    expect(repository.refreshCalls, 0);
    expect(await tokenManager.getRefreshToken(), isNull);
    expect(
      DateTime.now().difference((await storage.getLastActiveAt())!),
      lessThan(const Duration(seconds: 1)),
    );
    controller.dispose();
  });

  test('resume clears an inactive session before recording activity', () async {
    await tokenManager.setAccessToken('access-token', expiresInSeconds: 600);
    await tokenManager.setRefreshToken('refresh-token');
    final controller = createController();
    await controller.restoreSession();
    final storage = AppStorageService();
    await storage.setLastActiveAt(
      DateTime.now().subtract(
        AppConfig.inactivityLogoutDuration + const Duration(seconds: 1),
      ),
    );

    await controller.handleAppResumed();

    expect(controller.status, AuthStatus.signedOut);
    expect(await tokenManager.getRefreshToken(), isNull);
    expect(
      DateTime.now().difference((await storage.getLastActiveAt())!),
      lessThan(const Duration(seconds: 1)),
    );
    controller.dispose();
  });

  test('sign out preserves completed intro state', () async {
    final controller = createController();

    await controller.completeIntro();
    await controller.signOut();

    expect(controller.status, AuthStatus.signedOut);
    expect(
      (await SharedPreferences.getInstance()).getBool(
        AppConfig.hasCompletedIntroKey,
      ),
      isTrue,
    );
    controller.dispose();
  });

  test('a different installation id invalidates a keychain session', () async {
    await tokenManager.setAccessToken('access-token', expiresInSeconds: 600);
    await tokenManager.setRefreshToken('refresh-token');
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(AppConfig.installationIdKey, 'new-install');
    final controller = createController();

    await controller.restoreSession();

    expect(controller.status, AuthStatus.signedOut);
    expect(await tokenManager.getRefreshToken(), isNull);
    controller.dispose();
  });

  test(
    'register establishes the session before setting signed in state',
    () async {
      final controller = createController();

      await controller.createAccount(
        firstName: 'Ada',
        lastName: 'Lovelace',
        email: 'ada@example.edu',
        password: 'password',
      );

      expect(repository.registerCalls, 1);
      expect(repository.loginCalls, 0);
      expect(controller.status, AuthStatus.signedIn);
      controller.dispose();
    },
  );
}

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository(this.tokenManager);

  final TokenManagerService tokenManager;
  int refreshCalls = 0;
  int registerCalls = 0;
  int loginCalls = 0;
  bool failRefresh = false;

  @override
  Future<void> login({required String email, required String password}) async {
    loginCalls++;
    await tokenManager.setAccessToken('access-token');
    await tokenManager.setRefreshToken('refresh-token');
  }

  @override
  Future<void> signInWithGoogle({required bool acceptedTerms}) async {}

  @override
  Future<void> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    registerCalls++;
    await tokenManager.setAccessToken('access-token');
    await tokenManager.setRefreshToken('refresh-token');
  }

  @override
  Future<void> requestPasswordReset({required String email}) async {}

  @override
  Future<void> refresh() async {
    refreshCalls++;
    if (failRefresh) {
      throw DioException(requestOptions: RequestOptions(path: '/auth/refresh'));
    }
    await tokenManager.setAccessToken('refreshed-access-token');
  }
}
