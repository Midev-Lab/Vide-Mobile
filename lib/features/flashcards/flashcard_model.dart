enum FlashcardStatus { needsReview, mastered }

class Flashcard {
  const Flashcard({
    required this.id,
    required this.front,
    required this.back,
    required this.status,
    required this.createdAt,
  });

  factory Flashcard.create({
    required String front,
    required String back,
    DateTime? createdAt,
  }) {
    final created = createdAt ?? DateTime.now();
    return Flashcard(
      id: created.microsecondsSinceEpoch.toString(),
      front: front.trim(),
      back: back.trim(),
      status: FlashcardStatus.needsReview,
      createdAt: created,
    );
  }

  factory Flashcard.fromJson(Object? json) {
    if (json is! Map<String, dynamic>) {
      throw const FormatException('Flashcard data must be an object.');
    }

    final id = json['id'];
    final front = json['front'];
    final back = json['back'];
    final statusValue = json['status'];
    final createdAtValue = json['createdAt'];
    if (id is! String ||
        id.isEmpty ||
        front is! String ||
        back is! String ||
        createdAtValue is! int) {
      throw const FormatException('Flashcard data is incomplete.');
    }

    final status = switch (statusValue) {
      'needsReview' => FlashcardStatus.needsReview,
      'mastered' => FlashcardStatus.mastered,
      _ => throw const FormatException('Flashcard status is invalid.'),
    };

    return Flashcard(
      id: id,
      front: front,
      back: back,
      status: status,
      createdAt: DateTime.fromMillisecondsSinceEpoch(createdAtValue),
    );
  }

  final String id;
  final String front;
  final String back;
  final FlashcardStatus status;
  final DateTime createdAt;

  Flashcard copyWith({
    String? front,
    String? back,
    FlashcardStatus? status,
  }) {
    return Flashcard(
      id: id,
      front: front ?? this.front,
      back: back ?? this.back,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }

  Map<String, Object> toJson() => {
    'id': id,
    'front': front,
    'back': back,
    'status': status.name,
    'createdAt': createdAt.millisecondsSinceEpoch,
  };
}
