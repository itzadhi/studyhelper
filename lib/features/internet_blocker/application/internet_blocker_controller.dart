import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studyhelper/core/bridge/studyhelper_api.g.dart';
import 'package:studyhelper/features/onboarding/application/onboarding_controller.dart';

final vpnStateProvider = AsyncNotifierProvider<VpnStateController, VpnState>(
  VpnStateController.new,
);

final vpnHardeningProvider = FutureProvider<VpnHardeningStatus>((ref) async {
  ref.watch(vpnStateProvider);
  final api = ref.watch(hostApiProvider);
  return api.getVpnHardeningStatus();
});

final vpnAttemptStatsProvider = FutureProvider<List<VpnAttemptStat>>((
  ref,
) async {
  ref.watch(vpnStateProvider);
  final api = ref.watch(hostApiProvider);
  return api.getBlockedAttemptStats();
});

final vpnDiagnosticsProvider = FutureProvider<VpnDiagnostics>((ref) async {
  ref.watch(vpnStateProvider);
  final api = ref.watch(hostApiProvider);
  return api.getVpnDiagnostics();
});

class VpnStateController extends AsyncNotifier<VpnState> {
  @override
  Future<VpnState> build() async {
    final api = ref.watch(hostApiProvider);
    return api.getVpnState();
  }

  Future<void> refresh() async {
    final api = ref.read(hostApiProvider);
    state = AsyncData(await api.getVpnState());
  }

  Future<bool> toggleApp(String packageName, bool enabled) async {
    final api = ref.read(hostApiProvider);
    final ok = await api.setInternetBlock(packageName, enabled);
    if (ok) {
      if (enabled && !(state.valueOrNull?.hasConsent ?? true)) {
        await requestConsent();
      } else {
        await refresh();
      }
    }
    return ok;
  }

  Future<bool> setQuickToggle(bool enabled) async {
    final api = ref.read(hostApiProvider);
    final ok = await api.setVpnQuickToggle(enabled);
    if (ok) await refresh();
    return ok;
  }

  Future<bool> setTriggers({
    required bool blockOnUsageLimit,
    required bool blockOnOvernight,
    required bool blockOnFocus,
  }) async {
    final api = ref.read(hostApiProvider);
    final ok = await api.setVpnTriggerOptions(
      blockOnUsageLimit,
      blockOnOvernight,
      blockOnFocus,
    );
    if (ok) await refresh();
    return ok;
  }

  Future<bool> saveGroup(VpnGroup group) async {
    final api = ref.read(hostApiProvider);
    final ok = await api.setVpnGroup(group);
    if (ok) await refresh();
    return ok;
  }

  Future<bool> deleteGroup(String groupId) async {
    final api = ref.read(hostApiProvider);
    final ok = await api.deleteVpnGroup(groupId);
    if (ok) await refresh();
    return ok;
  }

  Future<bool> openEditWindow(String pin) async {
    final api = ref.read(hostApiProvider);
    final ok = await api.openVpnEditWindow(pin);
    if (ok) await refresh();
    return ok;
  }

  Future<void> requestConsent() async {
    final api = ref.read(hostApiProvider);
    await api.requestVpnConsent();
    await Future<void>.delayed(const Duration(milliseconds: 700));
    await refresh();
  }

  Future<void> openVpnSettings() async {
    final api = ref.read(hostApiProvider);
    await api.openVpnSettings();
  }
}
