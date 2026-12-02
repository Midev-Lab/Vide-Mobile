import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:vide/app/app.dart';
import 'package:vide/core/storage/storage.dart';
import 'package:vide/core/theme/theme_provider.dart';
import 'package:vide/features/focus/state/focus_timer_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load persisted theme preference.
  final themeProvider = ThemeProvider();
  await themeProvider.loadFromPrefs();
  final focusTimerController = FocusTimerController(storage: AppStorage());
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
