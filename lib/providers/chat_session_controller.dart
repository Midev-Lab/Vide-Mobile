import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart';

import 'package:vide/models/chat_message_model.dart';
import 'package:vide/models/chat_session_model.dart';
import 'package:vide/services/chat_service.dart';
import 'package:vide/services/title_generator_service.dart';

class ChatSessionController extends ChangeNotifier {
  ChatSessionController({
    TitleGeneratorService? titleGenerator,
    ChatService? chatService,
  }) : _titleGenerator = titleGenerator ?? const LocalTitleGeneratorService(),
       _chatService = chatService ?? const MockChatService();

  // TODO: Register the AI-backed TitleGeneratorService here when that service is available.
  static final instance = ChatSessionController(
    titleGenerator: const LocalTitleGeneratorService(),
    chatService: const MockChatService(),
  );

  final TitleGeneratorService _titleGenerator;
  final ChatService _chatService;
  final List<ChatSessionModel> _sessions = [];
  final Map<String, Queue<String>> _titleCandidates = {};
  final Set<String> _generatingTitles = {};
  final Map<String, Queue<String>> _replyQueues = {};
  final Set<String> _processingReplyQueues = {};
  final Set<String> _regeneratingMessageIds = {};
  String? _activeSessionId;
  int _nextSessionId = 0;
  int _nextMessageId = 0;

  List<ChatSessionModel> get sessions => List.unmodifiable(_sessions);
  bool get isTyping =>
      _activeSessionId != null &&
      _processingReplyQueues.contains(_activeSessionId);

  bool isRegenerating(String messageId) =>
      _regeneratingMessageIds.contains(messageId);

  ChatSessionModel? get activeSession {
    final id = _activeSessionId;
    if (id == null) return null;
    for (final session in _sessions) {
      if (session.id == id) return session;
    }
    return null;
  }

  void startNewSession() {
    _activeSessionId = null;
    notifyListeners();
  }

  void clear() {
    _sessions.clear();
    _titleCandidates.clear();
    _generatingTitles.clear();
    _replyQueues.clear();
    _processingReplyQueues.clear();
    _regeneratingMessageIds.clear();
    _activeSessionId = null;
    notifyListeners();
  }

  void activateSession(String id) {
    _sessions.firstWhere((session) => session.id == id);
    _activeSessionId = id;
    notifyListeners();
  }

  void sendMessage(String text) {
    final messageText = text.trim();
    if (messageText.isEmpty) return;

    final message = _newMessage(messageText, role: ChatMessageRole.user);
    var session = activeSession;
    if (session == null) {
      session = ChatSessionModel(
        id: '${DateTime.now().microsecondsSinceEpoch}-${_nextSessionId++}',
        title: ChatSessionModel.placeholderTitle,
        messages: [message],
        createdAt: message.createdAt,
      );
      _sessions.insert(0, session);
      _activeSessionId = session.id;
    } else {
      final index = _sessions.indexOf(session);
      session = session.copyWith(messages: [...session.messages, message]);
      _sessions[index] = session;
    }

    notifyListeners();
    if (!session.isManuallyNamed &&
        session.title == ChatSessionModel.placeholderTitle) {
      _queueTitleCandidate(session.id, messageText);
    }
    _queueReply(session.id, messageText);
  }

  void toggleReaction(
    String sessionId,
    String messageId,
    ChatMessageReaction reaction,
  ) {
    final session = _sessionById(sessionId);
    if (session == null) return;
    final messageIndex = session.messages.indexWhere(
      (message) => message.id == messageId,
    );
    if (messageIndex == -1) return;

    final message = session.messages[messageIndex];
    if (message.role != ChatMessageRole.assistant || message.isError) return;
    final nextReaction = message.reaction == reaction
        ? ChatMessageReaction.none
        : reaction;
    final messages = [...session.messages];
    messages[messageIndex] = message.copyWith(reaction: nextReaction);
    _replaceSession(session.copyWith(messages: messages));
  }

  Future<void> regenerateReply(String sessionId, String messageId) async {
    final session = _sessionById(sessionId);
    if (session == null || !_regeneratingMessageIds.add(messageId)) return;

    final messageIndex = session.messages.indexWhere(
      (message) => message.id == messageId,
    );
    if (messageIndex == -1 ||
        session.messages[messageIndex].role != ChatMessageRole.assistant) {
      _regeneratingMessageIds.remove(messageId);
      return;
    }

    String? userMessage;
    for (var index = messageIndex - 1; index >= 0; index--) {
      final message = session.messages[index];
      if (message.role == ChatMessageRole.user) {
        userMessage = message.text;
        break;
      }
    }
    if (userMessage == null) {
      _regeneratingMessageIds.remove(messageId);
      return;
    }

    notifyListeners();
    try {
      final response = await _chatService.generateReply(userMessage);
      final latestSession = _sessionById(sessionId);
      if (latestSession == null) return;
      final latestIndex = latestSession.messages.indexWhere(
        (message) => message.id == messageId,
      );
      if (latestIndex == -1) return;

      final messages = [...latestSession.messages];
      messages[latestIndex] = messages[latestIndex].copyWith(
        text: response,
        reaction: ChatMessageReaction.none,
        isError: false,
      );
      _replaceSession(latestSession.copyWith(messages: messages));
    } finally {
      _regeneratingMessageIds.remove(messageId);
      notifyListeners();
    }
  }

