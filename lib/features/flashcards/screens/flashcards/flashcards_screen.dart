import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:vide/features/flashcards/flashcard_model.dart';
import 'package:vide/features/flashcards/flashcard_repository.dart';
import 'package:vide/features/flashcards/flashcards_providers.dart';
import 'package:vide/features/flashcards/flashcards_weather_provider.dart';
import 'package:vide/features/flashcards/screens/flashcards/widgets/flashcard_editor_sheet.dart';
import 'package:vide/theme.dart';
import 'package:vide/widgets/app_draggable_sheet.dart';
import 'package:vide/widgets/app_icon.dart';
import 'package:vide/widgets/app_pressable.dart';
import 'package:vide/widgets/app_shell.dart';
import 'package:vide/widgets/dashboard_header.dart';

enum _FlashcardFilter { all, needsReview, mastered }

class FlashcardsScreen extends ConsumerStatefulWidget {
  const FlashcardsScreen({super.key});

  @override
  ConsumerState<FlashcardsScreen> createState() => _FlashcardsScreenState();
}

class _FlashcardsScreenState extends ConsumerState<FlashcardsScreen> {
  _FlashcardFilter _selectedFilter = _FlashcardFilter.all;
  final Set<String> _revealedCardIds = {};

  Future<void> _openEditor() async {
    final colors = AppColors.of(context);
    await showAppSheet<void>(
      context: context,
      header: Text(
        'New flashcard',
        style: AppTextStyles.attachSheetTitle.copyWith(color: colors.ink),
      ),
      bodyBuilder: (sheetContext, _) => FlashcardEditorSheet(
        onSave: (front, back) async {
          final repository = ref.read(flashcardRepositoryProvider);
          await repository.addCard(Flashcard.create(front: front, back: back));
          ref.invalidate(flashcardsProvider);
          if (sheetContext.mounted) Navigator.of(sheetContext).pop();
        },
      ),
    );
  }

  Future<void> _updateStatus(
    Flashcard card,
    FlashcardStatus status,
  ) async {
    try {
      await ref
          .read(flashcardRepositoryProvider)
          .updateCard(card.copyWith(status: status));
      if (mounted) ref.invalidate(flashcardsProvider);
    } on FlashcardStorageException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    } on FormatException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Saved flashcards could not be read.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final weather = ref.watch(flashcardsWeatherProvider);
    final cardsState = ref.watch(flashcardsProvider);

