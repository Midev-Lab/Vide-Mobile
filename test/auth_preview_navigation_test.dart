import 'dart:async';

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:vide/features/auth/auth_controller.dart';
import 'package:vide/features/auth/auth_repository.dart';
import 'package:vide/features/auth/auth_providers.dart';
import 'package:vide/features/auth/mock_auth_service.dart';
import 'package:vide/features/auth/screens/create_account/create_account_screen.dart';
import 'package:vide/features/auth/screens/sign_in/sign_in_screen.dart';
import 'package:vide/features/auth/shared/auth_screen_widgets.dart';
import 'package:vide/features/onboarding/screens/get_started/get_started_screen.dart';
import 'package:vide/features/onboarding/screens/onboarding/onboarding_screen.dart';
import 'package:vide/providers/focus_timer_controller.dart';
import 'package:vide/services/app_storage_service.dart';
import 'package:vide/services/token_manager_service.dart';
import 'package:vide/theme.dart';
import 'package:vide/utils/app_router.dart';
import 'package:vide/utils/app_config.dart';
import 'package:vide/utils/app_routes.dart';
import 'package:vide/widgets/app_button.dart';
import 'package:vide/widgets/app_pressable.dart';

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
  });

  testWidgets('sign-in validates required fields before submission', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      AppConfig.hasCompletedIntroKey: true,
    });
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final authController = _SignedOutAuthController();
    await authController.restoreSession();
    await authController.completeIntro();
    final focusTimerController = FocusTimerController();
    final router = AppRouter.create(authController: authController);
    addTearDown(router.dispose);
    addTearDown(authController.tokenManager.dispose);
    addTearDown(focusTimerController.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authControllerProvider.overrideWith((ref) => authController),
        ],
        child: FocusTimerScope(
          controller: focusTimerController,
          child: MaterialApp.router(
            theme: AppTheme.light,
            routerConfig: router,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(SignInScreen), findsOneWidget);
    expect(find.byType(AuthBackButton), findsNothing);
    expect(find.byType(AuthTermsRow), findsNothing);
    await tester.tap(find.widgetWithText(AppButton, 'Sign in'));
    await tester.pumpAndSettle();

    expect(find.byType(SignInScreen), findsOneWidget);
    expect(find.text('Enter your email.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);
  });

  testWidgets('sign-in shows loading and ignores repeated taps', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      AppConfig.hasCompletedIntroKey: true,
    });
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repository = _PendingLoginRepository();
    final authController = _SignedOutAuthController(repository: repository);
    addTearDown(authController.tokenManager.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authControllerProvider.overrideWith((ref) => authController),
        ],
        child: MaterialApp(theme: AppTheme.light, home: const SignInScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'person@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'password123');
    final signInButton = find.widgetWithText(AppButton, 'Sign in');
    await tester.ensureVisible(signInButton);
    await tester.tap(signInButton);
    await tester.pump();

    expect(tester.widget<AppButton>(signInButton).isLoading, isTrue);
    expect(repository.loginCalls, 1);
    await tester.tap(signInButton, warnIfMissed: false);
    await tester.pump();
    expect(repository.loginCalls, 1);

    repository.loginCompleter.complete();
    await tester.pumpAndSettle();
    expect(tester.widget<AppButton>(signInButton).isLoading, isFalse);
  });

  testWidgets('auth back button returns to get started', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(375, 667);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final authController = _SignedOutAuthController();
    await authController.restoreSession();
    final focusTimerController = FocusTimerController();
    final router = AppRouter.create(authController: authController);
    addTearDown(router.dispose);
    addTearDown(authController.tokenManager.dispose);
    addTearDown(focusTimerController.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authControllerProvider.overrideWith((ref) => authController),
        ],
        child: FocusTimerScope(
          controller: focusTimerController,
          child: MaterialApp.router(
            theme: AppTheme.light,
            routerConfig: router,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingScreen), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.byType(GetStartedScreen), findsOneWidget);
    await tester.tap(find.widgetWithText(AppPressable, 'Get started'));
    await tester.pumpAndSettle();
    final backRect = tester.getRect(find.byType(AuthBackButton));
    final logoRect = tester.getRect(
      find.byKey(const ValueKey('auth-wordmark')),
    );
    final sheetTop = tester
        .getTopLeft(find.byKey(const Key('auth-sheet-surface')))
        .dy;
    expect(backRect.left, AppSpacing.space24);
    expect(find.byType(AuthBackButton), findsOneWidget);
    expect(backRect.bottom, lessThanOrEqualTo(logoRect.top));
    expect(logoRect.bottom, lessThanOrEqualTo(sheetTop));

    await tester.tap(find.byType(AuthBackButton));
    await tester.pumpAndSettle();
    expect(find.byType(GetStartedScreen), findsOneWidget);
  });

  testWidgets('debug Google sign-in shows loading and opens the app', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({
      AppConfig.hasCompletedIntroKey: true,
    });
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final tokenManager = TokenManagerService();
    final authController = AuthController(
      repository: MockAuthService(tokenManager: tokenManager),
      tokenManager: tokenManager,
    );
    await authController.restoreSession();
    await authController.completeIntro();
    final focusTimerController = FocusTimerController();
    final router = AppRouter.create(authController: authController);
    addTearDown(router.dispose);
    addTearDown(tokenManager.dispose);
    addTearDown(focusTimerController.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authControllerProvider.overrideWith((ref) => authController),
        ],
        child: FocusTimerScope(
          controller: focusTimerController,
          child: MaterialApp.router(
            theme: AppTheme.light,
            routerConfig: router,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue with Google'));
    await tester.pump();

    expect(
      tester
          .widget<AuthGoogleSection>(find.byType(AuthGoogleSection))
          .isLoading,
      isTrue,
    );

    await tester.pumpAndSettle();
    expect(authController.status, AuthStatus.signedIn);
    expect(router.routeInformationProvider.value.uri.path, AppRoutes.chat);

    final restoredTokenManager = TokenManagerService();
    final restoredController = AuthController(
      repository: MockAuthService(tokenManager: restoredTokenManager),
      tokenManager: restoredTokenManager,
    );
    await restoredController.restoreSession();
    expect(restoredController.status, AuthStatus.signedIn);
    addTearDown(restoredController.dispose);
    addTearDown(restoredTokenManager.dispose);
  });

  testWidgets('debug intro override ignores the saved intro and session', (
    tester,
  ) async {
    if (!kDebugMode) return;

    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({
      AppConfig.hasCompletedIntroKey: true,
    });
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final storage = AppStorageService();
    final tokenManager = TokenManagerService();
    await tokenManager.bindToInstallation(
      await storage.getOrCreateInstallationId(),
    );
    await tokenManager.setAccessToken('access-token', expiresInSeconds: 600);
    await tokenManager.setRefreshToken('refresh-token');
    final authController = AuthController(
      repository: MockAuthService(tokenManager: tokenManager),
      tokenManager: tokenManager,
      storage: storage,
    );
    await authController.restoreSession();
    expect(authController.status, AuthStatus.signedIn);

    final focusTimerController = FocusTimerController();
    final router = AppRouter.create(authController: authController);
    addTearDown(router.dispose);
    addTearDown(tokenManager.dispose);
    addTearDown(focusTimerController.dispose);
    await tester.pumpWidget(
      FocusTimerScope(
        controller: focusTimerController,
        child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingScreen), findsOneWidget);
  });

  testWidgets('get started texture covers the full small and large screens', (
    tester,
  ) async {
    tester.view.viewPadding = const FakeViewPadding(top: 59, bottom: 34);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewPadding);

    for (final size in const [Size(375, 667), Size(430, 932)]) {
      tester.view.physicalSize = size;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              padding: const EdgeInsets.only(top: 59, bottom: 34),
              viewPadding: const EdgeInsets.only(top: 59, bottom: 34),
            ),
            child: child!,
          ),
          home: GetStartedScreen(onGetStarted: () async {}),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        tester.getRect(find.byKey(const ValueKey('get-started-texture'))),
        Rect.fromLTWH(0, 0, size.width, size.height),
      );
      final buttonRect = tester.getRect(
        find.widgetWithText(AppPressable, 'Get started'),
      );
      expect(size.height - 34 - buttonRect.bottom, 16);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('first launch onboarding continues through sign in', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(375, 812);
    tester.view.viewPadding = const FakeViewPadding(top: 59, bottom: 34);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewPadding);

    final authController = _SignedOutAuthController();
    await authController.restoreSession();
    final focusTimerController = FocusTimerController();
    final router = AppRouter.create(authController: authController);
    addTearDown(router.dispose);
    addTearDown(authController.tokenManager.dispose);
    addTearDown(focusTimerController.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authControllerProvider.overrideWith((ref) => authController),
        ],
        child: FocusTimerScope(
          controller: focusTimerController,
          child: MaterialApp.router(
            theme: AppTheme.light,
            routerConfig: router,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(
      tester.getRect(find.byKey(const Key('onboarding-texture'))),
      const Rect.fromLTWH(0, 0, 375, 812),
    );
    expect(
      tester.getRect(find.byKey(const Key('onboarding-cream-panel'))).bottom,
      812,
    );
    expect(find.text('Study smarter with VIDE'), findsOneWidget);
    await tester.tap(find.widgetWithText(AppButton, 'Next'));
    await tester.pumpAndSettle();
    expect(find.text('Test what you know'), findsOneWidget);
    await tester.tap(find.widgetWithText(AppButton, 'Next'));
    await tester.pumpAndSettle();
    expect(find.text('Stay focused'), findsOneWidget);
    expect(
      (await SharedPreferences.getInstance()).getBool(
        AppConfig.hasCompletedIntroKey,
      ),
      isNull,
    );
    await tester.tap(find.widgetWithText(AppButton, 'Next'));
    await tester.pumpAndSettle();
    expect(find.byType(GetStartedScreen), findsOneWidget);
    expect(
      (await SharedPreferences.getInstance()).getBool(
        AppConfig.hasCompletedIntroKey,
      ),
      isNull,
    );
    await tester.tap(find.widgetWithText(AppPressable, 'Get started'));
    await tester.pumpAndSettle();
    expect(find.byType(SignInScreen), findsOneWidget);
    expect(
      (await SharedPreferences.getInstance()).getBool(
        AppConfig.hasCompletedIntroKey,
      ),
      isTrue,
    );
  });

  testWidgets('onboarding fits small and large phone layouts', (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewPadding);
    for (final size in const [Size(375, 667), Size(430, 932)]) {
      tester.view.physicalSize = size;
      tester.view.viewPadding = const FakeViewPadding(top: 59, bottom: 34);
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.light, home: const OnboardingScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Study smarter with VIDE'), findsOneWidget);
      expect(find.text('Skip'), findsOneWidget);
      expect(find.widgetWithText(AppButton, 'Next'), findsOneWidget);
      expect(
        tester.getRect(find.byKey(const Key('onboarding-cream-panel'))).bottom,
        size.height,
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('focus ring starts full and counts down on its page', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const OnboardingScreen()),
    );
    await tester.pumpAndSettle();

    await tester.drag(find.byType(PageView), const Offset(-400, 0));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(PageView), const Offset(-400, 0));
    await tester.pumpAndSettle();

    final ringFinder = find.byType(CircularProgressIndicator);
    expect(find.text('25:00'), findsOneWidget);
    expect(tester.getSize(ringFinder), const Size(142, 142));
    expect(tester.widget<CircularProgressIndicator>(ringFinder).value, 1);

    await tester.pump(const Duration(seconds: 1));
    expect(find.text('24:59'), findsOneWidget);
    expect(
      tester.widget<CircularProgressIndicator>(ringFinder).value,
      lessThan(1),
    );
  });

  testWidgets('onboarding skip goes to get started and then sign in', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final authController = _SignedOutAuthController();
    await authController.restoreSession();
    final focusTimerController = FocusTimerController();
    final router = AppRouter.create(authController: authController);
    addTearDown(router.dispose);
    addTearDown(authController.tokenManager.dispose);
    addTearDown(focusTimerController.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authControllerProvider.overrideWith((ref) => authController),
        ],
        child: FocusTimerScope(
          controller: focusTimerController,
          child: MaterialApp.router(
            theme: AppTheme.light,
            routerConfig: router,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.byType(GetStartedScreen), findsOneWidget);
    await tester.tap(find.widgetWithText(AppPressable, 'Get started'));
    await tester.pumpAndSettle();
    expect(find.byType(SignInScreen), findsOneWidget);
  });

  testWidgets('auth actions remain reachable on a small phone with keyboard', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 667);
    tester.view.devicePixelRatio = 1;
    tester.view.viewPadding = const FakeViewPadding(top: 60);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewPadding);
    addTearDown(tester.view.resetViewInsets);

    for (final screen in const [SignInScreen(), CreateAccountScreen()]) {
      final authController = _SignedOutAuthController();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authControllerProvider.overrideWith((ref) => authController),
          ],
          child: MaterialApp(theme: AppTheme.light, home: screen),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final label = screen is SignInScreen ? 'Sign in' : 'Create account';
      for (final keyboardInset in const [0.0, 280.0]) {
        tester.view.viewInsets = FakeViewPadding(bottom: keyboardInset);
        await tester.pumpAndSettle();
        final action = find.widgetWithText(AppButton, label);
        await tester.ensureVisible(action);
        await tester.pumpAndSettle();
        expect(
          tester.getRect(action).bottom,
          lessThanOrEqualTo(667 - keyboardInset),
        );
        expect(tester.takeException(), isNull);
      }

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      authController.tokenManager.dispose();
    }
  });

  testWidgets('create-account form requires terms before continuing', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      AppConfig.hasCompletedIntroKey: true,
    });
    tester.view.physicalSize = const Size(430, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final authController = _SignedOutAuthController();
    await authController.restoreSession();
    await authController.completeIntro();
    final focusTimerController = FocusTimerController();
    final router = AppRouter.create(authController: authController);
    addTearDown(router.dispose);
    addTearDown(authController.tokenManager.dispose);
    addTearDown(focusTimerController.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authControllerProvider.overrideWith((ref) => authController),
        ],
        child: FocusTimerScope(
          controller: focusTimerController,
          child: MaterialApp.router(
            theme: AppTheme.light,
            routerConfig: router,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(SignInScreen), findsOneWidget);

    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();
    expect(find.byType(CreateAccountScreen), findsOneWidget);
    expect(find.byType(AuthBackButton), findsOneWidget);

    tester.widget<AuthPromptLink>(find.byType(AuthPromptLink)).onTap();
    await tester.pumpAndSettle();
    expect(find.byType(SignInScreen), findsOneWidget);

    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();
    expect(find.byType(CreateAccountScreen), findsOneWidget);

    await tester.tap(find.widgetWithText(AppButton, 'Create account'));
    await tester.pumpAndSettle();

    expect(find.byType(CreateAccountScreen), findsOneWidget);
    expect(
      find.text('Accept the terms and privacy policy to continue.'),
      findsOneWidget,
    );
    final termsRowTopLeft = tester.getTopLeft(find.byType(AuthTermsRow));
    await tester.tapAt(termsRowTopLeft + const Offset(8, 8));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.widgetWithText(AppButton, 'Create account'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(AppButton, 'Create account'));
    await tester.pumpAndSettle();

    expect(find.byType(CreateAccountScreen), findsOneWidget);
    expect(find.text('This field is required.'), findsNWidgets(2));
    expect(find.text('Enter your email.'), findsOneWidget);
  });
}

class _SignedOutAuthController extends AuthController {
  _SignedOutAuthController({AuthRepository? repository})
    : super(
        repository: repository ?? _NoopAuthRepository(),
        tokenManager: TokenManagerService(),
      );

  @override
  AuthStatus get status => AuthStatus.signedOut;
}

class _PendingLoginRepository implements AuthRepository {
  final Completer<void> loginCompleter = Completer<void>();
  int loginCalls = 0;

  @override
  Future<void> login({required String email, required String password}) {
    loginCalls++;
    return loginCompleter.future;
  }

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
  Future<void> requestPasswordReset({required String email}) async {}

  @override
  Future<void> refresh() async {}
}

class _NoopAuthRepository implements AuthRepository {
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
  Future<void> requestPasswordReset({required String email}) async {}

  @override
  Future<void> refresh() async {}
}
