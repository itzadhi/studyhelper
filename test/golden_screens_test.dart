import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studyhelper/core/bridge/studyhelper_api.g.dart';
import 'package:studyhelper/core/theme/app_theme.dart';
import 'package:studyhelper/features/cooldown/presentation/cooldown_screen.dart';
import 'package:studyhelper/features/home/presentation/home_screen.dart';
import 'package:studyhelper/features/onboarding/application/onboarding_controller.dart';

class _GoldenFakeApi extends StudyHelperHostApi {
  @override
  Future<PermissionStatus> getPermissionStatus() async => PermissionStatus(
    usageAccess: true,
    accessibility: true,
    overlay: true,
    notifications: true,
    batteryOptimization: true,
    deviceAdmin: false,
  );

  @override
  Future<void> requestPermission(PermissionType type) async {}

  @override
  Future<void> openOemBatterySettings() async {}

  @override
  Future<List<AppInfo>> getInstalledApps(bool includeIcons) async => [
    AppInfo(
      packageName: 'com.example.social',
      appName: 'SocialScroll',
      isMonitored: true,
    ),
    AppInfo(
      packageName: 'com.example.video',
      appName: 'VideoStream',
      isMonitored: true,
    ),
  ];

  @override
  Future<List<String>> getMonitoredPackages() async => [
    'com.example.social',
    'com.example.video',
  ];

  @override
  Future<void> setAppMonitored(String packageName, bool monitored) async {}

  @override
  Future<void> setMonitoredPackages(List<String> packages) async {}

  @override
  Future<UsageStatsSnapshot> getUsageStats() async => UsageStatsSnapshot(
    hasUsageAccess: true,
    todayTotalSeconds: 4380,
    todayHourlyMinutes: [
      0,
      0,
      0,
      0,
      0,
      0,
      15,
      35,
      10,
      45,
      70,
      30,
      85,
      45,
      120,
      60,
      20,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
    ],
    weeklyPoints: [
      DailyUsagePoint(dayLabel: 'Mon', totalMinutes: 90),
      DailyUsagePoint(dayLabel: 'Tue', totalMinutes: 73),
      DailyUsagePoint(dayLabel: 'Wed', totalMinutes: 50),
    ],
    appUsages: [
      AppUsageSummary(
        packageName: 'com.example.social',
        appName: 'SocialScroll',
        totalSeconds: 4380,
        isMonitored: true,
      ),
    ],
    todaySessions: [
      UsageSession(
        packageName: 'com.example.social',
        appName: 'SocialScroll',
        startMillis: 1700000000000,
        endMillis: 1700000900000,
        isMonitored: true,
      ),
    ],
  );

  @override
  Future<AntiDoomConfig> getAntiDoomConfig() async => AntiDoomConfig(
    enabled: true,
    usageMinutes: 5,
    blockMinutes: 5,
    cooldownRemainingSeconds: 0,
    reelLimitEnabled: false,
    maxReels: 10,
    currentReelCount: 0,
  );

  @override
  Future<void> setAntiDoomConfig(
    bool enabled,
    int usageMinutes,
    int blockMinutes,
    bool reelLimitEnabled,
    int maxReels,
  ) async {}

  @override
  Future<String> getLocale() async => 'en';

  @override
  Future<void> setLocale(String localeCode) async {}

  @override
  Future<AppThemeMode> getThemeMode() async => AppThemeMode.dark;

  @override
  Future<void> setThemeMode(AppThemeMode mode) async {}

  @override
  Future<FocusSessionState> getFocusSessionState() async => FocusSessionState(
    active: false,
    durationMinutes: 25,
    remainingSeconds: 0,
    locked: false,
  );

  @override
  Future<void> startFocusSession(int durationMinutes, bool locked) async {}

  @override
  Future<void> stopFocusSession() async {}

  @override
  Future<OvernightConfig> getOvernightConfig() async => OvernightConfig(
    enabled: false,
    startHour: 22,
    startMinute: 0,
    endHour: 7,
    endMinute: 0,
    nightStreak: 0,
    isCurrentlyBlocking: false,
  );

  @override
  Future<void> setOvernightConfig(
    bool enabled,
    int startHour,
    int startMinute,
    int endHour,
    int endMinute,
  ) async {}

  @override
  Future<ProtectionState> getProtectionState() async => ProtectionState(
    status: ProtectionLevel.unprotected,
    remainingSeconds: 0,
    unlockWindowRemainingSeconds: 0,
    hasWriteSecureSettings: false,
    hasPin: false,
  );

  @override
  Future<bool> enableProtection(String pin) async => true;

  @override
  Future<bool> requestDisable(String pin, String phrase) async => true;

  @override
  Future<bool> requestPinReset(String phrase) async => true;

  @override
  Future<ProtectionState> cancelRequest() async => getProtectionState();

  @override
  Future<bool> completeDisable(String pin) async => true;

  @override
  Future<List<String>> getTamperLog() async => const [];

  @override
  Future<List<String>> getClockEvents() async => const [];

  @override
  Future<EnhancedBackendState> getBackendState() async => EnhancedBackendState(
    kind: PrivilegedBackendKind.none,
    isRunning: false,
    uid: -1,
    isDevMode: true,
    companionInstalled: false,
    selfHealA11y: true,
    adbLockdown: true,
    devOptionsGuard: true,
    appOpsKeeper: true,
    adbStartCommand: 'adb shell ...',
    sessionToken: 'test-token',
    restoreSettingsSummary: 'No overrides',
  );

  @override
  Future<bool> startGuidedSetup() async => false;

  @override
  Future<void> setEnhancedFeature(String feature, bool enabled) async {}

  @override
  Future<List<String>> getPrivilegedLog() async => const [];

  @override
  Future<String> getRestoreSettings() async => 'No overrides';

  @override
  Future<bool> reactivateProtection() async => false;
}

Widget _wrapScreen(Widget child, ThemeMode mode) {
  return ProviderScope(
    overrides: [
      hostApiProvider.overrideWithValue(_GoldenFakeApi()),
      initialThemeModeProvider.overrideWithValue(mode),
    ],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: mode,
      home: child,
    ),
  );
}

void main() {
  for (final entry in [('light', ThemeMode.light), ('dark', ThemeMode.dark)]) {
    final label = entry.$1;
    final mode = entry.$2;

    testWidgets('Golden: HomeScreen ($label)', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_wrapScreen(const HomeScreen(), mode));
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/home_$label.png'),
      );
    });

    testWidgets('Golden: StatsTab ($label)', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_wrapScreen(const HomeScreen(), mode));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.bar_chart_rounded));
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/stats_$label.png'),
      );
    });

    testWidgets('Golden: CooldownScreen ($label)', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_wrapScreen(const CooldownScreen(), mode));
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/cooldown_$label.png'),
      );
    });
  }
}
