import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';

import 'package:vide/widgets/app_shell.dart';
import 'package:vide/widgets/dashboard_header.dart';
import 'package:vide/theme.dart';
import 'package:vide/models/chat_message_model.dart';
import 'package:vide/models/chat_session_model.dart';
import 'package:vide/providers/chat_session_controller.dart';
import 'package:vide/widgets/attach_sheet.dart';
import 'package:vide/widgets/chat_composer.dart';
import 'package:vide/widgets/chat_empty_state.dart';
import 'package:vide/widgets/study_mode_sheet.dart';
import 'package:vide/widgets/app_button.dart';
import 'package:vide/widgets/app_icon.dart';
import 'package:vide/widgets/app_text_field.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _composerController = TextEditingController();
  final ScrollController _messagesScrollController = ScrollController();
  String _selectedMode = 'Tutor';
  String? _lastSessionId;
  int _lastMessageCount = 0;
  bool _wasTyping = false;

  @override
  void initState() {
    super.initState();
    final controller = ChatSessionController.instance;
    controller.addListener(_handleMessagesChanged);
    _handleMessagesChanged();
  }

  @override
  void dispose() {
    ChatSessionController.instance.removeListener(_handleMessagesChanged);
    _composerController.dispose();
    _messagesScrollController.dispose();
    super.dispose();
  }

  void _handleMessagesChanged() {
    final controller = ChatSessionController.instance;
    final session = controller.activeSession;
    final messageCount = session?.messages.length ?? 0;
    final shouldScroll =
        session?.id != _lastSessionId ||
        messageCount != _lastMessageCount ||
        (controller.isTyping && !_wasTyping);
    _lastSessionId = session?.id;
    _lastMessageCount = messageCount;
    _wasTyping = controller.isTyping;
    if (shouldScroll) _scrollToLatest();
  }

  void _scrollToLatest() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_messagesScrollController.hasClients) return;
      _messagesScrollController.animateTo(
        _messagesScrollController.position.maxScrollExtent,
        duration: AppMotion.chatComposerDuration,
        curve: Curves.easeOut,
      );
    });
  }

  void _openDrawer() {
    AppShell.openDrawer(context);
  }

  void _sendMessage() {
    ChatSessionController.instance.sendMessage(_composerController.text);
    _composerController.clear();
  }

  Future<void> _renameSession(ChatSessionModel session) async {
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
        final controller = ChatSessionController.instance;
        final session = controller.activeSession;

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
                  title: session?.title ?? ChatSessionModel.placeholderTitle,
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
                        : _buildMessages(session, colors, controller),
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

  Widget _buildMessages(
    ChatSessionModel session,
    AppColors colors,
    ChatSessionController controller,
  ) {
    final showTyping = controller.isTyping;
    return ListView.builder(
      controller: _messagesScrollController,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space16,
        vertical: AppSpacing.space12,
      ),
      itemCount: session.messages.length + (showTyping ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == session.messages.length) {
          return const Padding(
            padding: EdgeInsets.only(bottom: AppSpacing.space12),
            child: _TypingIndicator(),
          );
        }
        final message = session.messages[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.space12),
          child: message.role == ChatMessageRole.user
              ? _buildUserMessage(message, colors)
              : _buildAssistantMessage(session, message, colors, controller),
        );
      },
    );
  }

  Widget _buildUserMessage(ChatMessageModel message, AppColors colors) {
    return Align(
      alignment: Alignment.centerRight,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth:
              MediaQuery.sizeOf(context).width *
              AppSizes.chatUserBubbleMaxWidthFactor,
        ),
        child: Container(
          key: ValueKey('chat-user-message-${message.id}'),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.space14,
            vertical: AppSpacing.space10,
          ),
          decoration: BoxDecoration(
            color: colors.card,
            border: Border.all(color: colors.line),
            borderRadius: AppRadii.chatUserBubble,
          ),
          child: Text(
            message.text,
            softWrap: true,
            style: AppTextStyles.userMessage.copyWith(color: colors.ink),
          ),
        ),
      ),
    );
  }

  Widget _buildAssistantMessage(
    ChatSessionModel session,
    ChatMessageModel message,
    AppColors colors,
    ChatSessionController controller,
  ) {
    if (message.isError) {
      return Text(
        message.text,
        style: AppTextStyles.uiBody.copyWith(color: colors.error),
      );
    }

    final regenerating = controller.isRegenerating(message.id);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MarkdownBody(
          data: message.text,
          softLineBreak: true,
          styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
            p: AppTextStyles.chatBody.copyWith(color: colors.ink),
            h1: AppTextStyles.headingH1.copyWith(color: colors.green),
            h2: AppTextStyles.headingH2.copyWith(color: colors.green),
            h3: AppTextStyles.headingH3.copyWith(color: colors.green),
            h4: AppTextStyles.headingH3.copyWith(color: colors.green),
            h5: AppTextStyles.headingH3.copyWith(color: colors.green),
            h6: AppTextStyles.headingH3.copyWith(color: colors.green),
            code: AppTextStyles.code.copyWith(color: colors.ink),
            blockSpacing: AppSpacing.space12,
            codeblockPadding: const EdgeInsets.all(AppSpacing.space12),
            codeblockDecoration: BoxDecoration(
              color: colors.card,
              border: Border.all(color: colors.line),
              borderRadius: AppRadii.cards,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.space8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildResponseIconButton(
                icon: AppIcons.copy,
                label: 'Copy',
                onTap: () => _copyResponse(message.text),
                colors: colors,
              ),
              _buildResponseIconButton(
                icon: AppIcons.thumbsUp,
                label: 'Like',
                selected: message.reaction == ChatMessageReaction.liked,
                onTap: () => controller.toggleReaction(
                  session.id,
                  message.id,
                  ChatMessageReaction.liked,
                ),
                colors: colors,
              ),
              _buildResponseIconButton(
                icon: AppIcons.thumbsDown,
                label: 'Dislike',
                selected: message.reaction == ChatMessageReaction.disliked,
                onTap: () => controller.toggleReaction(
                  session.id,
                  message.id,
                  ChatMessageReaction.disliked,
                ),
                colors: colors,
              ),
              _buildResponseIconButton(
                icon: AppIcons.arrowClockwise,
                label: 'Regenerate',
                isLoading: regenerating,
                onTap: regenerating
                    ? null
                    : () => _regenerateReply(session.id, message.id),
                colors: colors,
              ),
              _buildResponsePill(
                'Save card',
                colors,
                leftGap: AppSpacing.space8,
                onTap: _showComingSoon,
              ),
              _buildResponsePill(
                'Quick check',
                colors,
                leftGap: AppSpacing.space6,
                onTap: _showComingSoon,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildResponseIconButton({
    required IconData icon,
    required String label,
    required VoidCallback? onTap,
    required AppColors colors,
    bool selected = false,
    bool isLoading = false,
  }) {
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        label: label,
        selected: selected,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadii.pill,
          child: SizedBox(
            key: ValueKey('chat-response-action-$label'),
            width: AppSizes.chatResponseActionSize,
            height: AppSizes.chatResponseActionSize,
            child: Center(
              child: isLoading
                  ? SizedBox(
                      width: AppSizes.buttonSpinnerSize,
                      height: AppSizes.buttonSpinnerSize,
                      child: CircularProgressIndicator(
                        strokeWidth: AppSizes.buttonSpinnerStroke,
                        color: colors.green,
                      ),
                    )
                  : AppIcon(
                      icon,
                      size: AppSizes.iconAction,
                      color: selected ? colors.green : colors.gray,
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResponsePill(
    String label,
    AppColors colors, {
    required double leftGap,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: EdgeInsets.only(left: leftGap),
      child: Material(
        key: ValueKey('chat-response-pill-$label'),
        color: colors.card,
        borderRadius: AppRadii.pill,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadii.pill,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.space10,
              vertical: AppSpacing.space6,
            ),
            child: Text(
              label,
              style: AppTextStyles.label.copyWith(color: colors.green),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _copyResponse(String text) async {
    try {
      await Clipboard.setData(ClipboardData(text: text));
      _showNotice('Copied');
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'chat response actions',
          context: ErrorDescription('while copying a chat response'),
        ),
      );
      _showNotice("Couldn't copy this response.");
    }
  }

  Future<void> _regenerateReply(String sessionId, String messageId) async {
    try {
      await ChatSessionController.instance.regenerateReply(
        sessionId,
        messageId,
      );
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'chat response actions',
          context: ErrorDescription('while regenerating a chat response'),
        ),
      );
      _showNotice("Couldn't regenerate this response. Try again.");
    }
  }

  void _showComingSoon() => _showNotice('Coming soon');

  void _showNotice(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 1)),
      );
  }
}

class _TypingIndicator extends StatelessWidget {
  const _TypingIndicator();

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Row(
      children: [
        SizedBox(
          width: AppSizes.iconAction,
          height: AppSizes.iconAction,
          child: CircularProgressIndicator(
            strokeWidth: AppSizes.buttonSpinnerStroke,
            color: colors.green,
          ),
        ),
        const SizedBox(width: AppSpacing.space8),
        Text(
          'VIDE is thinking...',
          style: AppTextStyles.uiLabel.copyWith(color: colors.gray),
        ),
      ],
    );
  }
}
