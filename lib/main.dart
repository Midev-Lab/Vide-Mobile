import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:vide/providers/theme_provider.dart';
import 'package:vide/services/app_storage_service.dart';
import 'package:vide/providers/focus_timer_controller.dart';
import 'package:vide/widgets/vide_app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final themeController = ThemeProvider();
  await themeController.loadFromPrefs();
  final focusTimerController = FocusTimerController(
    storage: AppStorageService(),
  );
  final scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

  runApp(
    ProviderScope(
      overrides: [
        themeControllerProvider.overrideWith((ref) => themeController),
      ],
      child: VideApp(
        focusTimerController: focusTimerController,
        scaffoldMessengerKey: scaffoldMessengerKey,
      ),
    ),
  );
}
