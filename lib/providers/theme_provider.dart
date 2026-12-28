import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists the user's [ThemeMode] choice across restarts.
///
/// Listens to changes via [ChangeNotifier].
class ThemeProvider extends ChangeNotifier {
  ThemeProvider({ThemeMode initial = ThemeMode.light}) : _mode = initial;

  static const _key = 'vide_theme_mode';

  ThemeMode _mode;
  ThemeMode get mode => _mode;

  /// Call once at app start after [SharedPreferences] is available.
  Future<void> loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(_key);
    if (stored != null) {
      _mode = ThemeMode.values.firstWhere(
        (e) => e.name == stored,
        orElse: () => ThemeMode.light,
      );
      notifyListeners();
    }
  }

  Future<void> setMode(ThemeMode mode) async {
    if (_mode == mode) return;
    _mode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setString(_key, mode.name)) {
      throw StateError('Unable to save the theme preference.');
    }
  }

  /// Convenience toggle between light ↔ dark.
  Future<void> toggle({Brightness? systemBrightness}) async {
    final isDark = _mode == ThemeMode.dark ||
        (_mode == ThemeMode.system && systemBrightness == Brightness.dark);
    final next = isDark ? ThemeMode.light : ThemeMode.dark;
    await setMode(next);
  }
}

final themeControllerProvider = ChangeNotifierProvider<ThemeProvider>(
  (ref) => ThemeProvider(),
);
