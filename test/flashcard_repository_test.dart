import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:vide/features/flashcards/flashcard_model.dart';
import 'package:vide/features/flashcards/flashcard_repository.dart';
import 'package:vide/services/app_storage_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('saves cards locally and restores their status', () async {
    final repository = LocalFlashcardRepository(
      storage: AppStorageService(),
    );
    final card = Flashcard.create(
      front: 'Mitosis',
      back: 'Cell division that produces two identical daughter cells.',
    );

    await repository.addCard(card);
    await repository.updateCard(
      card.copyWith(status: FlashcardStatus.mastered),
    );

    final restored = await LocalFlashcardRepository(
      storage: AppStorageService(),
    ).loadCards();

    expect(restored, hasLength(1));
    expect(restored.single.front, 'Mitosis');
    expect(restored.single.back, contains('daughter cells'));
    expect(restored.single.status, FlashcardStatus.mastered);
  });

  test('new cards start in needs-review state and trim entered text', () {
    final card = Flashcard.create(front: '  Term  ', back: '  Definition  ');

    expect(card.front, 'Term');
    expect(card.back, 'Definition');
    expect(card.status, FlashcardStatus.needsReview);
  });
}
