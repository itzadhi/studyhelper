import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studyhelper/core/bridge/studyhelper_api.g.dart';
import 'package:studyhelper/features/onboarding/application/onboarding_controller.dart';

final invincibleWindowProvider =
    AsyncNotifierProvider<InvincibleWindowController, InvincibleWindowState>(
      InvincibleWindowController.new,
    );

class InvincibleWindowController extends AsyncNotifier<InvincibleWindowState> {
  @override
  Future<InvincibleWindowState> build() async {
    return ref.watch(hostApiProvider).getInvincibleWindowState();
  }

  Future<void> refresh() async {
    final api = ref.read(hostApiProvider);
    state = AsyncData(await api.getInvincibleWindowState());
  }

  Future<bool> enableMode({
    required int startMinute,
    required String timezoneId,
    required String phrase,
  }) async {
    final ok = await ref
        .read(hostApiProvider)
        .enableInvincibleMode(startMinute, timezoneId, phrase);
    if (ok) await refresh();
    return ok;
  }

  Future<bool> scheduleWindowTime(int newStartMinute) async {
    final ok = await ref
        .read(hostApiProvider)
        .scheduleInvincibleWindowTime(newStartMinute);
    if (ok) await refresh();
    return ok;
  }

  Future<bool> confirmTimezone(String newTimezoneId) async {
    final ok = await ref
        .read(hostApiProvider)
        .confirmInvincibleTimezone(newTimezoneId);
    if (ok) await refresh();
    return ok;
  }

  Future<bool> setNotifyOnOpen(bool notify) async {
    final ok = await ref
        .read(hostApiProvider)
        .setInvincibleWindowNotify(notify);
    if (ok) await refresh();
    return ok;
  }
}
