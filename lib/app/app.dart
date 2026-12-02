import 'package:flutter/material.dart';

import 'package:vide/app/router.dart';
import 'package:vide/core/storage/storage.dart';
import 'package:vide/core/theme/app_theme.dart';
import 'package:vide/core/theme/theme_provider.dart';
import 'package:vide/features/focus/state/focus_timer_controller.dart';

class VideApp extends StatelessWidget {
  VideApp({
    super.key,
    required this.themeProvider,
    FocusTimerController? focusTimerController,
    GlobalKey<ScaffoldMessengerState>? scaffoldMessengerKey,
  }) : focusTimerController =
           focusTimerController ?? FocusTimerController(storage: AppStorage()),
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
            scaffoldMessengerKey: scaffoldMessengerKey,
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
    );
  }
}
