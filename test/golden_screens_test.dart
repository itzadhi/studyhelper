import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studyhelper/core/bridge/studyhelper_api.g.dart';
import 'package:studyhelper/core/theme/app_theme.dart';
import 'package:studyhelper/features/cooldown/presentation/cooldown_screen.dart';
import 'package:studyhelper/features/home/presentation/home_screen.dart';
import 'package:studyhelper/features/onboarding/application/onboarding_controller.dart';
import 'package:studyhelper/l10n/app_localizations.dart';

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
  Future<bool> getNsfwBlockEnabled() async => true;

  @override
  Future<void> setNsfwBlockEnabled(bool enabled) async {}

  @override
  Future<List<String>> getCustomNsfwPatterns() async => const [];

  @override
  Future<void> setCustomNsfwPatterns(List<String> patterns) async {}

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
  Future<VpnState> getVpnState() async => VpnState(
    hasConsent: true,
    isRunning: false,
    quickBlockEnabled: true,
    blockedPackages: const [],
    activeBlockedPackages: const [],
    groups: const [],
    blockOnUsageLimit: false,
    blockOnOvernight: false,
    blockOnFocus: false,
    editWindowOpen: true,
    editWindowRemainingSeconds: 0,
    todayBlockedAttempts: 0,
    sharedUidWarnings: const [],
  );

  @override
  Future<bool> setInternetBlock(String packageName, bool enabled) async => true;

  @override
  Future<bool> setVpnGroup(VpnGroup group) async => true;

  @override
  Future<bool> deleteVpnGroup(String groupId) async => true;

  @override
  Future<bool> setVpnQuickToggle(bool enabled) async => true;

  @override
  Future<bool> setVpnTriggerOptions(
    bool blockOnUsageLimit,
    bool blockOnOvernight,
    bool blockOnFocus,
  ) async => true;

  @override
  Future<bool> openVpnEditWindow(String pin) async => true;

  @override
  Future<List<VpnAttemptStat>> getBlockedAttemptStats() async => const [];

  @override
  Future<VpnHardeningStatus> getVpnHardeningStatus() async =>
      VpnHardeningStatus(
        hasConsent: true,
        isRunning: false,
        isAlwaysOn: false,
        isLockdown: false,
        batteryExempt: false,
        settingsGuardActive: false,
        rulesIntegrityValid: true,
      );

  @override
  Future<VpnDiagnostics> getVpnDiagnostics() async => VpnDiagnostics(
    hasConsent: true,
    isRunning: false,
    allowedPackageCount: 0,
    lastException: '',
    packetsRead: 0,
    packetsDropped: 0,
    fastFailSent: 0,
    activeRuleSet: const [],
    lastSyncEpochMs: 0,
    anotherVpnActive: false,
  );

  @override
  Future<void> requestVpnConsent() async {}

  @override
  Future<void> openVpnSettings() async {}

  @override
  Future<void> openExternalUrl(String url) async {}

  @override
  Future<InvincibleWindowState> getInvincibleWindowState() async =>
      InvincibleWindowState(
        enabled: false,
        isOpen: true,
        windowStartMinute: 21 * 60,
        timezoneId: 'UTC',
        pendingStartMinute: -1,
        remainingSeconds: 0,
        opensAtLabel: '21:00',
        notifyOnOpen: true,
        timezoneMismatch: false,
      );

  @override
  Future<bool> enableInvincibleMode(
    int startMinute,
    String timezoneId,
    String phrase,
  ) async => true;

  @override
  Future<bool> scheduleInvincibleWindowTime(int newStartMinute) async => true;

  @override
  Future<bool> confirmInvincibleTimezone(String newTimezoneId) async => true;

  @override
  Future<bool> setInvincibleWindowNotify(bool notify) async => true;

  @override
  Future<PerAppRestrictionState> getPerAppRestriction(
    String packageName,
  ) async => PerAppRestrictionState(
    packageName: packageName,
    appName: packageName,
    dailyTimerMinutes: 0,
    todayUsedSeconds: 0,
    launchLimit: 0,
    todayLaunchCount: 0,
    activeStartMinute: -1,
    activeEndMinute: -1,
    reminderStyle: AppReminderStyle.toast,
    internetBlocked: false,
  );

  @override
  Future<bool> savePerAppRestriction(PerAppRestrictionState rule) async => true;

  @override
  Future<void> launchApp(String packageName) async {}

  @override
  Future<void> openAppSystemSettings(String packageName) async {}

  @override
  Future<List<SessionUndoItem>> getSessionUndos() async => const [];

  @override
  Future<bool> undoSessionChange(int undoId) async => true;

  @override
  Future<List<PendingRemovalItem>> getPendingRemovals() async => const [];

  @override
  Future<bool> requestRuleRemoval(
    String targetType,
    String targetId,
    String label,
    String pin,
  ) async => true;

  @override
  Future<void> cancelRemovalRequest(int removalId) async {}

  @override
  Future<int> executeMaturedRemovals() async => 0;

  @override
  Future<AppVersionInfo> getAppVersionInfo() async => AppVersionInfo(
    versionName: '1.0.0',
    versionCode: 1,
    lastSeenVersionCode: 1,
    onlineCheckSupported: false,
    autoCheckEnabled: false,
  );

  @override
  Future<void> markChangelogSeen(int versionCode) async {}

  @override
  Future<void> setAutoUpdateCheck(bool enabled) async {}

  @override
  Future<RemoteReleaseInfo?> checkForUpdatesNow() async => null;
}

Widget _wrapScreen(Widget child, ThemeMode mode) {
  return ProviderScope(
    overrides: [
      hostApiProvider.overrideWithValue(_GoldenFakeApi()),
      initialThemeModeProvider.overrideWithValue(mode),
    ],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: mode,
      home: child,
    ),
  );
}

class _TolerantGoldenComparator extends LocalFileComparator {
  _TolerantGoldenComparator(super.testFile);

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final result = await GoldenFileComparator.compareLists(
      imageBytes,
      await getGoldenBytes(golden),
    );
    if (!result.passed && result.diffPercent <= 0.025) {
      return true;
    }
    if (!result.passed) {
      final error = await generateFailureOutput(result, golden, basedir);
      throw FlutterError(error);
    }
    return result.passed;
  }
}

void main() {
  final prevComparator = goldenFileComparator;
  if (prevComparator is LocalFileComparator) {
    goldenFileComparator = _TolerantGoldenComparator(
      Uri.parse('test/golden_screens_test.dart'),
    );
  }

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
