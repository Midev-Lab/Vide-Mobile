enum ChatMessageRole { user, assistant }

enum ChatMessageReaction { none, liked, disliked }

class ChatMessageModel {
  const ChatMessageModel({
    required this.text,
    required this.createdAt,
    this.id = '',
    this.role = ChatMessageRole.user,
    this.reaction = ChatMessageReaction.none,
    this.isError = false,
  });

  final String id;
  final String text;
  final DateTime createdAt;
  final ChatMessageRole role;
  final ChatMessageReaction reaction;
  final bool isError;

  ChatMessageModel copyWith({
    String? text,
    ChatMessageRole? role,
    ChatMessageReaction? reaction,
    bool? isError,
  }) {
    return ChatMessageModel(
      id: id,
      text: text ?? this.text,
      createdAt: createdAt,
      role: role ?? this.role,
      reaction: reaction ?? this.reaction,
      isError: isError ?? this.isError,
    );
  }
}