  void renameActiveSession(String title) {
    final session = activeSession;
    if (session == null) return;
    renameSession(session.id, title);
  }

  void renameSession(String sessionId, String title) {
    final session = _sessionById(sessionId);
    if (session == null) return;
    final cleanedTitle = title.trim();
    if (cleanedTitle.isEmpty) return;

    _replaceSession(
      session.copyWith(title: cleanedTitle, isManuallyNamed: true),
    );
    _titleCandidates.remove(session.id);
  }

  void _queueTitleCandidate(String sessionId, String message) {
    _titleCandidates.putIfAbsent(sessionId, Queue<String>.new).add(message);
    if (_generatingTitles.add(sessionId)) {
      unawaited(_generateQueuedTitle(sessionId));
    }
  }

  void _queueReply(String sessionId, String userMessage) {
    _replyQueues.putIfAbsent(sessionId, Queue<String>.new).add(userMessage);
    if (_processingReplyQueues.add(sessionId)) {
      notifyListeners();
      unawaited(_generateQueuedReplies(sessionId));
    }
  }

  Future<void> _generateQueuedReplies(String sessionId) async {
    try {
      final queue = _replyQueues[sessionId];
      while (queue != null && queue.isNotEmpty) {
        final userMessage = queue.removeFirst();
        String response;
        var isError = false;
        try {
          response = await _chatService.generateReply(userMessage);
        } catch (error, stackTrace) {
          FlutterError.reportError(
            FlutterErrorDetails(
              exception: error,
              stack: stackTrace,
              library: 'chat reply generation',
              context: ErrorDescription('while generating a chat reply'),
            ),
          );
          response = "I couldn't generate a reply. Please try again.";
          isError = true;
        }

        final session = _sessionById(sessionId);
        if (session != null) {
          _appendMessage(
            session.copyWith(
              messages: [
                ...session.messages,
                _newMessage(
                  response,
                  role: ChatMessageRole.assistant,
                  isError: isError,
                ),
              ],
            ),
          );
        }
      }
    } finally {
      _replyQueues.remove(sessionId);
      _processingReplyQueues.remove(sessionId);
      notifyListeners();
    }
  }

  ChatMessageModel _newMessage(
    String text, {
    required ChatMessageRole role,
    bool isError = false,
  }) {
    final createdAt = DateTime.now();
    return ChatMessageModel(
      id: '${createdAt.microsecondsSinceEpoch}-${_nextMessageId++}',
      text: text,
      createdAt: createdAt,
      role: role,
      isError: isError,
    );
  }

  Future<void> _generateQueuedTitle(String sessionId) async {
    try {
      final candidates = _titleCandidates[sessionId];
      while (candidates != null && candidates.isNotEmpty) {
        final session = _sessionById(sessionId);
        if (session == null ||
            session.isManuallyNamed ||
            session.title != ChatSessionModel.placeholderTitle) {
          break;
        }

        final message = candidates.removeFirst();
        String? generatedTitle;
        try {
          generatedTitle = await _titleGenerator.generateTitle(message);
        } catch (error, stackTrace) {
          FlutterError.reportError(
            FlutterErrorDetails(
              exception: error,
              stack: stackTrace,
              library: 'chat title generation',
              context: ErrorDescription('while generating a chat title'),
            ),
          );
        }

        final latestSession = _sessionById(sessionId);
        if (generatedTitle != null &&
            generatedTitle.trim().isNotEmpty &&
            latestSession != null &&
            !latestSession.isManuallyNamed &&
            latestSession.title == ChatSessionModel.placeholderTitle) {
          _replaceSession(latestSession.copyWith(title: generatedTitle.trim()));
          break;
        }
      }
    } finally {
      _titleCandidates.remove(sessionId);
      _generatingTitles.remove(sessionId);
    }
  }

  ChatSessionModel? _sessionById(String id) {
    for (final session in _sessions) {
      if (session.id == id) return session;
    }
    return null;
  }

  void _replaceSession(ChatSessionModel updatedSession) {
    final index = _sessions.indexWhere(
      (session) => session.id == updatedSession.id,
    );
    if (index == -1) return;
    _sessions[index] = updatedSession;
    notifyListeners();
  }

  void _appendMessage(ChatSessionModel updatedSession) {
    final index = _sessions.indexWhere(
      (session) => session.id == updatedSession.id,
    );
    if (index == -1) return;
    _sessions[index] = updatedSession;
    notifyListeners();
  }
}
