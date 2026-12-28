import 'package:vide/features/auth/auth_repository.dart';
import 'package:vide/services/token_manager_service.dart';

/// TODO(auth): Replace this local placeholder with the real backend service.
class MockAuthService implements AuthRepository {
  MockAuthService({
    required this.tokenManager,
    this.responseDelay = const Duration(seconds: 1),
  });

  static const _mockAccessToken = 'vide-debug-mock-access-token';
  static const _mockRefreshToken = 'vide-debug-mock-refresh-token';

  final TokenManagerService tokenManager;
  final Duration responseDelay;

  @override
  Future<void> login({required String email, required String password}) =>
      _createSession();

  @override
  Future<void> signInWithGoogle({required bool acceptedTerms}) =>
      _createSession();

  @override
  Future<void> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) => _createSession();

  @override
  Future<void> requestPasswordReset({required String email}) async {
    await Future<void>.delayed(responseDelay);
  }

  @override
  Future<void> refresh() async {
    final refreshToken = await tokenManager.getRefreshToken();
    if (refreshToken != _mockRefreshToken) {
      throw StateError('No debug mock session is available to refresh.');
    }
    await _storeSession();
  }

  Future<void> _createSession() async {
    await Future<void>.delayed(responseDelay);
    await _storeSession();
  }

  Future<void> _storeSession() async {
    await tokenManager.setAccessToken(
      _mockAccessToken,
      expiresInSeconds: const Duration(minutes: 1).inSeconds,
    );
    await tokenManager.setRefreshToken(_mockRefreshToken);
  }

}