    return Scaffold(
      backgroundColor: colors.background,
      body: Column(
        children: [
          _FlashcardsHeader(
            weather: weather,
            onMenuTap: () => AppShell.openDrawer(context),
            onAddTap: _openEditor,
          ),
          Container(
            height: AppSizes.focusPopoverBorderWidth,
            color: colors.line,
          ),
          Expanded(
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.space24,
                  AppSpacing.space20,
                  AppSpacing.space24,
                  0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Flashcards',
                      style: AppTextStyles.headingH1.copyWith(
                        color: colors.green,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space4),
                    Text(
                      'Short cards for key definitions and quiz mistakes.',
                      style: AppTextStyles.label.copyWith(color: colors.gray),
                    ),
                    const SizedBox(height: AppSpacing.space12),
                    cardsState.when(
                      data: (cards) => _buildFilters(cards),
                      error: (error, stackTrace) => const SizedBox(
                        height: AppSizes.buttonMinTapTarget,
                      ),
                      loading: () => const SizedBox(
                        height: AppSizes.buttonMinTapTarget,
                      ),
                    ),
                    Divider(
                      height: AppSizes.focusPopoverBorderWidth,
                      thickness: AppSizes.focusPopoverBorderWidth,
                      color: colors.line,
                    ),
                    Expanded(child: _buildCards(cardsState)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters(List<Flashcard> cards) {
    final needsReviewCount = cards
        .where((card) => card.status == FlashcardStatus.needsReview)
        .length;
    final masteredCount = cards
        .where((card) => card.status == FlashcardStatus.mastered)
        .length;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _FlashcardFilterTab(
            label: 'All',
            count: cards.length,
            selected: _selectedFilter == _FlashcardFilter.all,
            onTap: () => _selectFilter(_FlashcardFilter.all),
          ),
          _FlashcardFilterTab(
            label: 'Needs review',
            count: needsReviewCount,
            selected: _selectedFilter == _FlashcardFilter.needsReview,
            onTap: () => _selectFilter(_FlashcardFilter.needsReview),
          ),
          _FlashcardFilterTab(
            label: 'Mastered',
            count: masteredCount,
            selected: _selectedFilter == _FlashcardFilter.mastered,
            onTap: () => _selectFilter(_FlashcardFilter.mastered),
          ),
        ],
      ),
    );
  }

  void _selectFilter(_FlashcardFilter filter) {
    setState(() => _selectedFilter = filter);
  }

  Widget _buildCards(AsyncValue<List<Flashcard>> cardsState) {
    final colors = AppColors.of(context);
    return cardsState.when(
      data: (cards) {
        final filteredCards = switch (_selectedFilter) {
          _FlashcardFilter.all => cards,
          _FlashcardFilter.needsReview => cards
              .where((card) => card.status == FlashcardStatus.needsReview)
              .toList(),
          _FlashcardFilter.mastered => cards
              .where((card) => card.status == FlashcardStatus.mastered)
              .toList(),
        };
        if (filteredCards.isEmpty) return const _FlashcardsEmptyState();

        return ListView.separated(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.space16),
          itemCount: filteredCards.length,
          separatorBuilder: (context, index) =>
              const SizedBox(height: AppSpacing.space12),
          itemBuilder: (context, index) {
            final card = filteredCards[index];
            return _FlashcardListItem(
              card: card,
              isRevealed: _revealedCardIds.contains(card.id),
              onFlip: () {
                setState(() {
                  if (!_revealedCardIds.add(card.id)) {
                    _revealedCardIds.remove(card.id);
                  }
                });
              },
              onStatusChange: (status) => _updateStatus(card, status),
            );
          },
        );
      },
      error: (error, stackTrace) => _FlashcardsLoadError(
        onRetry: () => ref.invalidate(flashcardsProvider),
      ),
      loading: () => Center(
        child: CircularProgressIndicator(color: colors.green),
      ),
    );
  }
}

class _FlashcardsHeader extends StatelessWidget {
  const _FlashcardsHeader({
    required this.weather,
    required this.onMenuTap,
    required this.onAddTap,
  });

  final FlashcardsWeather weather;
  final VoidCallback onMenuTap;
  final VoidCallback onAddTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final today = DateTime.now();
    final subtitle =
        '${_weekdayNames[today.weekday - 1]}, ${today.day} '
        '${_monthNames[today.month - 1]} ${today.year}';

