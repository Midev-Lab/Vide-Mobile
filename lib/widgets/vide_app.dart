import 'package:flutter/material.dart';

import 'package:vide/utils/app_router.dart';
import 'package:vide/services/app_storage_service.dart';
import 'package:vide/theme.dart';
import 'package:vide/providers/theme_provider.dart';
import 'package:vide/providers/focus_timer_controller.dart';

class VideApp extends StatelessWidget {
  VideApp({
    super.key,
    required this.themeProvider,
    FocusTimerController? focusTimerController,
    GlobalKey<ScaffoldMessengerState>? scaffoldMessengerKey,
  }) : focusTimerController =
           focusTimerController ??
           FocusTimerController(storage: AppStorageService()),
       scaffoldMessengerKey =
           scaffoldMessengerKey ?? GlobalKey<ScaffoldMessengerState>();

  final ThemeProvider themeProvider;
  final FocusTimerController focusTimerController;
  final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: themeProvider,
      builder: (context, _) {
        return MaterialApp.router(
          title: 'VIDE',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: ThemeMode.light,
          scaffoldMessengerKey: scaffoldMessengerKey,
          routerConfig: AppRouter.router,
          builder: (context, child) => FocusTimerHost(
            controller: focusTimerController,
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
    );
  }
}
