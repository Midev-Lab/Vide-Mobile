abstract interface class AuthRepository {
  /// A successful call establishes a persisted app session.
  Future<void> login({required String email, required String password});

  Future<void> signInWithGoogle({required bool acceptedTerms});

  /// A successful call creates an account and establishes a persisted session.
  Future<void> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  });

  Future<void> requestPasswordReset({required String email});

  Future<void> refresh();
}

class UnconfiguredAuthRepository implements AuthRepository {
  @override
  Future<void> login({required String email, required String password}) {
    throw UnimplementedError('Authentication backend TODO.');
  }

  @override
  Future<void> signInWithGoogle({required bool acceptedTerms}) {
    throw UnimplementedError('Google authentication backend TODO.');
  }

  @override
  Future<void> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) {
    throw UnimplementedError('Registration backend TODO.');
  }

  @override
  Future<void> requestPasswordReset({required String email}) {
    throw UnimplementedError('Password reset backend TODO.');
  }

  @override
  Future<void> refresh() async {
    throw UnimplementedError('Token refresh backend TODO.');
  }
}
