import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vide/features/auth/mock_auth_service.dart';
import 'package:vide/services/token_manager_service.dart';

void main() {
  late TokenManagerService tokenManager;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    tokenManager = TokenManagerService();
  });

  tearDown(() => tokenManager.dispose());

  test('mock sign in persists a restorable session', () async {
    final service = MockAuthService(
      tokenManager: tokenManager,
      responseDelay: Duration.zero,
    );

    await service.login(email: 'any@example.com', password: 'anything');

    expect(tokenManager.hasValidAccessToken, isTrue);
    expect(await tokenManager.getRefreshToken(), isNotNull);

    final restoredTokenManager = TokenManagerService();
    addTearDown(restoredTokenManager.dispose);
    await restoredTokenManager.loadTokens();
    expect(restoredTokenManager.hasValidAccessToken, isTrue);
    expect(await restoredTokenManager.getRefreshToken(), isNotNull);
  });

  test('mock sign up and Google sign-in establish sessions', () async {
    final service = MockAuthService(
      tokenManager: tokenManager,
      responseDelay: Duration.zero,
    );

    await service.register(
      firstName: 'Any',
      lastName: 'Name',
      email: 'any@example.com',
      password: 'anything',
    );
    expect(tokenManager.hasValidAccessToken, isTrue);

    await service.signInWithGoogle(acceptedTerms: false);
    expect(tokenManager.hasValidAccessToken, isTrue);
  });

  test('mock password reset completes without creating a session', () async {
    final service = MockAuthService(
      tokenManager: tokenManager,
      responseDelay: Duration.zero,
    );

    await service.requestPasswordReset(email: 'any@example.com');

    expect(tokenManager.accessToken, isNull);
    expect(await tokenManager.getRefreshToken(), isNull);
  });
}
