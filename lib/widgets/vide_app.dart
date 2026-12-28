import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:vide/features/auth/auth_controller.dart';
import 'package:vide/features/auth/auth_providers.dart';
import 'package:vide/features/focus_timer/focus_timer_stats_providers.dart';
import 'package:vide/features/focus_timer/focus_timer_stats_repository.dart';
import 'package:vide/services/app_storage_service.dart';
import 'package:vide/providers/theme_provider.dart';
import 'package:vide/theme.dart';
import 'package:vide/providers/focus_timer_controller.dart';

class VideApp extends ConsumerWidget {
  VideApp({
    super.key,
    FocusTimerController? focusTimerController,
    GlobalKey<ScaffoldMessengerState>? scaffoldMessengerKey,
  }) : focusTimerController =
           focusTimerController ??
           FocusTimerController(storage: AppStorageService()),
       scaffoldMessengerKey =
           scaffoldMessengerKey ?? GlobalKey<ScaffoldMessengerState>();

  final FocusTimerController focusTimerController;
  final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<AuthStatus>(authStatusProvider, (previous, next) {
      if (next == AuthStatus.signedOut && previous != AuthStatus.signedOut) {
        unawaited(focusTimerController.resetForSignOut());
      }
    });
    final authController = ref.watch(authControllerProvider.notifier);
    final router = ref.watch(appRouterProvider);
    final themeController = ref.watch(themeControllerProvider);
    final focusStatsRepository = ref.watch(
      focusTimerStatsRepositoryProvider,
    );
    focusTimerController.onSessionFinished = () {
      final sessionId = focusTimerController.sessionId;
      if (sessionId == null) return;
      unawaited(
        _recordCompletedFocusSession(
          sessionId: sessionId,
          completedMinutes: focusTimerController.selectedMinutes,
          repository: focusStatsRepository,
          ref: ref,
          scaffoldMessengerKey: scaffoldMessengerKey,
        ),
      );
    };

    return MaterialApp.router(
      title: 'VIDE',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeController.mode,
      scaffoldMessengerKey: scaffoldMessengerKey,
      routerConfig: router,
      builder: (context, child) => AuthLifecycleHost(
        controller: authController,
        child: FocusTimerHost(
          controller: focusTimerController,
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    );
  }
}

Future<void> _recordCompletedFocusSession({
  required String sessionId,
  required int completedMinutes,
  required FocusTimerStatsRepository repository,
  required WidgetRef ref,
  required GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey,
}) async {
  try {
    await repository.recordCompletedSession(
      sessionId: sessionId,
      completedMinutes: completedMinutes,
    );
    ref.invalidate(focusTimerStatsProvider);
  } on FocusTimerStatsStorageException catch (error) {
    scaffoldMessengerKey.currentState?.showSnackBar(
      SnackBar(content: Text(error.message)),
    );
  } on FormatException {
    scaffoldMessengerKey.currentState?.showSnackBar(
      const SnackBar(content: Text('Saved focus stats could not be read.')),
    );
  }
}

class AuthLifecycleHost extends StatefulWidget {
  const AuthLifecycleHost({
    super.key,
    required this.controller,
    required this.child,
  });

  final AuthController controller;
  final Widget child;

  @override
  State<AuthLifecycleHost> createState() => _AuthLifecycleHostState();
}

class _AuthLifecycleHostState extends State<AuthLifecycleHost>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        unawaited(widget.controller.recordBackgroundActivity());
      case AppLifecycleState.resumed:
        unawaited(widget.controller.handleAppResumed());
      case AppLifecycleState.detached:
      case AppLifecycleState.inactive:
        break;
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
