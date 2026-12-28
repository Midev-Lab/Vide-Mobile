/// Compile-time configuration for the VIDE app.
class AppConfig {
  AppConfig._();

  /// Base URL for the VIDE API.
  ///
  /// Override at build time with:
  /// `flutter run --dart-define=VIDE_API_URL=https://api.example.com`
  static const String apiBaseUrl = String.fromEnvironment(
    'VIDE_API_URL',
    defaultValue: 'https://api.vide.app',
  );

  static const String hasCompletedIntroKey = 'has_completed_intro';
  static const String lastActiveAtKey = 'last_active_at';
  static const Duration inactivityLogoutDuration = Duration(days: 7);
  static const String installationIdKey = 'vide_installation_id';
  static const bool forceIntroInDebug = true;
}
