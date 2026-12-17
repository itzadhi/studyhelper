import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studyhelper/features/onboarding/application/onboarding_controller.dart';

class NsfwConfigState {
  const NsfwConfigState({required this.enabled, required this.customPatterns});

  final bool enabled;
  final List<String> customPatterns;
}

final nsfwConfigProvider =
    AsyncNotifierProvider<NsfwConfigController, NsfwConfigState>(
      NsfwConfigController.new,
    );

class NsfwConfigController extends AsyncNotifier<NsfwConfigState> {
  @override
  Future<NsfwConfigState> build() async {
    final api = ref.read(hostApiProvider);
    final enabled = await api.getNsfwBlockEnabled();
    final patterns = await api.getCustomNsfwPatterns();
    return NsfwConfigState(enabled: enabled, customPatterns: patterns);
  }

  Future<void> setEnabled(bool enabled) async {
    await ref.read(hostApiProvider).setNsfwBlockEnabled(enabled);
    final prev = state.valueOrNull;
    state = AsyncData(
      NsfwConfigState(
        enabled: enabled,
        customPatterns: prev?.customPatterns ?? const [],
      ),
    );
  }

  Future<void> addPattern(String raw) async {
    final pat = raw.trim();
    if (pat.isEmpty) return;
    final prev = state.valueOrNull;
    final current = List<String>.from(prev?.customPatterns ?? const []);
    if (!current.contains(pat)) {
      current.add(pat);
      await ref.read(hostApiProvider).setCustomNsfwPatterns(current);
      state = AsyncData(
        NsfwConfigState(
          enabled: prev?.enabled ?? true,
          customPatterns: current,
        ),
      );
    }
  }

  Future<void> removePattern(String pat) async {
    final prev = state.valueOrNull;
    final current = List<String>.from(prev?.customPatterns ?? const [])
      ..remove(pat);
    await ref.read(hostApiProvider).setCustomNsfwPatterns(current);
    state = AsyncData(
      NsfwConfigState(enabled: prev?.enabled ?? true, customPatterns: current),
    );
  }
}
