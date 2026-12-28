import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:vide/features/auth/auth_providers.dart';
import 'package:vide/features/auth/auth_repository.dart';
import 'package:vide/features/auth/screens/reset_password/reset_link_sent_screen.dart';
import 'package:vide/features/auth/screens/reset_password/reset_password_screen.dart';
import 'package:vide/theme.dart';

void main() {
  testWidgets('reset form uses the branded content-fit sheet', (tester) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(_UnusedAuthRepository()),
        ],
        child: MaterialApp(theme: AppTheme.light, home: ResetPasswordScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Reset password'), findsOneWidget);
    expect(
      find.text("We'll email you a link to set a new password."),
      findsOneWidget,
    );
    expect(find.text('Send reset link'), findsOneWidget);
    expect(find.text('Back to sign in'), findsOneWidget);
    expect(find.byKey(const Key('auth-sheet-handle')), findsNothing);
    final sheetRect = tester.getRect(
      find.byKey(const Key('auth-sheet-surface')),
    );
    expect(sheetRect.height, lessThan(400));
    expect(
      tester.getRect(find.byKey(const ValueKey('auth-wordmark'))).bottom,
      lessThanOrEqualTo(sheetRect.top),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('reset sent page shows the email and resend countdown', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(_UnusedAuthRepository()),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: ResetLinkSentScreen(email: 'reader@example.com'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('reader@example.com'), findsOneWidget);
    expect(find.text('Resend in 00:30'), findsOneWidget);

    await tester.pump(const Duration(seconds: 30));
    expect(find.text('Resend email'), findsOneWidget);

    await tester.tap(find.text('Resend email'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Password reset is not available in this build yet. Please try again later.',
      ),
      findsOneWidget,
    );
  });
}

class _UnusedAuthRepository implements AuthRepository {
  @override
  Future<void> login({required String email, required String password}) async {}

  @override
  Future<void> signInWithGoogle({required bool acceptedTerms}) async {}

  @override
  Future<void> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {}

  @override
  Future<void> requestPasswordReset({required String email}) {
    throw UnimplementedError();
  }

  @override
  Future<void> refresh() async {}
}
