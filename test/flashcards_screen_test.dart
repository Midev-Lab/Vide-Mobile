import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:vide/features/flashcards/flashcard_model.dart';
import 'package:vide/features/flashcards/flashcard_repository.dart';
import 'package:vide/features/flashcards/flashcards_providers.dart';
import 'package:vide/features/flashcards/screens/flashcards/flashcards_screen.dart';
import 'package:vide/services/app_storage_service.dart';
import 'package:vide/theme.dart';
import 'package:vide/widgets/app_button.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('empty state fits a small phone in light and dark themes', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final theme in [AppTheme.light, AppTheme.dark]) {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            flashcardRepositoryProvider.overrideWithValue(
              LocalFlashcardRepository(storage: AppStorageService()),
            ),
          ],
          child: MaterialApp(theme: theme, home: const FlashcardsScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Flash Card'), findsOneWidget);
      expect(find.text('Flashcards'), findsOneWidget);
      expect(find.text('No flashcards yet'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('creates a card and changes its review status', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repository = LocalFlashcardRepository(storage: AppStorageService());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [flashcardRepositoryProvider.overrideWithValue(repository)],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const FlashcardsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Add flashcard'));
    await tester.pumpAndSettle();
    final saveButton = find.widgetWithText(AppButton, 'Save');
    expect(tester.widget<AppButton>(saveButton).onPressed, isNull);

    await tester.enterText(find.byType(TextField).at(0), 'Term');
    await tester.enterText(find.byType(TextField).at(1), 'Definition');
    await tester.pumpAndSettle();
    expect(tester.widget<AppButton>(saveButton).onPressed, isNotNull);

    await tester.ensureVisible(saveButton);
    await tester.pumpAndSettle();
    await tester.tap(saveButton);
    await tester.pumpAndSettle();
    expect(find.text('Term'), findsOneWidget);
    expect(find.text('Needs review'), findsWidgets);

    final savedCard = (await repository.loadCards()).single;
    await tester.tap(find.byKey(ValueKey('flashcard-status-${savedCard.id}')));
    await tester.pumpAndSettle();
    expect(
      (await repository.loadCards()).single.status,
      FlashcardStatus.mastered,
    );
    expect(find.text('Mastered'), findsWidgets);
  });
}
