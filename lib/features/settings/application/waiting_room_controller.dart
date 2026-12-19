import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studyhelper/core/bridge/studyhelper_api.g.dart';
import 'package:studyhelper/features/onboarding/application/onboarding_controller.dart';

final waitingRoomConfigProvider =
    AsyncNotifierProvider<WaitingRoomController, WaitingRoomConfig>(
      WaitingRoomController.new,
    );

class WaitingRoomUpdateResult {
  const WaitingRoomUpdateResult._({this.lockedUntilMessage});

  const WaitingRoomUpdateResult.ok() : this._();

  const WaitingRoomUpdateResult.locked(String message)
    : this._(lockedUntilMessage: message);

  final String? lockedUntilMessage;

  bool get isOk => lockedUntilMessage == null;
}

class WaitingRoomController extends AsyncNotifier<WaitingRoomConfig> {
  static const int defaultPauseSeconds = 12;

  @override
  Future<WaitingRoomConfig> build() async {
    return ref.read(hostApiProvider).getWaitingRoomConfig();
  }

  Future<void> refresh() async {
    state = AsyncData(await ref.read(hostApiProvider).getWaitingRoomConfig());
  }

  Future<WaitingRoomUpdateResult> updateConfig(WaitingRoomConfig next) async {
    try {
      await ref.read(hostApiProvider).setWaitingRoomConfig(next);
      state = AsyncData(next);
      return const WaitingRoomUpdateResult.ok();
    } on PlatformException catch (e) {
      if (e.code == 'LOCKED_UNTIL') {
        final opensAt = e.details is String ? (e.details as String).trim() : '';
        final message = opensAt.isNotEmpty
            ? 'Locked outside Invincible Window. Opens at $opensAt.'
            : (e.message?.trim().isNotEmpty == true
                  ? e.message!.trim()
                  : 'Locked outside Invincible Window.');
        return WaitingRoomUpdateResult.locked(message);
      }
      rethrow;
    }
  }

  Future<WaitingRoomUpdateResult> setMindfulBreathing(bool enabled) async {
    final current = state.valueOrNull ?? await _loadFallback();
    return updateConfig(
      WaitingRoomConfig(
        mindfulBreathingEnabled: enabled,
        brainGameEnabled: current.brainGameEnabled,
        pauseSeconds: current.pauseSeconds,
      ),
    );
  }

  Future<WaitingRoomUpdateResult> setBrainGame(bool enabled) async {
    final current = state.valueOrNull ?? await _loadFallback();
    return updateConfig(
      WaitingRoomConfig(
        mindfulBreathingEnabled: current.mindfulBreathingEnabled,
        brainGameEnabled: enabled,
        pauseSeconds: current.pauseSeconds,
      ),
    );
  }

  Future<WaitingRoomConfig> _loadFallback() async {
    try {
      return await ref.read(hostApiProvider).getWaitingRoomConfig();
    } catch (_) {
      return WaitingRoomConfig(
        mindfulBreathingEnabled: true,
        brainGameEnabled: false,
        pauseSeconds: defaultPauseSeconds,
      );
    }
  }
}
