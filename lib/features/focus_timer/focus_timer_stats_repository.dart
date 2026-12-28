import 'dart:convert';

import 'package:flutter/services.dart';

import 'package:vide/services/app_storage_service.dart';

class FocusTimerStats {
  const FocusTimerStats({
    this.totalMinutesStudied = 0,
    this.completedSprints = 0,
    this.studyPoints = 0,
  });

  final int totalMinutesStudied;
  final int completedSprints;
  final int studyPoints;
}

abstract interface class FocusTimerStatsRepository {
  Future<FocusTimerStats> loadStats();

  Future<void> recordCompletedSession({
    required String sessionId,
    required int completedMinutes,
  });
}

class FocusTimerStatsStorageException implements Exception {
  const FocusTimerStatsStorageException(this.message);

  final String message;

  @override
  String toString() => message;
}

class LocalFocusTimerStatsRepository implements FocusTimerStatsRepository {
  LocalFocusTimerStatsRepository({required AppStorageService storage})
    : _storage = storage;

  static const _storageKey = 'focus_timer.stats.v1';

  final AppStorageService _storage;

  @override
  Future<FocusTimerStats> loadStats() async {
    String? encoded;
    try {
      encoded = await _storage.getString(_storageKey);
    } on PlatformException {
      throw const FocusTimerStatsStorageException(
        'Focus timer stats could not be loaded from local storage.',
      );
    } on MissingPluginException {
      throw const FocusTimerStatsStorageException(
        'Focus timer stats could not be loaded from local storage.',
      );
    }

    if (encoded == null) return const FocusTimerStats();
    return _decodeStats(encoded).$1;
  }

  @override
  Future<void> recordCompletedSession({
    required String sessionId,
    required int completedMinutes,
  }) async {
    if (sessionId.isEmpty || completedMinutes <= 0) {
      throw ArgumentError('A completed session needs an id and duration.');
    }

    final (stats, completedIds) = await _loadStatsAndIds();
    if (completedIds.contains(sessionId)) return;

    final updatedIds = [...completedIds, sessionId];
    final updatedStats = FocusTimerStats(
      totalMinutesStudied: stats.totalMinutesStudied + completedMinutes,
      completedSprints: stats.completedSprints + 1,
      studyPoints: stats.studyPoints + completedMinutes,
    );
    await _writeStats(updatedStats, updatedIds);
  }

  Future<(FocusTimerStats, List<String>)> _loadStatsAndIds() async {
    String? encoded;
    try {
      encoded = await _storage.getString(_storageKey);
    } on PlatformException {
      throw const FocusTimerStatsStorageException(
        'Focus timer stats could not be loaded from local storage.',
      );
    } on MissingPluginException {
      throw const FocusTimerStatsStorageException(
        'Focus timer stats could not be loaded from local storage.',
      );
    }

    if (encoded == null) {
      return (const FocusTimerStats(), const <String>[]);
    }
    return _decodeStats(encoded);
  }

  (FocusTimerStats, List<String>) _decodeStats(String encoded) {
    final decoded = jsonDecode(encoded);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Saved focus timer stats are invalid.');
    }

    final totalMinutes = decoded['totalMinutesStudied'];
    final completedSprints = decoded['completedSprints'];
    final studyPoints = decoded['studyPoints'];
    final completedIds = decoded['completedSessionIds'];
    if (totalMinutes is! int ||
        totalMinutes < 0 ||
        completedSprints is! int ||
        completedSprints < 0 ||
        studyPoints is! int ||
        studyPoints < 0 ||
        completedIds is! List ||
        completedIds.any((id) => id is! String)) {
      throw const FormatException('Saved focus timer stats are incomplete.');
    }

    return (
      FocusTimerStats(
        totalMinutesStudied: totalMinutes,
        completedSprints: completedSprints,
        studyPoints: studyPoints,
      ),
      completedIds.cast<String>(),
    );
  }

  Future<void> _writeStats(
    FocusTimerStats stats,
    List<String> completedSessionIds,
  ) async {
    final encoded = jsonEncode({
      'totalMinutesStudied': stats.totalMinutesStudied,
      'completedSprints': stats.completedSprints,
      'studyPoints': stats.studyPoints,
      'completedSessionIds': completedSessionIds,
    });

    bool saved;
    try {
      saved = await _storage.setString(_storageKey, encoded);
    } on PlatformException {
      throw const FocusTimerStatsStorageException(
        'Focus timer stats could not be saved to local storage.',
      );
    } on MissingPluginException {
      throw const FocusTimerStatsStorageException(
        'Focus timer stats could not be saved to local storage.',
      );
    }

    if (!saved) {
      throw const FocusTimerStatsStorageException(
        'Focus timer stats could not be saved to local storage.',
      );
    }
  }
}
