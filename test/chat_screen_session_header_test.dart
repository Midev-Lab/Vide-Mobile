import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:vide/app/widgets/dashboard_header.dart';
import 'package:vide/core/theme/app_theme.dart';
import 'package:vide/features/chat/screens/chat_screen.dart';
import 'package:vide/features/chat/state/chat_session_controller.dart';
import 'package:vide/features/chat/widgets/chat_composer.dart';
import 'package:vide/features/focus/widgets/focus_timer_header_control.dart';

void main() {
  testWidgets('header is hidden until the first message is sent', (
    tester,
  ) async {
    ChatSessionController.instance.startNewSession();
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const ChatScreen()),
    );

    expect(find.byType(DashboardHeader), findsNothing);
    expect(find.text('Osogbo (UNIOSUN): 29°C'), findsNothing);

    await tester.enterText(find.byType(TextField), 'hi');
    await tester.pump();
    tester.widget<ChatComposer>(find.byType(ChatComposer)).onSend!.call();
    await tester.pumpAndSettle();

    expect(find.byType(DashboardHeader), findsOneWidget);
    expect(find.text('New study session'), findsOneWidget);
    expect(find.text('Osogbo (UNIOSUN): 29°C'), findsOneWidget);
    expect(find.text('hi'), findsOneWidget);
    expect(find.byType(FocusTimerHeaderControl), findsNothing);
  });
}
