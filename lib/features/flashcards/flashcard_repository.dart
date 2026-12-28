import 'dart:convert';

import 'package:flutter/services.dart';

import 'package:vide/features/flashcards/flashcard_model.dart';
import 'package:vide/services/app_storage_service.dart';

abstract interface class FlashcardRepository {
  Future<List<Flashcard>> loadCards();

  Future<void> addCard(Flashcard card);

  Future<void> updateCard(Flashcard card);
}

class FlashcardStorageException implements Exception {
  const FlashcardStorageException(this.message);

  final String message;

  @override
  String toString() => message;
}

class LocalFlashcardRepository implements FlashcardRepository {
  LocalFlashcardRepository({required AppStorageService storage})
    : _storage = storage;

  static const _storageKey = 'vide.flashcards.v1';

  final AppStorageService _storage;

  @override
  Future<List<Flashcard>> loadCards() async {
    String? encoded;
    try {
      encoded = await _storage.getString(_storageKey);
    } on PlatformException {
      throw const FlashcardStorageException(
        'Flashcards could not be loaded from local storage.',
      );
    } on MissingPluginException {
      throw const FlashcardStorageException(
        'Flashcards could not be loaded from local storage.',
      );
    }
    if (encoded == null) return const [];

    final decoded = jsonDecode(encoded);
    if (decoded is! List) {
      throw const FormatException('Saved flashcards must be a list.');
    }

    final cards = decoded.map(Flashcard.fromJson).toList()
      ..sort((first, second) => second.createdAt.compareTo(first.createdAt));
    return List.unmodifiable(cards);
  }

  @override
  Future<void> addCard(Flashcard card) async {
    final cards = await loadCards();
    await _writeCards([card, ...cards]);
  }

  @override
  Future<void> updateCard(Flashcard card) async {
    final cards = await loadCards();
    final index = cards.indexWhere((saved) => saved.id == card.id);
    if (index < 0) {
      throw StateError('The flashcard no longer exists.');
    }
    final updatedCards = [...cards]..[index] = card;
    await _writeCards(updatedCards);
  }

  Future<void> _writeCards(List<Flashcard> cards) async {
    final encoded = jsonEncode(cards.map((card) => card.toJson()).toList());
    bool saved;
    try {
      saved = await _storage.setString(_storageKey, encoded);
    } on PlatformException {
      throw const FlashcardStorageException(
        'Flashcards could not be saved to local storage.',
      );
    } on MissingPluginException {
      throw const FlashcardStorageException(
        'Flashcards could not be saved to local storage.',
      );
    }
    if (!saved) {
      throw const FlashcardStorageException(
        'Flashcards could not be saved to local storage.',
      );
    }
  }
}
