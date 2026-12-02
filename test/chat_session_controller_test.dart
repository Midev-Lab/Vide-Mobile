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

      expect(controller.activeSession?.title, 'Data Structures Revision');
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

  test('local fallback strips greeting and filler words', () async {
    const generator = LocalTitleGenerator();

    expect(await generator.generateTitle('Good morning, hello!'), isNull);
    expect(
      await generator.generateTitle(
        'Good morning, can you help me with computer science?',
      ),
      'Computer Science Revision',
    );
  });
}

class _PendingTitleGenerator implements TitleGenerator {
  const _PendingTitleGenerator(this.result);

  final Future<String?> result;

  @override
  Future<String?> generateTitle(String message) => result;
}
