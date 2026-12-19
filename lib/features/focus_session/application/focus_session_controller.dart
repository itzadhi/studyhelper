import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studyhelper/core/bridge/studyhelper_api.g.dart';
import 'package:studyhelper/features/onboarding/application/onboarding_controller.dart';

final focusSessionProvider =
    AsyncNotifierProvider<FocusSessionController, FocusSessionState>(
      FocusSessionController.new,
    );

class FocusSessionController extends AsyncNotifier<FocusSessionState> {
  Timer? _ticker;

  @override
  Future<FocusSessionState> build() async {
    ref.onDispose(() => _ticker?.cancel());
    final initial = await ref.read(hostApiProvider).getFocusSessionState();
    _syncTicker(initial);
    return initial;
  }

  Future<void> start(
    int durationMinutes, {
    bool locked = false,
    FocusDifficulty difficulty = FocusDifficulty.easy,
  }) async {
    final effectiveLocked = locked || difficulty == FocusDifficulty.hard;
    await ref
        .read(hostApiProvider)
        .startFocusSession(durationMinutes, effectiveLocked, difficulty);
    final updated = FocusSessionState(
      active: true,
      durationMinutes: durationMinutes,
      remainingSeconds: durationMinutes * 60,
      locked: effectiveLocked,
      difficulty: difficulty,
    );
    state = AsyncData(updated);
    _syncTicker(updated);
  }

  Future<void> stop() async {
    final current = state.valueOrNull;
    if (current != null && current.locked && current.active) {
      return;
    }
    await ref.read(hostApiProvider).stopFocusSession();
    _ticker?.cancel();
    final currentDuration = current?.durationMinutes ?? 25;
    final currentDifficulty = current?.difficulty ?? FocusDifficulty.easy;
    state = AsyncData(
      FocusSessionState(
        active: false,
        durationMinutes: currentDuration,
        remainingSeconds: 0,
        locked: false,
        difficulty: currentDifficulty,
      ),
    );
  }

  void _syncTicker(FocusSessionState current) {
    _ticker?.cancel();
    if (!current.active || current.remainingSeconds <= 0) return;

    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      final latest = state.valueOrNull;
      if (latest == null || !latest.active) {
        _ticker?.cancel();
        return;
      }
      final nextSec = latest.remainingSeconds - 1;
      if (nextSec <= 0) {
        _ticker?.cancel();
        state = AsyncData(
          FocusSessionState(
            active: false,
            durationMinutes: latest.durationMinutes,
            remainingSeconds: 0,
            locked: false,
            difficulty: latest.difficulty,
          ),
        );
      } else {
        state = AsyncData(
          FocusSessionState(
            active: true,
            durationMinutes: latest.durationMinutes,
            remainingSeconds: nextSec,
            locked: latest.locked,
            difficulty: latest.difficulty,
          ),
        );
      }
    });
  }
}

String formatCountdownMmSs(int totalSeconds) {
  final hours = totalSeconds ~/ 3600;
  final mins = (totalSeconds % 3600) ~/ 60;
  final secs = totalSeconds % 60;
  if (hours > 0) {
    return '$hours:${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }
  return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
}
