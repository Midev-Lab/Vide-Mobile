import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:vide/features/focus_timer/focus_timer_stats_repository.dart';
import 'package:vide/services/app_storage_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('records completed sessions once and awards one point per minute', () async {
    final repository = LocalFocusTimerStatsRepository(
      storage: AppStorageService(),
    );

    await repository.recordCompletedSession(
      sessionId: 'session-one',
      completedMinutes: 25,
    );
    await repository.recordCompletedSession(
      sessionId: 'session-one',
      completedMinutes: 25,
    );

    final stats = await repository.loadStats();
    expect(stats.totalMinutesStudied, 25);
    expect(stats.completedSprints, 1);
    expect(stats.studyPoints, 25);
  });
}
