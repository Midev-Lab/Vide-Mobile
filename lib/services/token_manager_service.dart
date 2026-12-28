import 'dart:async';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Manages access / refresh tokens and expiry bookkeeping.
///
/// * Access and refresh tokens are persisted in [FlutterSecureStorage].
/// * The access-token expiry is persisted so a cold start can restore the session.
class TokenManagerService {
  TokenManagerService({FlutterSecureStorage? secureStorage})
    : _secure = secureStorage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _secure;

  static const _refreshTokenKey = 'vide_refresh_token';
  static const _accessTokenKey = 'vide_access_token';
  static const _accessTokenExpiryKey = 'vide_access_token_expiry';
  static const _installationIdKey = 'vide_session_installation_id';

  /// In-memory cache of the current access token.
  String? _accessToken;
  String? get accessToken => _accessToken;

  /// The instant the current access token expires (epoch millis).
  DateTime? _expiresAt;
  DateTime? get expiresAt => _expiresAt;

  /// Timer for proactive refresh.
  Timer? _refreshTimer;

  /// Callback invoked when a proactive refresh is needed.
  Future<void> Function()? onTokenExpiring;

  // ─── Persistence ─────────────────────────────────────────────────────

  Future<void> setAccessToken(
    String token, {
    int expiresInSeconds = 3600,
  }) async {
    _accessToken = token;
    _expiresAt = DateTime.now().add(Duration(seconds: expiresInSeconds));
    await _secure.write(key: _accessTokenKey, value: token);
    await _secure.write(
      key: _accessTokenExpiryKey,
      value: _expiresAt!.millisecondsSinceEpoch.toString(),
    );
    _scheduleProactiveRefresh(expiresInSeconds);
  }

  Future<void> setRefreshToken(String token) async {
    await _secure.write(key: _refreshTokenKey, value: token);
  }

  Future<String?> getRefreshToken() async {
    return _secure.read(key: _refreshTokenKey);
  }

  Future<void> bindToInstallation(String installationId) async {
    final savedInstallationId = await _secure.read(key: _installationIdKey);
    if (savedInstallationId == installationId) return;

    await clearAll();
    await _secure.write(key: _installationIdKey, value: installationId);
  }

  Future<void> loadTokens() async {
    _refreshTimer?.cancel();
    _refreshTimer = null;
    _accessToken = await _secure.read(key: _accessTokenKey);

    final expiryValue = await _secure.read(key: _accessTokenExpiryKey);
    final expiryMilliseconds = int.tryParse(expiryValue ?? '');
    _expiresAt = expiryMilliseconds == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(expiryMilliseconds);

    if (_expiresAt case final expiresAt?
        when _accessToken != null && expiresAt.isAfter(DateTime.now())) {
      final remainingSeconds = expiresAt.difference(DateTime.now()).inSeconds;
      _scheduleProactiveRefresh(remainingSeconds);
    }
  }

  /// Whether the access token will expire within [buffer].
  bool isExpiringSoon({Duration buffer = const Duration(seconds: 60)}) {
    if (_expiresAt == null) return true;
    return DateTime.now().isAfter(_expiresAt!.subtract(buffer));
  }

  bool get isAuthenticated => _accessToken != null;
  bool get hasValidAccessToken =>
      _accessToken != null &&
      _expiresAt != null &&
      DateTime.now().isBefore(_expiresAt!);

  Future<void> clearAll() async {
    _accessToken = null;
    _expiresAt = null;
    _refreshTimer?.cancel();
    _refreshTimer = null;
    await Future.wait([
      _secure.delete(key: _accessTokenKey),
      _secure.delete(key: _accessTokenExpiryKey),
      _secure.delete(key: _refreshTokenKey),
      _secure.delete(key: _installationIdKey),
    ]);
  }

  // ─── Proactive refresh timer ─────────────────────────────────────────

  void _scheduleProactiveRefresh(int expiresInSeconds) {
    _refreshTimer?.cancel();
    // Refresh 60 s before expiry.
    final refreshIn = expiresInSeconds - 60;
    if (refreshIn <= 0) return;
    _refreshTimer = Timer(Duration(seconds: refreshIn), () {
      onTokenExpiring?.call();
    });
  }

  void dispose() {
    _refreshTimer?.cancel();
  }
}
