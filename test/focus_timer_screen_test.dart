import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:vide/features/focus_timer/focus_timer_stats_providers.dart';
import 'package:vide/features/focus_timer/focus_timer_stats_repository.dart';
import 'package:vide/features/focus_timer/screens/focus_timer/focus_timer_screen.dart';
import 'package:vide/providers/focus_timer_controller.dart';
import 'package:vide/services/app_storage_service.dart';
import 'package:vide/theme.dart';
import 'package:vide/widgets/app_pressable.dart';
import 'package:vide/widgets/focus_timer_header_control.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('fits a small phone and controls the shared timer', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = FocusTimerController(storage: AppStorageService());
    await controller.restore();
    addTearDown(controller.dispose);
    final repository = LocalFocusTimerStatsRepository(
      storage: AppStorageService(),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          focusTimerStatsRepositoryProvider.overrideWithValue(repository),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          home: FocusTimerScope(
            controller: controller,
            child: Column(
              children: [
                const SizedBox(
                  height: AppSizes.headerHeight,
                  child: Center(child: FocusTimerHeaderControl()),
                ),
                const Expanded(child: FocusTimerScreen()),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Focus Timer'), findsNWidgets(2));
    expect(find.text('Ready to Study'), findsOneWidget);
    expect(find.text('25:00'), findsOneWidget);
    expect(find.text('25 MIN SESSION'), findsOneWidget);
    expect(
      find.text(
        'Interleaving: mix related exam topics rather than '
        'spending 4 hours on a single formula.',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(find.text('Quick sprint'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quick sprint'));
    await tester.pump();
    expect(find.text('15 minutes'), findsOneWidget);

    await tester.ensureVisible(find.text('15 minutes'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Increase focus duration'));
    await tester.pump();
    expect(find.text('20 minutes'), findsOneWidget);

    await tester.ensureVisible(find.text('Start Focus'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start Focus'));
    await tester.pump();
    expect(controller.state, FocusTimerState.running);
    expect(find.text('Focusing'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('focus-timer-running-dot')),
      findsOneWidget,
    );
    expect(
      tester
          .widget<AppPressable>(find.byKey(const ValueKey('focus-preset-15')))
          .onTap,
      isNull,
    );

    await tester.ensureVisible(find.text('Pause'));
    await tester.pump();
    await tester.tap(find.text('Pause'));
    await tester.pump();
    expect(controller.state, FocusTimerState.paused);
    expect(find.text('Paused'), findsOneWidget);

    await tester.ensureVisible(find.text('Reset'));
    await tester.pump();
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();
    expect(controller.state, FocusTimerState.idle);
    expect(find.text('Ready to Study'), findsOneWidget);
    expect((await repository.loadStats()).completedSprints, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('uses theme colors in dark mode', (tester) async {
    final controller = FocusTimerController(storage: AppStorageService());
    await controller.restore();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          focusTimerStatsRepositoryProvider.overrideWithValue(
            LocalFocusTimerStatsRepository(storage: AppStorageService()),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: ThemeMode.dark,
          home: FocusTimerScope(
            controller: controller,
            child: const FocusTimerScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      Theme.of(tester.element(find.byType(FocusTimerScreen))).brightness,
      Brightness.dark,
    );
    expect(find.text('Ready to Study'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
