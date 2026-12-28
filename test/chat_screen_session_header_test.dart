import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:vide/widgets/dashboard_header.dart';
import 'package:vide/theme.dart';
import 'package:vide/screens/chat_screen.dart';
import 'package:vide/providers/chat_session_controller.dart';
import 'package:vide/widgets/chat_composer.dart';
import 'package:vide/providers/focus_timer_controller.dart';
import 'package:vide/widgets/focus_timer_header_control.dart';
import 'package:vide/models/chat_message_model.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';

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

  testWidgets('wraps long user messages and renders Markdown responses', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    ChatSessionController.instance.clear();
    final timerController = FocusTimerController();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        builder: (context, child) =>
            FocusTimerHost(controller: timerController, child: child!),
        home: const ChatScreen(),
      ),
    );
    await tester.pumpAndSettle();

    Future<void> send(String text) async {
      await tester.enterText(find.byType(TextField), text);
      tester.widget<ChatComposer>(find.byType(ChatComposer)).onSend!.call();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
    }

    await send('Hi');
    expect(find.byType(MarkdownBody), findsOneWidget);
    expect(find.byTooltip('Copy'), findsOneWidget);
    expect(find.byTooltip('Regenerate'), findsOneWidget);
    final copyRect = tester.getRect(
      find.byKey(const ValueKey('chat-response-action-Copy')),
    );
    final likeRect = tester.getRect(
      find.byKey(const ValueKey('chat-response-action-Like')),
    );
    final dislikeRect = tester.getRect(
      find.byKey(const ValueKey('chat-response-action-Dislike')),
    );
    final regenerateRect = tester.getRect(
      find.byKey(const ValueKey('chat-response-action-Regenerate')),
    );
    final saveCardRect = tester.getRect(
      find.byKey(const ValueKey('chat-response-pill-Save card')),
    );
    final quickCheckRect = tester.getRect(
      find.byKey(const ValueKey('chat-response-pill-Quick check')),
    );
    expect(copyRect.width, AppSizes.chatResponseActionSize);
    expect(copyRect.height, AppSizes.chatResponseActionSize);
    expect(likeRect.left - copyRect.right, 0);
    expect(dislikeRect.left - likeRect.right, 0);
    expect(regenerateRect.left - dislikeRect.right, 0);
    expect(saveCardRect.left - regenerateRect.right, AppSpacing.space8);
    expect(quickCheckRect.left - saveCardRect.right, AppSpacing.space6);
    expect(saveCardRect.height, closeTo(30, 3));

    final shortMessage = ChatSessionController.instance.activeSession!.messages
        .firstWhere((message) => message.role == ChatMessageRole.user);
    final shortBubble = find.byKey(
      ValueKey('chat-user-message-${shortMessage.id}'),
    );
    final shortWidth = tester.getSize(shortBubble).width;
    expect(shortWidth, lessThan(120));

    final longText = 'https://example.com/${'x' * 1200}';
    await send(longText);
    final session = ChatSessionController.instance.activeSession!;
    final longMessage = session.messages.lastWhere(
      (message) =>
          message.role == ChatMessageRole.user && message.text == longText,
    );
    final longBubble = find.byKey(
      ValueKey('chat-user-message-${longMessage.id}'),
    );
    final bubbleSize = tester.getSize(longBubble);
    expect(
      bubbleSize.width,
      lessThanOrEqualTo(
        tester.view.physicalSize.width /
                tester.view.devicePixelRatio *
                AppSizes.chatUserBubbleMaxWidthFactor +
            1,
      ),
    );
    expect(bubbleSize.height, greaterThan(shortWidth / 2));
    expect(tester.takeException(), isNull);
  });
}
