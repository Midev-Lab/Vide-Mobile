import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:vide/features/focus_timer/focus_timer_stats_repository.dart';
import 'package:vide/services/app_storage_service.dart';

final focusTimerStatsRepositoryProvider = Provider<FocusTimerStatsRepository>(
  (ref) => LocalFocusTimerStatsRepository(storage: AppStorageService()),
);

final focusTimerStatsProvider = FutureProvider<FocusTimerStats>(
  (ref) => ref.watch(focusTimerStatsRepositoryProvider).loadStats(),
);
