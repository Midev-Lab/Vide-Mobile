import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:cross_file/cross_file.dart';
import 'package:go_router/go_router.dart';

import 'package:vide/utils/app_routes.dart';
import 'package:vide/widgets/app_shell.dart';
import 'package:vide/theme.dart';
import 'package:vide/screens/blank_screen.dart';
import 'package:vide/services/camera_preview_service.dart';
import 'package:vide/screens/all_chats_screen.dart';
import 'package:vide/screens/attach_menu_screen.dart';
import 'package:vide/screens/chat_home_screen.dart';
import 'package:vide/screens/chat_screen.dart';
import 'package:vide/screens/scanner_screen.dart';
import 'package:vide/screens/sidebar_active_chat_screen.dart';
import 'package:vide/screens/debug_screen_gallery_screen.dart';
import 'package:vide/features/flashcards/screens/flashcards/flashcards_screen.dart';
import 'package:vide/features/focus_timer/screens/focus_timer/focus_timer_screen.dart';
import 'package:vide/screens/focus_session_popover_screen.dart';
import 'package:vide/screens/app_drawer_screen.dart';
import 'package:vide/screens/study_profile_edit_screen.dart';
import 'package:vide/screens/study_profile_screen.dart';
import 'package:vide/screens/study_mode_sheet_screen.dart';
import 'package:vide/features/auth/screens/create_account/create_account_screen.dart';
import 'package:vide/features/auth/screens/reset_password/reset_password_screen.dart';
import 'package:vide/features/auth/screens/reset_password/reset_link_sent_screen.dart';
import 'package:vide/features/auth/screens/sign_in/sign_in_screen.dart';
import 'package:vide/features/auth/auth_controller.dart';
import 'package:vide/features/auth/screens/auth_boot_screen.dart';
import 'package:vide/features/onboarding/screens/onboarding/onboarding_screen.dart';
import 'package:vide/features/onboarding/screens/get_started/get_started_screen.dart';

/// Application router configuration.
class AppRouter {
  AppRouter._();

  static final rootNavigatorKey = GlobalKey<NavigatorState>();

  static GoRouter create({required AuthController authController}) {
    return GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: AppRoutes.authBoot,
      refreshListenable: authController,
      redirect: (context, state) {
        final path = state.uri.path;
        if (path == AppRoutes.chat &&
            state.extra == AppRoutes.authPreviewNavigationExtra) {
          return null;
        }

        const publicRoutes = {
          AppRoutes.authBoot,
          AppRoutes.getStarted,
          AppRoutes.signIn,
          AppRoutes.createAccount,
          AppRoutes.resetPassword,
          AppRoutes.resetLinkSent,
          AppRoutes.terms,
          AppRoutes.privacy,
          AppRoutes.onboarding,
        };

        if (authController.status == AuthStatus.loading) {
          return path == AppRoutes.authBoot ? null : AppRoutes.authBoot;
        }

        if (!authController.introStateLoaded) {
          return path == AppRoutes.authBoot ? null : AppRoutes.authBoot;
        }

        if (authController.shouldShowIntro) {
          if (path == AppRoutes.onboarding || path == AppRoutes.getStarted) {
            return null;
          }
          return AppRoutes.onboarding;
        }

        if (authController.shouldRouteAsSignedIn) {
          if (path == AppRoutes.blank ||
              path == AppRoutes.authBoot ||
              publicRoutes.contains(path)) {
            return AppRoutes.chat;
          }
          return null;
        }

        if (path == AppRoutes.authBoot ||
            path == AppRoutes.blank ||
            path == AppRoutes.onboarding) {
          return AppRoutes.signIn;
        }
        if (path == AppRoutes.getStarted &&
            state.extra != AppRoutes.getStartedFlowExtra) {
          return AppRoutes.signIn;
        }
        if (!publicRoutes.contains(path) &&
            !(kDebugMode && path == AppRoutes.debugScreenGallery)) {
          return AppRoutes.signIn;
        }
        return null;
      },
      routes: [
        GoRoute(
          path: AppRoutes.blank,
          name: AppRoutes.blankName,
          builder: (context, state) => const BlankScreen(),
        ),
        GoRoute(
          path: AppRoutes.authBoot,
          name: AppRoutes.authBootName,
          builder: (context, state) => const AuthBootScreen(),
        ),
        GoRoute(
          path: AppRoutes.signIn,
          name: AppRoutes.signInName,
          builder: (context, state) => SignInScreen(
            showBackButton:
                state.extra == AppRoutes.signInFromGetStartedExtra,
          ),
        ),
        GoRoute(
          path: AppRoutes.createAccount,
          name: AppRoutes.createAccountName,
          builder: (context, state) => CreateAccountScreen(
            showBackButton:
                state.extra == AppRoutes.createAccountFromSignInExtra,
          ),
        ),
        GoRoute(
          path: AppRoutes.onboarding,
          name: AppRoutes.onboardingName,
          builder: (context, state) => const OnboardingScreen(),
        ),
        GoRoute(
          path: AppRoutes.getStarted,
          name: AppRoutes.getStartedName,
          builder: (context, state) => GetStartedScreen(
            onGetStarted: () async {
              await authController.completeIntro();
              if (!context.mounted) return;
              context.pushNamed(
                AppRoutes.signInName,
                extra: AppRoutes.signInFromGetStartedExtra,
              );
            },
          ),
        ),
        GoRoute(
          path: AppRoutes.resetPassword,
          name: AppRoutes.resetPasswordName,
          builder: (context, state) => const ResetPasswordScreen(),
        ),
        GoRoute(
          path: AppRoutes.terms,
          name: AppRoutes.termsName,
          builder: (context, state) => const BlankScreen(),
        ),
        GoRoute(
          path: AppRoutes.privacy,
          name: AppRoutes.privacyName,
          builder: (context, state) => const BlankScreen(),
        ),
        GoRoute(
          path: AppRoutes.resetLinkSent,
          name: AppRoutes.resetLinkSentName,
          builder: (context, state) =>
              ResetLinkSentScreen(email: state.extra as String? ?? ''),
        ),
        GoRoute(
          path: AppRoutes.appDrawer,
          name: AppRoutes.appDrawerName,
          builder: (context, state) => const AppDrawerScreen(),
        ),
        ShellRoute(
          builder: (context, state, child) => AppShell(
            currentPath: state.uri.path,
            onSignOut: authController.signOut,
            child: child,
          ),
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
                if (controller is! CameraPreviewService) {
                  throw StateError(
                    'The scanner route requires a CameraPreviewService.',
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
                  reverseTransitionDuration:
                      AppMotion.attachSheetScannerDuration,
                  child: ScannerScreen(controller: controller),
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
              onResetIntro: authController.resetIntroForDebug,
              onSimulateAbsence:
                  authController.simulateEightDayAbsenceForDebug,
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
}
