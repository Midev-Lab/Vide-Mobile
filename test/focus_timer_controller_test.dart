import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:vide/services/app_storage_service.dart';
import 'package:vide/features/focus_timer/focus_timer_stats_repository.dart';
import 'package:vide/providers/focus_timer_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('running and paused focus sessions restore from storage', () async {
    SharedPreferences.setMockInitialValues({});
    final clock = _MutableClock(DateTime(2026, 11, 26, 10));
    final controller = FocusTimerController(
      storage: AppStorageService(),
      clock: clock.call,
    );
    await controller.restore();
    await controller.selectMinutes(45);
    await controller.start();

    final runningRestore = FocusTimerController(
      storage: AppStorageService(),
      clock: clock.call,
    );
    await runningRestore.restore();

    expect(runningRestore.state, FocusTimerState.running);
    expect(runningRestore.selectedMinutes, 45);
    expect(runningRestore.endTime, controller.endTime);

    clock.advance(const Duration(minutes: 1));
    controller.didChangeAppLifecycleState(AppLifecycleState.resumed);
    expect(controller.remaining, const Duration(minutes: 44));
    await controller.pause();

    final pausedRestore = FocusTimerController(
      storage: AppStorageService(),
      clock: clock.call,
    );
    await pausedRestore.restore();

    expect(pausedRestore.state, FocusTimerState.paused);
    expect(pausedRestore.pausedRemaining, const Duration(minutes: 44));

    await pausedRestore.resume();
    expect(pausedRestore.state, FocusTimerState.running);
    expect(pausedRestore.endTime, clock.value.add(const Duration(minutes: 44)));

    await pausedRestore.endSession();
    expect(pausedRestore.state, FocusTimerState.idle);

    await pausedRestore.selectExactMinutes(10);
    await pausedRestore.start();
    expect(pausedRestore.endTime, clock.value.add(const Duration(minutes: 10)));
    clock.advance(const Duration(minutes: 2));
    pausedRestore.didChangeAppLifecycleState(AppLifecycleState.resumed);
    expect(pausedRestore.remaining, const Duration(minutes: 8));
    await pausedRestore.endSession();

    controller.dispose();
    runningRestore.dispose();
    pausedRestore.dispose();
  });

  test('focus durations format as mm:ss or h:mm:ss', () {
    expect(formatFocusDuration(const Duration(minutes: 25)), '25:00');
    expect(
      formatFocusDuration(const Duration(hours: 1, seconds: 2)),
      '1:00:02',
    );
  });

  test('sign out clears the persisted focus session', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = AppStorageService();
    final controller = FocusTimerController(storage: storage);
    await controller.restore();
    await controller.selectMinutes(45);
    await controller.start();

    await controller.resetForSignOut();

    expect(controller.state, FocusTimerState.idle);
    expect(await storage.getString('focus_timer.session.v1'), isNull);
    controller.dispose();

    final restored = FocusTimerController(storage: storage);
    await restored.restore();
    expect(restored.state, FocusTimerState.idle);
    restored.dispose();
  });

  test(
    'slider duration snaps to five minutes and exact input is preserved',
    () async {
      SharedPreferences.setMockInitialValues({});
      final controller = FocusTimerController(storage: AppStorageService());
      await controller.restore();

      await controller.selectMinutes(33);
      expect(controller.selectedMinutes, 35);
      await controller.selectMinutes(121);
      expect(controller.selectedMinutes, 120);

      await controller.selectExactMinutes(1);
      expect(controller.selectedMinutes, 1);
      await controller.selectExactMinutes(180);
      expect(controller.selectedMinutes, 180);
      await expectLater(controller.selectExactMinutes(181), throwsRangeError);

      controller.dispose();
    },
  );

  test(
    'an expired session enters finished and emits one completion event',
    () async {
      SharedPreferences.setMockInitialValues({});
      final clock = _MutableClock(DateTime(2026, 11, 26, 10));
      final controller = FocusTimerController(
        storage: AppStorageService(),
        clock: clock.call,
      );
      var completionEvents = 0;
      controller.onSessionFinished = () => completionEvents++;

      await controller.restore();
      await controller.start();
      clock.advance(const Duration(minutes: 26));
      controller.didChangeAppLifecycleState(AppLifecycleState.resumed);

      expect(controller.state, FocusTimerState.finished);
      expect(completionEvents, 1);
      expect(controller.endTime, isNull);

      await controller.selectExactMinutes(1);
      await controller.start();
      expect(controller.state, FocusTimerState.running);
      expect(controller.remaining, const Duration(minutes: 1));

      await controller.endSession();
      controller.dispose();
    },
  );

  test(
    'completed timer sessions are recorded with their selected duration',
    () async {
      SharedPreferences.setMockInitialValues({});
      final clock = _MutableClock(DateTime(2026, 11, 26, 10));
      final controller = FocusTimerController(
        storage: AppStorageService(),
        clock: clock.call,
      );
      final statsRepository = LocalFocusTimerStatsRepository(
        storage: AppStorageService(),
      );
      await controller.restore();
      await controller.selectExactMinutes(5);
      late Future<void> recording;
      controller.onSessionFinished = () {
        final sessionId = controller.sessionId;
        if (sessionId == null) return;
        recording = statsRepository.recordCompletedSession(
          sessionId: sessionId,
          completedMinutes: controller.selectedMinutes,
        );
      };

      await controller.start();
      clock.advance(const Duration(minutes: 5, seconds: 1));
      controller.didChangeAppLifecycleState(AppLifecycleState.resumed);
      await recording;

      final stats = await statsRepository.loadStats();
      expect(stats.totalMinutesStudied, 5);
      expect(stats.completedSprints, 1);
      expect(stats.studyPoints, 5);
      controller.dispose();
    },
  );

  test(
    'a running session that expired while closed restores as finished',
    () async {
      SharedPreferences.setMockInitialValues({});
      final startTime = DateTime(2026, 11, 26, 10);
      final controller = FocusTimerController(
        storage: AppStorageService(),
        clock: () => startTime,
      );
      await controller.restore();
      await controller.start();
      controller.dispose();

      final restored = FocusTimerController(
        storage: AppStorageService(),
        clock: () => startTime.add(const Duration(minutes: 26)),
      );
      var completionEvents = 0;
      restored.onSessionFinished = () => completionEvents++;
      await restored.restore();

      expect(restored.state, FocusTimerState.finished);
      expect(completionEvents, 1);
      await restored.endSession();
      restored.dispose();
    },
  );
}

class _MutableClock {
  _MutableClock(this.value);

  DateTime value;

  DateTime call() => value;

  void advance(Duration duration) {
    value = value.add(duration);
  }
}
