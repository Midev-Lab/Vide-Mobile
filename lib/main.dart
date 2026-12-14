import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:vide/widgets/vide_app.dart';
import 'package:vide/services/app_storage_service.dart';
import 'package:vide/providers/theme_provider.dart';
import 'package:vide/providers/focus_timer_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load persisted theme preference.
  final themeProvider = ThemeProvider();
  await themeProvider.loadFromPrefs();
  final focusTimerController = FocusTimerController(
    storage: AppStorageService(),
  );
  final scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

  runApp(
    ProviderScope(
      child: VideApp(
        themeProvider: themeProvider,
        focusTimerController: focusTimerController,
        scaffoldMessengerKey: scaffoldMessengerKey,
      ),
    ),
  );
}
