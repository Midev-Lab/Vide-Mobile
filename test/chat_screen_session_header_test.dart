import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:vide/app/widgets/dashboard_header.dart';
import 'package:vide/core/theme/app_theme.dart';
import 'package:vide/features/chat/screens/chat_screen.dart';
import 'package:vide/features/chat/state/chat_session_controller.dart';
import 'package:vide/features/chat/widgets/chat_composer.dart';
import 'package:vide/features/focus/state/focus_timer_controller.dart';
import 'package:vide/features/focus/widgets/focus_timer_header_control.dart';

void main() {
  testWidgets(
    'header stays visible and reveals session details after a message',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      ChatSessionController.instance.startNewSession();
      final timerController = FocusTimerController();
      final messengerKey = GlobalKey<ScaffoldMessengerState>();
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          scaffoldMessengerKey: messengerKey,
          builder: (context, child) =>
              FocusTimerHost(controller: timerController, child: child!),
          home: const ChatScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(DashboardHeader), findsOneWidget);
      expect(find.byType(HeaderIcon), findsOneWidget);
      expect(find.byType(FocusTimerHeaderControl), findsOneWidget);
      final emptyHeaderHeight = tester
          .getSize(find.byType(DashboardHeader))
          .height;
      expect(emptyHeaderHeight, greaterThan(0));
      expect(find.text('New study session'), findsNothing);
      expect(find.text('Osogbo (UNIOSUN): 29°C'), findsNothing);
      expect(
        find.byKey(const ValueKey('dashboard-header-timer-slot')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey(FocusTimerState.idle)), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'hi');
      await tester.pump();
      tester.widget<ChatComposer>(find.byType(ChatComposer)).onSend!.call();
      await tester.pumpAndSettle();

      expect(find.byType(DashboardHeader), findsOneWidget);
      expect(find.byType(FocusTimerHeaderControl), findsOneWidget);
      expect(
        tester.getSize(find.byType(DashboardHeader)).height,
        emptyHeaderHeight,
      );
      expect(find.text('New study session'), findsOneWidget);
      expect(find.text('Osogbo (UNIOSUN): 29°C'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('dashboard-header-timer-slot')),
        findsOneWidget,
      );
      expect(find.text('hi'), findsOneWidget);
    },
  );
}
