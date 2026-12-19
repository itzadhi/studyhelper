import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studyhelper/core/bridge/studyhelper_api.g.dart';
import 'package:studyhelper/features/onboarding/application/onboarding_controller.dart';

final antiDoomConfigProvider =
    AsyncNotifierProvider<CooldownController, AntiDoomConfig>(
      CooldownController.new,
    );

class CooldownController extends AsyncNotifier<AntiDoomConfig> {
  @override
  Future<AntiDoomConfig> build() async {
    return ref.read(hostApiProvider).getAntiDoomConfig();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(hostApiProvider).getAntiDoomConfig(),
    );
  }

  Future<void> save({
    required bool enabled,
    required int usageMinutes,
    required int blockMinutes,
  }) async {
    final prev = state.valueOrNull;
    await ref
        .read(hostApiProvider)
        .setAntiDoomConfig(enabled, usageMinutes, blockMinutes);
    state = AsyncData(
      AntiDoomConfig(
        enabled: enabled,
        usageMinutes: usageMinutes,
        blockMinutes: blockMinutes,
        cooldownRemainingSeconds: enabled
            ? (prev?.cooldownRemainingSeconds ?? 0)
            : 0,
      ),
    );
  }
}
