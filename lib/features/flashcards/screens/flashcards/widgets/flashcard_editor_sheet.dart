import 'package:flutter/material.dart';

import 'package:vide/features/flashcards/flashcard_repository.dart';
import 'package:vide/theme.dart';
import 'package:vide/widgets/app_button.dart';
import 'package:vide/widgets/app_text_field.dart';

class FlashcardEditorSheet extends StatefulWidget {
  const FlashcardEditorSheet({super.key, required this.onSave});

  final Future<void> Function(String front, String back) onSave;

  @override
  State<FlashcardEditorSheet> createState() => _FlashcardEditorSheetState();
}

class _FlashcardEditorSheetState extends State<FlashcardEditorSheet> {
  final _frontController = TextEditingController();
  final _backController = TextEditingController();
  bool _isSaving = false;
  String? _errorMessage;

  bool get _canSave =>
      _frontController.text.trim().isNotEmpty &&
      _backController.text.trim().isNotEmpty &&
      !_isSaving;

  Future<void> _save() async {
    if (!_canSave) return;
    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });
    try {
      await widget.onSave(
        _frontController.text.trim(),
        _backController.text.trim(),
      );
    } on FlashcardStorageException catch (error) {
      if (mounted) setState(() => _errorMessage = error.message);
    } on FormatException {
      if (mounted) {
        setState(
          () => _errorMessage = 'Saved flashcards could not be read.',
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  void dispose() {
    _frontController.dispose();
    _backController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          controller: _frontController,
          labelText: 'Front',
          hintText: 'Enter the prompt or term',
          textCapitalization: TextCapitalization.sentences,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: AppSpacing.space16),
        AppTextField(
          controller: _backController,
          labelText: 'Back',
          hintText: 'Enter the answer or definition',
          textCapitalization: TextCapitalization.sentences,
          maxLines: AppSizes.chatComposerMaxLines,
          onChanged: (_) => setState(() {}),
        ),
        if (_errorMessage case final error?) ...[
          const SizedBox(height: AppSpacing.space8),
          Text(
            error,
            style: AppTextStyles.uiCaption.copyWith(color: colors.error),
          ),
        ],
        const SizedBox(height: AppSpacing.space20),
        AppButton(
          label: 'Save',
          height: AppSizes.buttonHeight,
          onPressed: _canSave ? _save : null,
        ),
      ],
    );
  }
}
