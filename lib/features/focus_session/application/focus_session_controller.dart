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

  Future<void> start(int durationMinutes) async {
    await ref.read(hostApiProvider).startFocusSession(durationMinutes);
    final updated = FocusSessionState(
      active: true,
      durationMinutes: durationMinutes,
      remainingSeconds: durationMinutes * 60,
    );
    state = AsyncData(updated);
    _syncTicker(updated);
  }

  Future<void> stop() async {
    await ref.read(hostApiProvider).stopFocusSession();
    _ticker?.cancel();
    final currentDuration = state.valueOrNull?.durationMinutes ?? 25;
    state = AsyncData(
      FocusSessionState(
        active: false,
        durationMinutes: currentDuration,
        remainingSeconds: 0,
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
          ),
        );
      } else {
        state = AsyncData(
          FocusSessionState(
            active: true,
            durationMinutes: latest.durationMinutes,
            remainingSeconds: nextSec,
          ),
        );
      }
    });
  }
}

String formatCountdownMmSs(int totalSeconds) {
  final mins = totalSeconds ~/ 60;
  final secs = totalSeconds % 60;
  return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
}
