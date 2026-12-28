import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:vide/models/chat_session_model.dart';
import 'package:vide/models/chat_message_model.dart';
import 'package:vide/services/chat_service.dart';
import 'package:vide/services/title_generator_service.dart';
import 'package:vide/providers/chat_session_controller.dart';

void main() {
  test(
    'greetings create a session but defer naming until a topic is sent',
    () async {
      final controller = ChatSessionController(
        chatService: _ImmediateChatService(),
      );

      expect(controller.sessions, isEmpty);
      expect(controller.activeSession, isNull);

      controller.sendMessage('  hello  ');

      expect(controller.sessions, hasLength(1));
      expect(
        controller.activeSession?.title,
        ChatSessionModel.placeholderTitle,
      );
      expect(controller.activeSession?.messages.single.text, 'hello');

      await Future<void>.delayed(Duration.zero);
      expect(
        controller.activeSession?.title,
        ChatSessionModel.placeholderTitle,
      );

      controller.sendMessage('Hi, can you explain data structures?');
      await Future<void>.delayed(Duration.zero);

      expect(controller.activeSession?.title, 'Data Structures');
    },
  );

  test('a manual rename is not replaced by later generated titles', () async {
    final controller = ChatSessionController(
      chatService: _ImmediateChatService(),
    );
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
      chatService: _ImmediateChatService(),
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
      const generator = LocalTitleGeneratorService();
      final controller = ChatSessionController(
        chatService: _ImmediateChatService(),
      );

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
          ChatSessionModel.placeholderTitle,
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

  test('queues replies for one-word, long, and consecutive messages', () async {
    final service = _ImmediateChatService();
    final controller = ChatSessionController(chatService: service);
    final longMessage = 'x' * 1200;

    controller.sendMessage('Hello');
    controller.sendMessage(longMessage);
    controller.sendMessage('Third message');
    await Future<void>.delayed(Duration.zero);

    final messages = controller.activeSession!.messages;
    expect(
      messages
          .where((message) => message.role == ChatMessageRole.user)
          .map((message) => message.text),
      ['Hello', longMessage, 'Third message'],
    );
    expect(
      messages.where((message) => message.role == ChatMessageRole.assistant),
      hasLength(3),
    );
    expect(service.prompts, ['Hello', longMessage, 'Third message']);
    expect(controller.isTyping, isFalse);
  });

  test(
    'assistant reactions are mutually exclusive and can be cleared',
    () async {
      final controller = ChatSessionController(
        chatService: _ImmediateChatService(),
      );
      controller.sendMessage('Explain this');
      await Future<void>.delayed(Duration.zero);

      final session = controller.activeSession!;
      final assistant = session.messages.last;
      controller.toggleReaction(
        session.id,
        assistant.id,
        ChatMessageReaction.liked,
      );
      expect(
        controller.activeSession!.messages.last.reaction,
        ChatMessageReaction.liked,
      );

      controller.toggleReaction(
        session.id,
        assistant.id,
        ChatMessageReaction.disliked,
      );
      expect(
        controller.activeSession!.messages.last.reaction,
        ChatMessageReaction.disliked,
      );

      controller.toggleReaction(
        session.id,
        assistant.id,
        ChatMessageReaction.disliked,
      );
      expect(
        controller.activeSession!.messages.last.reaction,
        ChatMessageReaction.none,
      );
    },
  );
}

class _PendingTitleGenerator implements TitleGeneratorService {
  const _PendingTitleGenerator(this.result);

  final Future<String?> result;

  @override
  Future<String?> generateTitle(String message) => result;
}

class _ImmediateChatService implements ChatService {
  final List<String> prompts = [];

  @override
  Future<String> generateReply(String userMessage) async {
    prompts.add(userMessage);
    return 'Reply to ${userMessage.length} characters';
  }
}
