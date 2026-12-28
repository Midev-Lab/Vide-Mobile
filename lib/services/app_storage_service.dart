import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:vide/utils/app_config.dart';

/// Unified storage layer.
///
/// * [SharedPreferences] for non-sensitive key-value data.
/// * [FlutterSecureStorage] for tokens and secrets.
class AppStorageService {
  AppStorageService({FlutterSecureStorage? secureStorage})
    : _secure = secureStorage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _secure;

  // ─── SharedPreferences (non-sensitive) ───────────────────────────────

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<String?> getString(String key) async => (await _prefs).getString(key);

  Future<bool> setString(String key, String value) async =>
      (await _prefs).setString(key, value);

  Future<bool?> getBool(String key) async => (await _prefs).getBool(key);

  Future<bool> setBool(String key, bool value) async =>
      (await _prefs).setBool(key, value);

  Future<int?> getInt(String key) async => (await _prefs).getInt(key);

  Future<bool> setInt(String key, int value) async =>
      (await _prefs).setInt(key, value);

  Future<bool> remove(String key) async => (await _prefs).remove(key);

  Future<String> getOrCreateInstallationId() async {
    final preferences = await _prefs;
    final existingId = preferences.getString(AppConfig.installationIdKey);
    if (existingId != null) return existingId;

    final random = Random.secure();
    final installationId = List<int>.generate(
      32,
      (_) => random.nextInt(16),
    ).map((digit) => digit.toRadixString(16)).join();
    if (!await preferences.setString(
      AppConfig.installationIdKey,
      installationId,
    )) {
      throw StateError('Unable to save the installation identifier.');
    }
    return installationId;
  }

  Future<DateTime?> getLastActiveAt() async {
    final timestamp = await getInt(AppConfig.lastActiveAtKey);
    return timestamp == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(timestamp);
  }

  Future<void> setLastActiveAt(DateTime timestamp) async {
    if (!await setInt(
      AppConfig.lastActiveAtKey,
      timestamp.millisecondsSinceEpoch,
    )) {
      throw StateError('Unable to save the last active timestamp.');
    }
  }

  // ─── Secure Storage (tokens / secrets) ───────────────────────────────

  Future<String?> getSecure(String key) => _secure.read(key: key);

  Future<void> setSecure(String key, String value) =>
      _secure.write(key: key, value: value);

  Future<void> deleteSecure(String key) => _secure.delete(key: key);

  Future<void> clearSecure() => _secure.deleteAll();
}
