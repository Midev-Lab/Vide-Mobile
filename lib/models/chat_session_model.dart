import 'package:vide/models/chat_message_model.dart';

class ChatSessionModel {
  const ChatSessionModel({
    required this.id,
    required this.title,
    required this.messages,
    required this.createdAt,
    this.isManuallyNamed = false,
  });

  static const placeholderTitle = 'New study session';

  final String id;
  final String title;
  final List<ChatMessageModel> messages;
  final DateTime createdAt;
  final bool isManuallyNamed;

  ChatSessionModel copyWith({
    String? title,
    List<ChatMessageModel>? messages,
    bool? isManuallyNamed,
  }) {
    return ChatSessionModel(
      id: id,
      title: title ?? this.title,
      messages: messages ?? this.messages,
      createdAt: createdAt,
      isManuallyNamed: isManuallyNamed ?? this.isManuallyNamed,
    );
  }
}
