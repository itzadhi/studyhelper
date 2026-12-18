import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studyhelper/core/bridge/studyhelper_api.g.dart';
import 'package:studyhelper/features/changelog/domain/changelog_models.dart';
import 'package:studyhelper/features/onboarding/application/onboarding_controller.dart';

final changelogReleasesProvider = FutureProvider<List<ChangelogRelease>>((
  ref,
) async {
  final raw = await rootBundle.loadString('assets/changelog.json');
  return ChangelogParser.parse(raw);
});

final appVersionInfoProvider =
    AsyncNotifierProvider<AppVersionController, AppVersionInfo>(
      AppVersionController.new,
    );

class AppVersionController extends AsyncNotifier<AppVersionInfo> {
  @override
  Future<AppVersionInfo> build() =>
      ref.watch(hostApiProvider).getAppVersionInfo();

  Future<void> markSeen(int versionCode) async {
    await ref.read(hostApiProvider).markChangelogSeen(versionCode);
    state = AsyncData(await ref.read(hostApiProvider).getAppVersionInfo());
  }

  Future<void> setAutoCheck(bool enabled) async {
    await ref.read(hostApiProvider).setAutoUpdateCheck(enabled);
    state = AsyncData(await ref.read(hostApiProvider).getAppVersionInfo());
  }

  Future<RemoteReleaseInfo?> checkNow() async {
    final res = await ref.read(hostApiProvider).checkForUpdatesNow();
    state = AsyncData(await ref.read(hostApiProvider).getAppVersionInfo());
    return res;
  }
}
