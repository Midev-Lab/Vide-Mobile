abstract interface class ChatService {
  Future<String> generateReply(String userMessage);
}

// TODO: Replace this debug-only mock with the backend-backed chat service.
class MockChatService implements ChatService {
  const MockChatService({this.replyDelay = const Duration(seconds: 1)});

  final Duration replyDelay;

  @override
  Future<String> generateReply(String userMessage) async {
    await Future<void>.delayed(replyDelay);
    return '''
## Let's break it down

1. Start with the main idea and identify what you already know.
2. Connect it to a clear example, then explain the relationship in your own words.
3. Check your understanding with a quick question.

**Try this:** What is the one key idea you would remember from your question?
''';
  }
}
