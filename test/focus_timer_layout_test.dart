import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:vide/widgets/dashboard_header.dart';
import 'package:vide/theme.dart';
import 'package:vide/providers/focus_timer_controller.dart';
import 'package:vide/widgets/focus_timer_control_card.dart';
import 'package:vide/widgets/focus_timer_header_control.dart';
import 'package:vide/widgets/focus_timer_popover.dart';
import 'package:vide/widgets/app_pressable.dart';

void main() {
  testWidgets('focus timer popover fits 320px at 1.3 text scale', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 812);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});

    final controller = FocusTimerController();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: const TextScaler.linear(1.3)),
          child: FocusTimerHost(controller: controller, child: child!),
        ),
        home: const Scaffold(
          body: Column(
            children: [
              DashboardHeader(title: 'New study session', subtitle: 'Today'),
              Expanded(child: SizedBox.expand()),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.byType(FocusTimerHeaderControl), findsOneWidget);
    expect(find.byKey(const ValueKey(FocusTimerState.idle)), findsOneWidget);
    await tester.tap(find.byType(FocusTimerHeaderControl));
    await tester.pump();
    await tester.pump(AppMotion.focusPopoverOpenDuration);

    expect(find.text('Focus session'), findsOneWidget);
    expect(find.text('25 min'), findsOneWidget);
    expect(find.text('Locked in'), findsOneWidget);
    expect(find.text('Start focus'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Start focus'));
    await tester.pump();
    await tester.pump(AppMotion.focusPopoverOpenDuration);

    expect(controller.state, FocusTimerState.running);
    expect(find.byKey(const ValueKey('focus-timer-running-dot')), findsWidgets);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byType(FocusTimerHeaderControl));
    await tester.pump();
    expect(controller.state, FocusTimerState.running);
    expect(find.byType(FocusTimerControlCard), findsOneWidget);
    expect(find.text('25:00'), findsNWidgets(2));
    expect(find.text('Pause'), findsOneWidget);
    expect(find.text('End session'), findsOneWidget);
    final pillRect = tester.getRect(
      find.byKey(const ValueKey(FocusTimerState.running)).first,
    );
    final cardRect = tester.getRect(find.byType(FocusTimerControlCard));
    expect(cardRect.top, greaterThan(pillRect.bottom));
    expect(cardRect.width, lessThanOrEqualTo(AppSizes.focusPopoverMaxWidth));
    expect(
      cardRect.left,
      greaterThanOrEqualTo(AppSizes.focusSessionCardSideMargin),
    );
    expect(
      cardRect.right,
      lessThanOrEqualTo(
        tester.view.physicalSize.width / tester.view.devicePixelRatio -
            AppSizes.focusSessionCardSideMargin,
      ),
    );
    expect(
      tester.getSize(find.byType(AppPressable).first).height,
      AppSizes.focusSessionButtonHeight,
    );

    await tester.tap(find.text('Pause'));
    await tester.pump();
    expect(controller.state, FocusTimerState.paused);
    expect(find.byType(FocusTimerControlCard), findsNothing);
    expect(find.byIcon(AppIcons.pause), findsOneWidget);

    await tester.tap(find.byType(FocusTimerHeaderControl));
    await tester.pump();
    expect(find.text('Resume'), findsOneWidget);
    await tester.tap(find.text('Resume'));
    await tester.pump();
    expect(controller.state, FocusTimerState.running);

    await tester.tap(find.byType(FocusTimerHeaderControl));
    await tester.pump();
    await tester.tap(find.text('End session'));
    await tester.pump();
    expect(find.text('End this focus session?'), findsOneWidget);
    final dialogSurface = find.descendant(
      of: find.byType(Dialog),
      matching: find.byType(Material),
    );
    final dialogRect = tester.getRect(dialogSurface.first);
    final dialogWidth =
        tester.view.physicalSize.width / tester.view.devicePixelRatio;
    expect(
      dialogRect.width,
      lessThanOrEqualTo(
        dialogWidth - AppSpacing.space24 * 2 < AppSizes.focusDialogMaxWidth
            ? dialogWidth - AppSpacing.space24 * 2
            : AppSizes.focusDialogMaxWidth,
      ),
    );
    final dialogButtons = find.descendant(
      of: find.byType(Dialog),
      matching: find.byType(AppPressable),
    );
    expect(dialogButtons, findsNWidgets(2));
    final cancelButtonRect = tester.getRect(dialogButtons.first);
    final endButtonRect = tester.getRect(dialogButtons.last);
    expect(cancelButtonRect.height, AppSizes.focusSessionButtonHeight);
    expect(endButtonRect.height, AppSizes.focusSessionButtonHeight);
    expect(endButtonRect.left - cancelButtonRect.right, AppSpacing.space12);
    await tester.tap(find.text('Cancel'));
    await tester.pump();
    expect(controller.state, FocusTimerState.running);
    expect(find.byType(FocusTimerControlCard), findsNothing);

    await tester.tap(find.byType(FocusTimerHeaderControl));
    await tester.pump();
    expect(find.byType(FocusTimerControlCard), findsOneWidget);
    await tester.tapAt(const Offset(8, 8));
    await tester.pump();
    expect(find.byType(FocusTimerControlCard), findsNothing);

    await tester.tap(find.byType(FocusTimerHeaderControl));
    await tester.pump();
    await tester.tap(find.text('End session'));
    await tester.pump();
    await tester.tap(find.text('End'));
    await tester.pump();
    expect(controller.state, FocusTimerState.idle);
    expect(find.byKey(const ValueKey(FocusTimerState.idle)), findsWidgets);

    await tester.tap(find.byType(FocusTimerHeaderControl));
    await tester.pump();
    expect(find.text('Start focus'), findsOneWidget);
    await tester.tapAt(const Offset(8, 8));
    await tester.pump();
    expect(find.text('Start focus'), findsNothing);

    await tester.tap(find.byType(FocusTimerHeaderControl));
    await tester.pump();
    await tester.tap(find.text('Start focus'));
    await tester.pump();
    await tester.pump(AppMotion.focusPopoverOpenDuration);
    await tester.longPress(find.byType(FocusTimerHeaderControl));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('End this focus session?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pump();
    expect(controller.state, FocusTimerState.running);
  });

  testWidgets('duration slider snaps and exact input is validated', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final controller = FocusTimerController();
    await controller.restore();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: AppSizes.focusPopoverMaxWidth,
              child: FocusTimerPopover(controller: controller, onStart: () {}),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    final slider = find.bySemanticsLabel('Focus session length');
    final sliderRect = tester.getRect(slider);
    await tester.tapAt(
      Offset(sliderRect.left + sliderRect.width / 2, sliderRect.center.dy),
    );
    await tester.pump();
    expect(controller.selectedMinutes, 65);
    expect(controller.selectedMinutes % FocusTimerController.minuteStep, 0);
    expect(find.text('Monk mode'), findsOneWidget);

    await tester.tap(find.text('65 min'));
    await tester.pump();
    await tester.enterText(find.byType(TextField), '181');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(controller.selectedMinutes, 65);
    expect(find.text('Enter a value from 1 to 180 minutes'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '37');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(controller.selectedMinutes, 37);
    expect(find.text('Locked in'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    controller.dispose();
  });

  testWidgets('expired focus session returns to the idle timer button', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    var now = DateTime(2026, 11, 26, 10);
    final controller = FocusTimerController(clock: () => now);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        builder: (context, child) =>
            FocusTimerHost(controller: controller, child: child!),
        home: const Scaffold(
          body: Column(
            children: [
              DashboardHeader(title: 'New study session', subtitle: 'Today'),
              Expanded(child: SizedBox.expand()),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    unawaited(controller.start());
    await tester.pump();

    now = now.add(const Duration(minutes: 26));
    controller.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await tester.pump();

    expect(controller.state, FocusTimerState.finished);
    expect(find.byKey(const ValueKey(FocusTimerState.idle)), findsOneWidget);
    expect(find.text('Focus session complete'), findsNothing);

    await tester.pump(AppMotion.focusFinishNoticeDuration);
    expect(controller.state, FocusTimerState.idle);
  });
}
