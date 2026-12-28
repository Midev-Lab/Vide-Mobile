import 'package:flutter_test/flutter_test.dart';
import 'package:vide/features/auth/auth_validation.dart';

void main() {
  group('AuthValidation', () {
    test('validates email format', () {
      expect(AuthValidation.email('student@example.edu'), isNull);
      expect(AuthValidation.email('student@'), isNotNull);
    });

    test('enforces the temporary password minimum', () {
      expect(AuthValidation.password('1234567'), isNotNull);
      expect(AuthValidation.password('12345678'), isNull);
    });

    test('requires matching confirmation password', () {
      expect(
        AuthValidation.confirmPassword('different', 'password'),
        isNotNull,
      );
      expect(AuthValidation.confirmPassword('password', 'password'), isNull);
    });
  });
}
