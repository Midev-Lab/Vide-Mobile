import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:vide/features/auth/auth_controller.dart';
import 'package:vide/features/auth/auth_repository.dart';
import 'package:vide/features/auth/mock_auth_service.dart';
import 'package:vide/services/app_storage_service.dart';
import 'package:vide/services/token_manager_service.dart';
import 'package:vide/utils/app_router.dart';

final authControllerProvider = ChangeNotifierProvider<AuthController>((ref) {
  final storage = AppStorageService();
  final tokenManager = TokenManagerService();
  final AuthRepository repository = MockAuthService(
    tokenManager: tokenManager,
  );
  final controller = AuthController(
    repository: repository,
    tokenManager: tokenManager,
    storage: storage,
  );
  unawaited(controller.restoreSession());

  ref.onDispose(() {
    tokenManager.dispose();
  });
  return controller;
});

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => ref.watch(authControllerProvider).repository,
);

final authStatusProvider = Provider<AuthStatus>(
  (ref) => ref.watch(authControllerProvider).status,
);

final authMessageProvider = Provider<String?>(
  (ref) => ref.watch(authControllerProvider).message,
);

final appRouterProvider = Provider<GoRouter>((ref) {
  final controller = ref.watch(authControllerProvider.notifier);
  final router = AppRouter.create(authController: controller);
  ref.onDispose(router.dispose);
  return router;
});