    return ColoredBox(
      color: colors.background,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: AppSizes.headerHeight,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space8),
            child: Row(
              children: [
                SizedBox(
                  width: AppSizes.buttonMinTapTarget,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: HeaderIcon(
                      icon: AppIcons.menu,
                      semanticLabel: 'Open menu',
                      onTap: onMenuTap,
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Flash Card',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.headingH3.copyWith(
                          color: colors.green,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.space1),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AppIcon(
                            AppIcons.sun,
                            size: AppSizes.iconSmall,
                            color: colors.gray,
                          ),
                          const SizedBox(width: AppSpacing.space4),
                          Flexible(
                            child: Text(
                              '${weather.temperature} ${weather.location}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.caption.copyWith(
                                color: colors.gray,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.space6),
                          Text(
                            '·',
                            style: AppTextStyles.caption.copyWith(
                              color: colors.gray,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.space6),
                          Flexible(
                            child: Text(
                              subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.caption.copyWith(
                                color: colors.gray,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                AppPressable(
                  semanticLabel: 'Add flashcard',
                  minimumWidth: AppSizes.buttonMinTapTarget,
                  minimumHeight: AppSizes.buttonMinTapTarget,
                  onTap: onAddTap,
                  child: Container(
                    width: AppSizes.buttonMinTapTarget,
                    height: AppSizes.buttonMinTapTarget,
                    decoration: BoxDecoration(
                      color: colors.green,
                      borderRadius: AppRadii.pill,
                    ),
                    alignment: Alignment.center,
                    child: AppIcon(
                      AppIcons.plus,
                      size: AppSizes.iconAction,
                      color: colors.card,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FlashcardFilterTab extends StatelessWidget {
  const _FlashcardFilterTab({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return AppPressable(
      semanticLabel: '$label, $count',
      minimumWidth: 0,
      minimumHeight: AppSizes.buttonMinTapTarget,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: AppTextStyles.label.copyWith(
                color: selected ? colors.green : colors.gray,
              ),
            ),
            const SizedBox(width: AppSpacing.space4),
            Text(
              '($count)',
              style: AppTextStyles.caption.copyWith(
                color: colors.gray.withValues(alpha: AppOpacity.subtle),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FlashcardsEmptyState extends StatelessWidget {
  const _FlashcardsEmptyState();

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Center(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.space16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: AppSizes.buttonMinTapTarget,
                height: AppSizes.buttonMinTapTarget,
                decoration: BoxDecoration(
                  color: colors.hover,
                  borderRadius: AppRadii.menu,
                  border: Border.all(
                    color: colors.line,
                    width: AppSizes.focusPopoverBorderWidth,
                  ),
                ),
                alignment: Alignment.center,
                child: AppIcon(
                  AppIcons.layers,
                  size: AppSizes.navIcon,
                  color: colors.green,
                ),
              ),
              const SizedBox(height: AppSpacing.space16),
              Text(
                'No flashcards yet',
                textAlign: TextAlign.center,
                style: AppTextStyles.headingH2.copyWith(color: colors.green),
              ),
              const SizedBox(height: AppSpacing.space8),
              Text(
                'Whenever you want to save a definition from Chat or review a '
                'quiz concept, save it as a flashcard for active recall.',
                textAlign: TextAlign.center,
                style: AppTextStyles.label.copyWith(color: colors.gray),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FlashcardsLoadError extends StatelessWidget {
  const _FlashcardsLoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Flashcards could not be loaded.',
            style: AppTextStyles.uiBody.copyWith(color: colors.gray),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.space12),
          AppPressable(
            semanticLabel: 'Retry loading flashcards',
            minimumWidth: AppSizes.buttonMinTapTarget,
            minimumHeight: AppSizes.buttonMinTapTarget,
            onTap: onRetry,
            child: Text(
              'Try again',
              style: AppTextStyles.button.copyWith(color: colors.green),
            ),
          ),
        ],
      ),
    );
  }
}

class _FlashcardListItem extends StatelessWidget {
  const _FlashcardListItem({
    required this.card,
    required this.isRevealed,
    required this.onFlip,
    required this.onStatusChange,
  });

  final Flashcard card;
  final bool isRevealed;
  final VoidCallback onFlip;
  final ValueChanged<FlashcardStatus> onStatusChange;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final currentStatus = card.status == FlashcardStatus.needsReview
        ? 'Needs review'
        : 'Mastered';
    final nextStatus = card.status == FlashcardStatus.needsReview
        ? FlashcardStatus.mastered
        : FlashcardStatus.needsReview;
    final actionLabel = nextStatus == FlashcardStatus.mastered
        ? 'Mark mastered'
        : 'Needs review';

    return Container(
      padding: const EdgeInsets.all(AppSpacing.space16),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: AppRadii.cards,
        border: Border.all(
          color: colors.line,
          width: AppSizes.focusPopoverBorderWidth,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppPressable(
            semanticLabel: isRevealed ? 'Show front of flashcard' : 'Flip flashcard',
            minimumWidth: 0,
            minimumHeight: AppSizes.buttonMinTapTarget,
            onTap: onFlip,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isRevealed ? 'Back' : 'Front',
                  style: AppTextStyles.uiCaption.copyWith(color: colors.gray),
                ),
                const SizedBox(height: AppSpacing.space6),
                Text(
                  isRevealed ? card.back : card.front,
                  style: AppTextStyles.chatBody.copyWith(color: colors.ink),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.space12),
          Divider(
            height: AppSizes.focusPopoverBorderWidth,
            thickness: AppSizes.focusPopoverBorderWidth,
            color: colors.line,
          ),
          Row(
            children: [
              Text(
                currentStatus,
                style: AppTextStyles.uiCaption.copyWith(color: colors.gray),
              ),
              Flexible(
                child: AppPressable(
                  key: ValueKey('flashcard-status-${card.id}'),
                  semanticLabel: actionLabel,
                  minimumWidth: 0,
                  minimumHeight: AppSizes.buttonMinTapTarget,
                  onTap: () => onStatusChange(nextStatus),
                  child: Text(
                    actionLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: AppTextStyles.button.copyWith(color: colors.green),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

const _weekdayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _monthNames = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];
