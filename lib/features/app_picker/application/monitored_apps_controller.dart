import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studyhelper/core/bridge/studyhelper_api.g.dart';
import 'package:studyhelper/features/onboarding/application/onboarding_controller.dart';

final installedAppsProvider =
    AsyncNotifierProvider<InstalledAppsController, List<AppInfo>>(
      InstalledAppsController.new,
    );

final monitoredAppsProvider = Provider<List<AppInfo>>((ref) {
  final apps = ref.watch(installedAppsProvider).valueOrNull ?? const [];
  return apps.where((a) => a.isMonitored).toList(growable: false);
});

class InstalledAppsController extends AsyncNotifier<List<AppInfo>> {
  @override
  Future<List<AppInfo>> build() async {
    return ref.read(hostApiProvider).getInstalledApps(true);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(hostApiProvider).getInstalledApps(true),
    );
  }

  Future<void> toggleApp(String packageName, bool monitored) async {
    final current = state.valueOrNull;
    if (current != null) {
      state = AsyncData([
        for (final app in current)
          if (app.packageName == packageName)
            AppInfo(
              packageName: app.packageName,
              appName: app.appName,
              isMonitored: monitored,
              iconBytes: app.iconBytes,
            )
          else
            app,
      ]);
    }
    await ref.read(hostApiProvider).setAppMonitored(packageName, monitored);
  }
}
