class ChatMessage {
  const ChatMessage({required this.text, required this.createdAt});

  final String text;
  final DateTime createdAt;
}

class ChatSession {
  const ChatSession({
    required this.id,
    required this.title,
    required this.messages,
    required this.createdAt,
    this.isManuallyNamed = false,
  });

  static const placeholderTitle = 'New study session';

  final String id;
  final String title;
  final List<ChatMessage> messages;
  final DateTime createdAt;
  final bool isManuallyNamed;

  ChatSession copyWith({
    String? title,
    List<ChatMessage>? messages,
    bool? isManuallyNamed,
  }) {
    return ChatSession(
      id: id,
      title: title ?? this.title,
      messages: messages ?? this.messages,
      createdAt: createdAt,
      isManuallyNamed: isManuallyNamed ?? this.isManuallyNamed,
    );
  }
}
