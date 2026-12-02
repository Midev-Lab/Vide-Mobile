import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:cross_file/cross_file.dart';
import 'package:go_router/go_router.dart';

import 'package:vide/app/routes.dart';
import 'package:vide/app/widgets/app_shell.dart';
import 'package:vide/core/theme/theme.dart';
import 'package:vide/features/blank/screens/blank_screen.dart';
import 'package:vide/features/chat/data/services/camera_preview_controller.dart';
import 'package:vide/features/chat/screens/all_chats_screen.dart';
import 'package:vide/features/chat/screens/attach_menu_screen.dart';
import 'package:vide/features/chat/screens/chat_home_screen.dart';
import 'package:vide/features/chat/screens/chat_screen.dart';
import 'package:vide/features/chat/screens/scanner_screen.dart';
import 'package:vide/features/chat/screens/sidebar_active_chat_screen.dart';
import 'package:vide/features/debug/screens/debug_screen_gallery_screen.dart';
import 'package:vide/features/flashcards/screens/flashcards_screen.dart';
import 'package:vide/features/focus/screens/focus_session_popover_screen.dart';
import 'package:vide/features/focus/screens/focus_timer_screen.dart';
import 'package:vide/features/navigation/screens/app_drawer_screen.dart';
import 'package:vide/features/profile/screens/study_profile_edit_screen.dart';
import 'package:vide/features/profile/screens/study_profile_screen.dart';
import 'package:vide/features/study_mode/screens/study_mode_sheet_screen.dart';

/// Application router configuration.
class AppRouter {
  AppRouter._();

  static final rootNavigatorKey = GlobalKey<NavigatorState>();

  static final GoRouter router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.chat,
    routes: [
      GoRoute(
        path: AppRoutes.blank,
        name: AppRoutes.blankName,
        builder: (context, state) => const BlankScreen(),
      ),
      GoRoute(
        path: AppRoutes.appDrawer,
        name: AppRoutes.appDrawerName,
        builder: (context, state) => const AppDrawerScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) =>
            AppShell(currentPath: state.uri.path, child: child),
        routes: [
          GoRoute(
            path: AppRoutes.chat,
            name: AppRoutes.chatName,
            builder: (context, state) => const ChatScreen(),
          ),
          GoRoute(
            path: AppRoutes.sidebarActiveChat,
            name: AppRoutes.sidebarActiveChatName,
            builder: (context, state) => const SidebarActiveChatScreen(),
          ),
          GoRoute(
            path: AppRoutes.chatHome,
            name: AppRoutes.chatHomeName,
            builder: (context, state) => const ChatHomeScreen(),
          ),
          GoRoute(
            path: AppRoutes.flashcards,
            name: AppRoutes.flashcardsName,
            builder: (context, state) => const FlashcardsScreen(),
          ),
          GoRoute(
            path: AppRoutes.focusTimer,
            name: AppRoutes.focusTimerName,
            builder: (context, state) => const FocusTimerScreen(),
          ),
          GoRoute(
            path: AppRoutes.studyProfile,
            name: AppRoutes.studyProfileName,
            builder: (context, state) => const StudyProfileScreen(),
          ),
          GoRoute(
            path: AppRoutes.studyProfileEdit,
            name: AppRoutes.studyProfileEditName,
            builder: (context, state) => const StudyProfileEditScreen(),
          ),
          GoRoute(
            path: AppRoutes.allChats,
            name: AppRoutes.allChatsName,
            builder: (context, state) => const AllChatsScreen(),
          ),
          GoRoute(
            path: AppRoutes.scanner,
            name: AppRoutes.scannerName,
            pageBuilder: (context, state) {
              final controller = state.extra;
              if (controller is! CameraPreviewController) {
                throw StateError(
                  'The scanner route requires a CameraPreviewController.',
                );
              }
              final colors = AppColors.of(context);
              return CustomTransitionPage<XFile?>(
                opaque: false,
                barrierDismissible: false,
                barrierColor: colors.cameraScannerBackground.withValues(
                  alpha: AppOpacity.transparent,
                ),
                transitionDuration: AppMotion.attachSheetScannerDuration,
                reverseTransitionDuration: AppMotion.attachSheetScannerDuration,
                child: ScannerPage(controller: controller),
                transitionsBuilder:
                    (context, animation, secondaryAnimation, child) {
                      final curved = CurvedAnimation(
                        parent: animation,
                        curve: Curves.easeInOutCubic,
                      );
                      return FadeTransition(opacity: curved, child: child);
                    },
              );
            },
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.studyModeSheet,
        name: AppRoutes.studyModeSheetName,
        builder: (context, state) => const StudyModeSheetScreen(),
      ),
      GoRoute(
        path: AppRoutes.attachMenu,
        name: AppRoutes.attachMenuName,
        builder: (context, state) => const AttachMenuScreen(),
      ),
      GoRoute(
        path: AppRoutes.focusSessionPopover,
        name: AppRoutes.focusSessionPopoverName,
        builder: (context, state) => const FocusSessionPopoverScreen(),
      ),
      if (kDebugMode)
        GoRoute(
          path: AppRoutes.debugScreenGallery,
          name: AppRoutes.debugScreenGalleryName,
          builder: (context, state) => DebugScreenGalleryScreen(
            routes: const [
              (title: 'Blank', routeName: AppRoutes.blankName),
              (title: 'Chat', routeName: AppRoutes.chatName),
              (
                title: 'Sidebar active chat',
                routeName: AppRoutes.sidebarActiveChatName,
              ),
              (title: 'App drawer', routeName: AppRoutes.appDrawerName),
              (title: 'Chat home', routeName: AppRoutes.chatHomeName),
              (
                title: 'Study mode sheet',
                routeName: AppRoutes.studyModeSheetName,
              ),
              (title: 'Attach menu', routeName: AppRoutes.attachMenuName),
              (
                title: 'Focus session popover',
                routeName: AppRoutes.focusSessionPopoverName,
              ),
              (title: 'Flashcards', routeName: AppRoutes.flashcardsName),
              (title: 'Focus timer', routeName: AppRoutes.focusTimerName),
              (title: 'Study profile', routeName: AppRoutes.studyProfileName),
              (
                title: 'Study profile edit',
                routeName: AppRoutes.studyProfileEditName,
              ),
              (title: 'All chats', routeName: AppRoutes.allChatsName),
            ],
          ),
        ),
    ],
  );
}
