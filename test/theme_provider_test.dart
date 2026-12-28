import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:vide/providers/theme_provider.dart';
import 'package:vide/theme.dart';
import 'package:vide/widgets/app_icon.dart';
import 'package:vide/widgets/app_sidebar.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('defaults to light and restores the saved theme mode', () async {
    final themeController = ThemeProvider();
    expect(themeController.mode, ThemeMode.light);

    final preferences = await SharedPreferences.getInstance();
    await preferences.setString('vide_theme_mode', ThemeMode.dark.name);
    await themeController.loadFromPrefs();

    expect(themeController.mode, ThemeMode.dark);
    themeController.dispose();
  });

  test('toggle changes mode and persists the selection', () async {
    final themeController = ThemeProvider();

    await themeController.toggle();

    expect(themeController.mode, ThemeMode.dark);
    expect(
      (await SharedPreferences.getInstance()).getString('vide_theme_mode'),
      ThemeMode.dark.name,
    );
    themeController.dispose();
  });

  testWidgets('drawer toggle updates app brightness and current-state icon', (
    tester,
  ) async {
    final themeController = ThemeProvider();
    await themeController.loadFromPrefs();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          themeControllerProvider.overrideWith((ref) => themeController),
        ],
        child: Consumer(
          builder: (context, ref, child) {
            final mode = ref.watch(themeControllerProvider).mode;
            return MaterialApp(
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: mode,
              home: Scaffold(
                body: SizedBox(
                  width: 300,
                  child: AppSidebar(
                    width: 300,
                    currentPath: '/chat',
                    userName: 'VIDE',
                    onClose: () {},
                    onOpenChat: () {},
                    onOpenSession: (_) {},
                    onNewStudy: () {},
                    onSignOut: () {},
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('V'));
    await tester.pumpAndSettle();
    expect(find.text('Dark theme'), findsOneWidget);
    expect(_findAppIcon(AppIcons.sun), findsOneWidget);

    await tester.tap(find.text('Dark theme'));
    await tester.pumpAndSettle();
    expect(themeController.mode, ThemeMode.dark);
    expect(
      Theme.of(tester.element(find.text('Recents'))).brightness,
      Brightness.dark,
    );

    await tester.tap(find.text('V'));
    await tester.pumpAndSettle();
    expect(find.text('Light theme'), findsOneWidget);
    expect(_findAppIcon(AppIcons.moon), findsOneWidget);
  });
}

Finder _findAppIcon(IconData icon) => find.byWidgetPredicate(
  (widget) => widget is AppIcon && widget.icon == icon,
);
