import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:vide/features/chat/data/models/chat_session.dart';
import 'package:vide/features/chat/data/services/title_generator.dart';
import 'package:vide/features/chat/state/chat_session_controller.dart';

void main() {
  test(
    'greetings create a session but defer naming until a topic is sent',
    () async {
      final controller = ChatSessionController();

      expect(controller.sessions, isEmpty);
      expect(controller.activeSession, isNull);

      controller.sendMessage('  hello  ');

      expect(controller.sessions, hasLength(1));
      expect(controller.activeSession?.title, ChatSession.placeholderTitle);
      expect(controller.activeSession?.messages.single.text, 'hello');

      await Future<void>.delayed(Duration.zero);
      expect(controller.activeSession?.title, ChatSession.placeholderTitle);

      controller.sendMessage('Hi, can you explain data structures?');
      await Future<void>.delayed(Duration.zero);

      expect(controller.activeSession?.title, 'Data Structures');
    },
  );

  test('a manual rename is not replaced by later generated titles', () async {
    final controller = ChatSessionController();
    controller.sendMessage('Explain photosynthesis');
    await Future<void>.delayed(Duration.zero);
    final sessionId = controller.activeSession!.id;

    controller.renameSession(sessionId, 'My biology notes');
    controller.sendMessage('Now explain cellular respiration');
    await Future<void>.delayed(Duration.zero);

    expect(controller.activeSession?.title, 'My biology notes');
    expect(controller.activeSession?.isManuallyNamed, isTrue);
  });

  test('manual rename wins over an in-flight title generation', () async {
    final titleCompleter = Completer<String?>();
    final controller = ChatSessionController(
      titleGenerator: _PendingTitleGenerator(titleCompleter.future),
    );
    controller.sendMessage('Explain photosynthesis');
    final sessionId = controller.activeSession!.id;

    controller.renameSession(sessionId, 'My biology notes');
    titleCompleter.complete('Photosynthesis Study Session');
    await Future<void>.delayed(Duration.zero);

    expect(controller.activeSession?.title, 'My biology notes');
  });

  test(
    'short filler messages defer naming until a real topic is sent',
    () async {
      const generator = LocalTitleGenerator();
      final controller = ChatSessionController();

      expect(await generator.generateTitle('Good morning, hello!'), isNull);
      expect(await generator.generateTitle('Alkenes'), 'Alkenes');
      expect(
        await generator.generateTitle(
          'Photosynthesis plant cells energy conversion biology',
        ),
        'Photosynthesis Plant Cells Energy Conversion',
      );
      for (final message in ['We', 'hi', 'hello', 'ok']) {
        expect(
          await generator.generateTitle(message),
          isNull,
          reason: '"$message" is filler-only',
        );
        controller.sendMessage(message);
        await Future<void>.delayed(Duration.zero);
        expect(
          controller.activeSession?.title,
          ChatSession.placeholderTitle,
          reason: '"$message" must not name the session',
        );
      }

      const topicMessage = 'Help me revise organic chemistry alkenes';
      expect(
        await generator.generateTitle(topicMessage),
        'Revise Organic Chemistry Alkenes',
      );
      controller.sendMessage(topicMessage);
      await Future<void>.delayed(Duration.zero);
      expect(
        controller.activeSession?.title,
        'Revise Organic Chemistry Alkenes',
      );

      controller.sendMessage('Now explain photosynthesis');
      await Future<void>.delayed(Duration.zero);
      expect(
        controller.activeSession?.title,
        'Revise Organic Chemistry Alkenes',
        reason: 'an automatically generated title is not replaced',
      );
    },
  );
}

class _PendingTitleGenerator implements TitleGenerator {
  const _PendingTitleGenerator(this.result);

  final Future<String?> result;

  @override
  Future<String?> generateTitle(String message) => result;
}
