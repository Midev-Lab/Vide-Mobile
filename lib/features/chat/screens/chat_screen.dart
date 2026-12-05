import 'package:flutter/material.dart';

import 'package:vide/app/widgets/app_shell.dart';
import 'package:vide/app/widgets/dashboard_header.dart';
import 'package:vide/core/theme/theme.dart';
import 'package:vide/features/chat/data/models/chat_session.dart';
import 'package:vide/features/chat/state/chat_session_controller.dart';
import 'package:vide/features/chat/widgets/attach_sheet.dart';
import 'package:vide/features/chat/widgets/chat_composer.dart';
import 'package:vide/features/chat/widgets/chat_empty_state.dart';
import 'package:vide/features/study_mode/widgets/study_mode_sheet.dart';
import 'package:vide/shared/widgets/app_button.dart';
import 'package:vide/shared/widgets/app_text_field.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _composerController = TextEditingController();
  String _selectedMode = 'Tutor';

  @override
  void dispose() {
    _composerController.dispose();
    super.dispose();
  }

  void _openDrawer() {
    AppShell.openDrawer(context);
  }

  void _sendMessage() {
    ChatSessionController.instance.sendMessage(_composerController.text);
    _composerController.clear();
  }

  Future<void> _renameSession(ChatSession session) async {
    final controller = TextEditingController(text: session.title);
    final title = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        final colors = AppColors.of(dialogContext);
        return AlertDialog(
          backgroundColor: colors.card,
          shape: RoundedRectangleBorder(borderRadius: AppRadii.cards),
          title: Text(
            'Rename study session',
            style: AppTextStyles.headingH3.copyWith(color: colors.green),
          ),
          content: AppTextField(
            controller: controller,
            autofocus: true,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) =>
                Navigator.of(dialogContext).pop(controller.text.trim()),
          ),
          actionsAlignment: MainAxisAlignment.end,
          actions: [
            AppButton(
              label: 'Cancel',
              filled: false,
              expand: false,
              onPressed: () => Navigator.of(dialogContext).pop(),
            ),
            AppButton(
              label: 'Save',
              expand: false,
              onPressed: () =>
                  Navigator.of(dialogContext).pop(controller.text.trim()),
            ),
          ],
        );
      },
    );
    controller.dispose();

    if (!mounted || title == null || title.trim().isEmpty) return;
    ChatSessionController.instance.renameSession(session.id, title);
  }

  Future<void> _openAttachSheet() async {
    // Dismiss keyboard before opening the sheet.
    FocusScope.of(context).unfocus();
    await Future<void>.delayed(const Duration(milliseconds: 50));
    if (!mounted) return;

    await showAttachSheet(
      context: context,
      onCameraPicked: () {
        // TODO: Existing camera → photo attach handler.
      },
      onPhotosPicked: () {
        // TODO: Existing "Add photos" handler.
      },
      onFilesPicked: () {
        // TODO: Existing "Upload a file" handler.
      },
      onAddChat: () {
        // TODO: Existing "Add chat" handler.
      },
      onLimitReached: () {
        // TODO: Existing limit-state UI handler.
      },
      onRecentPhotoPicked: (xFile) {
        // TODO: Attach the picked photo through existing photo flow.
      },
      onPhotoPicked: (xFile) {
        // TODO: Attach the selected photo through existing photo flow.
      },
      onFilePicked: (file) {
        // TODO: Upload the selected file through the existing upload flow.
      },
    );
  }

  Future<void> _openStudyModeSheet() async {
    final mode = await showStudyModeSheet(
      context: context,
      selectedMode: _selectedMode,
    );
    if (mode == null || !mounted) return;
    setState(() => _selectedMode = mode.title);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ChatSessionController.instance,
      builder: (context, _) {
        final colors = AppColors.of(context);
        final session = ChatSessionController.instance.activeSession;

        return Scaffold(
          backgroundColor: colors.background,
          resizeToAvoidBottomInset: true,
          body: SafeArea(
            top: true,
            left: true,
            right: true,
            bottom: false,
            child: Column(
              children: [
                DashboardHeader(
                  title: session?.title ?? ChatSession.placeholderTitle,
                  subtitle: 'Osogbo (UNIOSUN): 29°C',
                  onMenuTap: _openDrawer,
                  onTitleTap: session == null
                      ? null
                      : () => _renameSession(session),
                  showSessionDetails: session != null,
                ),
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: FocusScope.of(context).unfocus,
                    onVerticalDragUpdate: (details) {
                      if (details.delta.dy > 0) {
                        FocusScope.of(context).unfocus();
                      }
                    },
                    child: session == null
                        ? const Center(child: ChatEmptyState())
                        : _buildMessages(session, colors),
                  ),
                ),
                ChatComposer(
                  controller: _composerController,
                  mode: _selectedMode,
                  onSend: _sendMessage,
                  onAttach: _openAttachSheet,
                  onModeTap: _openStudyModeSheet,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMessages(ChatSession session, AppColors colors) {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space16,
        vertical: AppSpacing.space12,
      ),
      itemCount: session.messages.length,
      separatorBuilder: (context, index) =>
          const SizedBox(height: AppSpacing.space12),
      itemBuilder: (context, index) {
        final message = session.messages[index];
        return Align(
          alignment: Alignment.centerRight,
          child: Text(
            message.text,
            style: AppTextStyles.userMessage.copyWith(color: colors.ink),
          ),
        );
      },
    );
  }
}
