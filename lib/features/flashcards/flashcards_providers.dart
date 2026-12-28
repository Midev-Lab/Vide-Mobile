import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:vide/features/flashcards/flashcard_model.dart';
import 'package:vide/features/flashcards/flashcard_repository.dart';
import 'package:vide/services/app_storage_service.dart';

final flashcardRepositoryProvider = Provider<FlashcardRepository>(
  (ref) => LocalFlashcardRepository(storage: AppStorageService()),
);

final flashcardsProvider = FutureProvider<List<Flashcard>>(
  (ref) => ref.watch(flashcardRepositoryProvider).loadCards(),
);
