import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart';

import 'package:vide/models/chat_message_model.dart';
import 'package:vide/models/chat_session_model.dart';
import 'package:vide/services/title_generator_service.dart';

class ChatSessionController extends ChangeNotifier {
  ChatSessionController({TitleGeneratorService? titleGenerator})
    : _titleGenerator = titleGenerator ?? const LocalTitleGeneratorService();

  // TODO: Register the AI-backed TitleGeneratorService here when that service is available.
  static final instance = ChatSessionController(
    titleGenerator: const LocalTitleGeneratorService(),
  );

  final TitleGeneratorService _titleGenerator;
  final List<ChatSessionModel> _sessions = [];
  final Map<String, Queue<String>> _titleCandidates = {};
  final Set<String> _generatingTitles = {};
  String? _activeSessionId;
  int _nextSessionId = 0;

  List<ChatSessionModel> get sessions => List.unmodifiable(_sessions);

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

  void activateSession(String id) {
    _sessions.firstWhere((session) => session.id == id);
    _activeSessionId = id;
    notifyListeners();
  }

  void sendMessage(String text) {
    final messageText = text.trim();
    if (messageText.isEmpty) return;

    final message = ChatMessageModel(
      text: messageText,
      createdAt: DateTime.now(),
    );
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
}
