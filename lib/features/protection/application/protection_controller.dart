import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studyhelper/core/bridge/studyhelper_api.g.dart';
import 'package:studyhelper/features/onboarding/application/onboarding_controller.dart';

final protectionStateProvider =
    AsyncNotifierProvider<ProtectionController, ProtectionState>(
      ProtectionController.new,
    );

class ProtectionController extends AsyncNotifier<ProtectionState> {
  @override
  Future<ProtectionState> build() async {
    return ref.read(hostApiProvider).getProtectionState();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(hostApiProvider).getProtectionState(),
    );
  }

  Future<bool> enableProtection(String pin) async {
    final ok = await ref.read(hostApiProvider).enableProtection(pin);
    if (ok) await refresh();
    return ok;
  }

  Future<bool> requestDisable(String pin, String phrase) async {
    final ok = await ref.read(hostApiProvider).requestDisable(pin, phrase);
    if (ok) await refresh();
    return ok;
  }

  Future<bool> requestPinReset(String phrase) async {
    final ok = await ref.read(hostApiProvider).requestPinReset(phrase);
    if (ok) await refresh();
    return ok;
  }

  Future<void> cancelRequest() async {
    final updated = await ref.read(hostApiProvider).cancelRequest();
    state = AsyncData(updated);
  }

  Future<bool> completeDisable(String pin) async {
    final ok = await ref.read(hostApiProvider).completeDisable(pin);
    if (ok) await refresh();
    return ok;
  }

  Future<List<String>> getTamperLog() =>
      ref.read(hostApiProvider).getTamperLog();

  Future<List<String>> getClockEvents() =>
      ref.read(hostApiProvider).getClockEvents();
}

final enhancedBackendProvider =
    AsyncNotifierProvider<EnhancedBackendController, EnhancedBackendState>(
      EnhancedBackendController.new,
    );

class EnhancedBackendController extends AsyncNotifier<EnhancedBackendState> {
  @override
  Future<EnhancedBackendState> build() async {
    return ref.read(hostApiProvider).getBackendState();
  }

  Future<void> refresh() async {
    state = await AsyncValue.guard(
      () => ref.read(hostApiProvider).getBackendState(),
    );
  }

  Future<bool> startGuidedSetup() async {
    final ok = await ref.read(hostApiProvider).startGuidedSetup();
    await refresh();
    return ok;
  }

  Future<void> setFeature(String feature, bool enabled) async {
    await ref.read(hostApiProvider).setEnhancedFeature(feature, enabled);
    await refresh();
  }

  Future<bool> reactivate() async {
    final ok = await ref.read(hostApiProvider).reactivateProtection();
    await refresh();
    return ok;
  }

  Future<List<String>> getPrivilegedLog() =>
      ref.read(hostApiProvider).getPrivilegedLog();
}

String formatDaysHoursMinutes(int totalSeconds) {
  if (totalSeconds <= 0) return '0m';
  final days = totalSeconds ~/ 86400;
  final hours = (totalSeconds % 86400) ~/ 3600;
  final mins = (totalSeconds % 3600) ~/ 60;
  if (days > 0) return '${days}d ${hours}h ${mins}m';
  if (hours > 0) return '${hours}h ${mins}m';
  return '${mins}m';
}
