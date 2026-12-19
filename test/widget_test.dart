import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studyhelper/app/app.dart';
import 'package:studyhelper/core/bridge/studyhelper_api.g.dart';
import 'package:studyhelper/core/theme/app_theme.dart';
import 'package:studyhelper/features/focus_session/presentation/focus_session_screen.dart';
import 'package:studyhelper/features/onboarding/application/onboarding_controller.dart';
import 'package:studyhelper/features/settings/presentation/settings_tab.dart';
import 'package:studyhelper/l10n/app_localizations.dart';

class _FakeHostApi extends StudyHelperHostApi {
  _FakeHostApi(this._status, [List<AppInfo>? apps]) : _apps = apps ?? [];

  final PermissionStatus _status;
  final List<AppInfo> _apps;
  final List<PermissionType> requested = [];
  final Map<String, bool> toggledApps = {};
  AntiDoomConfig antiDoomConfig = AntiDoomConfig(
    enabled: false,
    usageMinutes: 5,
    blockMinutes: 5,
    cooldownRemainingSeconds: 0,
  );

  @override
  Future<PermissionStatus> getPermissionStatus() async => _status;

  @override
  Future<void> requestPermission(PermissionType type) async {
    requested.add(type);
  }

  @override
  Future<void> openOemBatterySettings() async {}

  @override
  Future<List<AppInfo>> getInstalledApps(bool includeIcons) async => _apps;

  @override
  Future<List<String>> getMonitoredPackages() async =>
      _apps.where((a) => a.isMonitored).map((a) => a.packageName).toList();

  @override
  Future<void> setAppMonitored(String packageName, bool monitored) async {
    toggledApps[packageName] = monitored;
  }

  @override
  Future<void> setMonitoredPackages(List<String> packages) async {}

  @override
  Future<UsageStatsSnapshot> getUsageStats() async => UsageStatsSnapshot(
    hasUsageAccess: true,
    todayTotalSeconds: 4380,
    todayHourlyMinutes: List.generate(24, (i) => i == 10 ? 45 : 5),
    weeklyPoints: [
      DailyUsagePoint(dayLabel: 'Mon', totalMinutes: 90),
      DailyUsagePoint(dayLabel: 'Tue', totalMinutes: 73),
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
  Future<AntiDoomConfig> getAntiDoomConfig() async => antiDoomConfig;

  @override
  Future<void> setAntiDoomConfig(
    bool enabled,
    int usageMinutes,
    int blockMinutes,
  ) async {
    antiDoomConfig = AntiDoomConfig(
      enabled: enabled,
      usageMinutes: usageMinutes,
      blockMinutes: blockMinutes,
      cooldownRemainingSeconds: 0,
    );
  }

  String _locale = 'en';

  @override
  Future<String> getLocale() async => _locale;

  @override
  Future<void> setLocale(String localeCode) async {
    _locale = localeCode;
  }

  AppThemeMode _themeMode = AppThemeMode.dark;

  @override
  Future<AppThemeMode> getThemeMode() async => _themeMode;

  @override
  Future<void> setThemeMode(AppThemeMode mode) async {
    _themeMode = mode;
  }

  FocusSessionState _focusState = FocusSessionState(
    active: false,
    durationMinutes: 25,
    remainingSeconds: 0,
    locked: false,
    difficulty: FocusDifficulty.easy,
  );

  @override
  Future<FocusSessionState> getFocusSessionState() async => _focusState;

  @override
  Future<void> startFocusSession(
    int durationMinutes,
    bool locked,
    FocusDifficulty difficulty,
  ) async {
    _focusState = FocusSessionState(
      active: true,
      durationMinutes: durationMinutes,
      remainingSeconds: durationMinutes * 60,
      locked: locked || difficulty == FocusDifficulty.hard,
      difficulty: difficulty,
    );
  }

  @override
  Future<void> stopFocusSession() async {
    if (_focusState.locked && _focusState.active) return;
    _focusState = FocusSessionState(
      active: false,
      durationMinutes: _focusState.durationMinutes,
      remainingSeconds: 0,
      locked: false,
      difficulty: FocusDifficulty.easy,
    );
  }

  WaitingRoomConfig _waitingRoomConfig = WaitingRoomConfig(
    mindfulBreathingEnabled: true,
    brainGameEnabled: false,
    pauseSeconds: 12,
  );
  final List<WaitingRoomConfig> waitingRoomUpdates = [];

  @override
  Future<WaitingRoomConfig> getWaitingRoomConfig() async => _waitingRoomConfig;

  @override
  Future<void> setWaitingRoomConfig(WaitingRoomConfig config) async {
    _waitingRoomConfig = config;
    waitingRoomUpdates.add(config);
  }

  OvernightConfig _overnightConfig = OvernightConfig(
    enabled: false,
    startHour: 22,
    startMinute: 0,
    endHour: 7,
    endMinute: 0,
    nightStreak: 3,
    isCurrentlyBlocking: false,
  );

  @override
  Future<OvernightConfig> getOvernightConfig() async => _overnightConfig;

  @override
  Future<void> setOvernightConfig(
    bool enabled,
    int startHour,
    int startMinute,
    int endHour,
    int endMinute,
  ) async {
    _overnightConfig = OvernightConfig(
      enabled: enabled,
      startHour: startHour,
      startMinute: startMinute,
      endHour: endHour,
      endMinute: endMinute,
      nightStreak: _overnightConfig.nightStreak,
      isCurrentlyBlocking: false,
    );
  }

  ProtectionState _protectionState = ProtectionState(
    status: ProtectionLevel.unprotected,
    remainingSeconds: 0,
    unlockWindowRemainingSeconds: 0,
    hasWriteSecureSettings: false,
    hasPin: false,
  );
  String? _pin;

  @override
  Future<ProtectionState> getProtectionState() async => _protectionState;

  @override
  Future<bool> enableProtection(String pin) async {
    if (pin.trim().length < 4) return false;
    _pin = pin.trim();
    _protectionState = ProtectionState(
      status: ProtectionLevel.protected,
      remainingSeconds: 0,
      unlockWindowRemainingSeconds: 0,
      hasWriteSecureSettings: false,
      hasPin: true,
    );
    return true;
  }

  @override
  Future<bool> requestDisable(String pin, String phrase) async {
    if (pin.trim() != _pin || phrase.trim() != 'I COMMIT TO 30 DAYS') {
      return false;
    }
    _protectionState = ProtectionState(
      status: ProtectionLevel.requested,
      remainingSeconds: 30 * 24 * 3600,
      unlockWindowRemainingSeconds: 0,
      hasWriteSecureSettings: false,
      hasPin: true,
    );
    return true;
  }

  @override
  Future<bool> requestPinReset(String phrase) async {
    if (phrase.trim() != 'I COMMIT TO 30 DAYS') return false;
    _protectionState = ProtectionState(
      status: ProtectionLevel.requested,
      remainingSeconds: 30 * 24 * 3600,
      unlockWindowRemainingSeconds: 0,
      hasWriteSecureSettings: false,
      hasPin: true,
    );
    return true;
  }

  @override
  Future<ProtectionState> cancelRequest() async {
    _protectionState = ProtectionState(
      status: ProtectionLevel.protected,
      remainingSeconds: 0,
      unlockWindowRemainingSeconds: 0,
      hasWriteSecureSettings: false,
      hasPin: true,
    );
    return _protectionState;
  }

  @override
  Future<bool> completeDisable(String pin) async {
    if (_protectionState.status != ProtectionLevel.unlockWindow ||
        pin.trim() != _pin) {
      return false;
    }
    _protectionState = ProtectionState(
      status: ProtectionLevel.unprotected,
      remainingSeconds: 0,
      unlockWindowRemainingSeconds: 0,
      hasWriteSecureSettings: false,
      hasPin: false,
    );
    return true;
  }

  @override
  Future<List<String>> getTamperLog() async => const [];

  @override
  Future<List<String>> getClockEvents() async => const [];

  final Set<String> _vpnBlocked = {};
  final List<VpnGroup> _vpnGroups = [];
  bool _vpnQuick = true;
  bool _vpnUsage = false;
  bool _vpnOvernight = false;
  bool _vpnFocus = false;
  final bool _vpnEditOpen = true;

  @override
  Future<VpnState> getVpnState() async => VpnState(
    hasConsent: true,
    isRunning: _vpnQuick && _vpnBlocked.isNotEmpty,
    quickBlockEnabled: _vpnQuick,
    blockedPackages: _vpnBlocked.toList(),
    activeBlockedPackages: _vpnQuick ? _vpnBlocked.toList() : const [],
    groups: List.unmodifiable(_vpnGroups),
    blockOnUsageLimit: _vpnUsage,
    blockOnOvernight: _vpnOvernight,
    blockOnFocus: _vpnFocus,
    editWindowOpen:
        _protectionState.status == ProtectionLevel.unprotected || _vpnEditOpen,
    editWindowRemainingSeconds: _vpnEditOpen ? 600 : 0,
    todayBlockedAttempts: 12,
    sharedUidWarnings: const [],
  );

  @override
  Future<bool> setInternetBlock(String packageName, bool enabled) async {
    if (!enabled &&
        _protectionState.status == ProtectionLevel.protected &&
        !_vpnEditOpen) {
      return false;
    }
    if (enabled) {
      _vpnBlocked.add(packageName);
    } else {
      _vpnBlocked.remove(packageName);
    }
    return true;
  }

  @override
  Future<bool> setVpnGroup(VpnGroup group) async {
    _vpnGroups.removeWhere((g) => g.id == group.id);
    _vpnGroups.add(group);
    return true;
  }

  @override
  Future<bool> deleteVpnGroup(String groupId) async {
    _vpnGroups.removeWhere((g) => g.id == groupId);
    return true;
  }

  @override
  Future<bool> setVpnQuickToggle(bool enabled) async {
    if (!enabled &&
        _protectionState.status == ProtectionLevel.protected &&
        !_vpnEditOpen) {
      return false;
    }
    _vpnQuick = enabled;
    return true;
  }

  @override
  Future<bool> setVpnTriggerOptions(
    bool blockOnUsageLimit,
    bool blockOnOvernight,
    bool blockOnFocus,
  ) async {
    _vpnUsage = blockOnUsageLimit;
    _vpnOvernight = blockOnOvernight;
    _vpnFocus = blockOnFocus;
    return true;
  }

  @override
  Future<bool> openVpnEditWindow(String pin) async => true;

  @override
  Future<List<VpnAttemptStat>> getBlockedAttemptStats() async => const [];

  @override
  Future<VpnHardeningStatus> getVpnHardeningStatus() async =>
      VpnHardeningStatus(
        hasConsent: true,
        isRunning: _vpnQuick && _vpnBlocked.isNotEmpty,
        isAlwaysOn: false,
        isLockdown: false,
        batteryExempt: true,
        settingsGuardActive:
            _protectionState.status == ProtectionLevel.protected,
        rulesIntegrityValid: true,
      );

  @override
  Future<VpnDiagnostics> getVpnDiagnostics() async => VpnDiagnostics(
    hasConsent: true,
    isRunning: _vpnQuick && _vpnBlocked.isNotEmpty,
    allowedPackageCount: _vpnBlocked.length,
    lastException: '',
    packetsRead: 0,
    packetsDropped: 0,
    fastFailSent: 0,
    activeRuleSet: _vpnBlocked.toList(),
    lastSyncEpochMs: 0,
    anotherVpnActive: false,
  );

  @override
  Future<void> requestVpnConsent() async {}

  @override
  Future<void> openVpnSettings() async {}

  String? openedUrl;

  @override
  Future<void> openExternalUrl(String url) async {
    openedUrl = url;
  }

  bool _invincibleEnabled = false;
  int _invincibleStartMin = 21 * 60;

  @override
  Future<InvincibleWindowState> getInvincibleWindowState() async =>
      InvincibleWindowState(
        enabled: _invincibleEnabled,
        isOpen: !_invincibleEnabled,
        windowStartMinute: _invincibleStartMin,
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
  ) async {
    if (phrase.trim().toUpperCase() != 'LOCK IN') return false;
    _invincibleEnabled = true;
    _invincibleStartMin = startMinute;
    return true;
  }

  @override
  Future<bool> scheduleInvincibleWindowTime(int newStartMinute) async {
    _invincibleStartMin = newStartMinute;
    return true;
  }

  @override
  Future<bool> confirmInvincibleTimezone(String newTimezoneId) async => true;

  @override
  Future<bool> setInvincibleWindowNotify(bool notify) async => true;

  final Map<String, PerAppRestrictionState> _perAppRules = {};

  @override
  Future<PerAppRestrictionState> getPerAppRestriction(
    String packageName,
  ) async =>
      _perAppRules[packageName] ??
      PerAppRestrictionState(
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
  Future<bool> savePerAppRestriction(PerAppRestrictionState rule) async {
    _perAppRules[rule.packageName] = rule;
    return true;
  }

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
  );

  @override
  Future<void> markChangelogSeen(int versionCode) async {}
}

void main() {
  testWidgets('Onboarding renders privacy promise and permission wizard', (
    tester,
  ) async {
    final fakeApi = _FakeHostApi(
      PermissionStatus(
        usageAccess: true,
        accessibility: false,
        overlay: false,
        notifications: false,
        batteryOptimization: false,
        deviceAdmin: false,
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [hostApiProvider.overrideWithValue(fakeApi)],
        child: const StudyHelperApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Control Your Scroll,\nNot Algorithms'), findsOneWidget);
    expect(find.text('Accessibility & Privacy Promise'), findsOneWidget);
    expect(find.text('Usage Access'), findsOneWidget);
    expect(find.text('Granted'), findsOneWidget);
    await tester.ensureVisible(find.text('Accessibility Service'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Accessibility Service'));
    await tester.pump();
    expect(fakeApi.requested, contains(PermissionType.accessibility));

    await tester.scrollUntilVisible(
      find.text('1 of 6 permissions enabled'),
      200,
    );
    await tester.ensureVisible(find.text('1 of 6 permissions enabled'));
    await tester.pumpAndSettle();
    expect(find.text('1 of 6 permissions enabled'), findsOneWidget);
  });

  test('PermissionStatusX.coreGranted requires all 5 core permissions', () {
    final partial = PermissionStatus(
      usageAccess: true,
      accessibility: true,
      overlay: true,
      notifications: true,
      batteryOptimization: false,
      deviceAdmin: true,
    );
    expect(partial.coreGranted, isFalse);
    expect(partial.grantedCount, 5);

    final complete = PermissionStatus(
      usageAccess: true,
      accessibility: true,
      overlay: true,
      notifications: true,
      batteryOptimization: true,
      deviceAdmin: false,
    );
    expect(complete.coreGranted, isTrue);
    expect(complete.grantedCount, 5);
  });

  testWidgets('Theme toggle switches between dark and light', (tester) async {
    final fakeApi = _FakeHostApi(
      PermissionStatus(
        usageAccess: false,
        accessibility: false,
        overlay: false,
        notifications: false,
        batteryOptimization: false,
        deviceAdmin: false,
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [hostApiProvider.overrideWithValue(fakeApi)],
        child: const StudyHelperApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.dark_mode_outlined), findsOneWidget);
    await tester.tap(find.byIcon(Icons.dark_mode_outlined));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.light_mode_outlined), findsOneWidget);
    await tester.tap(find.byIcon(Icons.light_mode_outlined));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.dark_mode_outlined), findsOneWidget);
  });

  testWidgets('Home navigates to App Picker and toggles monitored app', (
    tester,
  ) async {
    final fakeApi = _FakeHostApi(
      PermissionStatus(
        usageAccess: true,
        accessibility: true,
        overlay: true,
        notifications: true,
        batteryOptimization: true,
        deviceAdmin: false,
      ),
      [
        AppInfo(
          packageName: 'com.example.social',
          appName: 'SocialScroll',
          isMonitored: false,
        ),
        AppInfo(
          packageName: 'com.example.video',
          appName: 'VideoStream',
          isMonitored: true,
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [hostApiProvider.overrideWithValue(fakeApi)],
        child: const StudyHelperApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Continue to StudyHelper'), 200);
    await tester.ensureVisible(find.text('Continue to StudyHelper'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue to StudyHelper'));
    await tester.pumpAndSettle();

    expect(find.text('What is your\ngoal for today?'), findsOneWidget);
    expect(find.text('App Monitoring'), findsOneWidget);

    // Tap '+' to open App Picker
    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.pumpAndSettle();

    expect(find.text('SocialScroll'), findsOneWidget);
    expect(find.text('1 selected'), findsOneWidget);

    await tester.tap(find.text('SocialScroll'));
    await tester.pumpAndSettle();

    expect(fakeApi.toggledApps['com.example.social'], isTrue);
    expect(find.text('2 selected'), findsOneWidget);
  });

  testWidgets('Stats and Settings tabs render with UsageStatsSnapshot', (
    tester,
  ) async {
    final fakeApi = _FakeHostApi(
      PermissionStatus(
        usageAccess: true,
        accessibility: true,
        overlay: true,
        notifications: true,
        batteryOptimization: true,
        deviceAdmin: false,
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [hostApiProvider.overrideWithValue(fakeApi)],
        child: const StudyHelperApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Continue to StudyHelper'), 200);
    await tester.ensureVisible(find.text('Continue to StudyHelper'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue to StudyHelper'));
    await tester.pumpAndSettle();

    // Switch to Stats tab
    await tester.tap(find.byIcon(Icons.insights_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Your Time Detoxed'), findsOneWidget);
    expect(find.text("Today's Timeline"), findsOneWidget);
    expect(find.text('SocialScroll'), findsOneWidget);

    await tester.ensureVisible(find.text('Apps'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apps'));
    await tester.pumpAndSettle();
    expect(find.text('App Breakdown'), findsOneWidget);
    expect(find.text('1h 13m'), findsWidgets);

    // Switch to Settings tab
    await tester.tap(find.byIcon(Icons.tune_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Appearance'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Permissions & Engine'),
      200,
      scrollable: find.descendant(
        of: find.byType(CustomScrollView).last,
        matching: find.byType(Scrollable),
      ),
    );
    expect(find.text('Permissions & Engine'), findsOneWidget);
  });

  testWidgets('CooldownScreen activates Anti-Doom Scrolling config', (
    tester,
  ) async {
    final fakeApi = _FakeHostApi(
      PermissionStatus(
        usageAccess: true,
        accessibility: true,
        overlay: true,
        notifications: true,
        batteryOptimization: true,
        deviceAdmin: false,
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [hostApiProvider.overrideWithValue(fakeApi)],
        child: const StudyHelperApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Continue to StudyHelper'), 200);
    await tester.ensureVisible(find.text('Continue to StudyHelper'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue to StudyHelper'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Set Anti-Doom\nScrolling'));
    await tester.pumpAndSettle();

    expect(find.text('Control Your Scroll,\nNot Algorithms'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Activate'), 200);
    await tester.ensureVisible(find.text('Activate'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Activate'));
    await tester.pumpAndSettle();

    expect(fakeApi.antiDoomConfig.enabled, isTrue);
    expect(fakeApi.antiDoomConfig.usageMinutes, 5);
    expect(fakeApi.antiDoomConfig.blockMinutes, 5);
  });

  testWidgets('FocusSessionScreen starts and stops Block All Apps Now', (
    tester,
  ) async {
    final fakeApi = _FakeHostApi(
      PermissionStatus(
        usageAccess: true,
        accessibility: true,
        overlay: true,
        notifications: true,
        batteryOptimization: true,
        deviceAdmin: false,
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [hostApiProvider.overrideWithValue(fakeApi)],
        child: const StudyHelperApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Continue to StudyHelper'), 200);
    await tester.ensureVisible(find.text('Continue to StudyHelper'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue to StudyHelper'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Block All Apps\nNow'));
    await tester.pumpAndSettle();

    expect(find.text('Focus Duration'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Start'), 200);
    await tester.ensureVisible(find.text('Start'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect((await fakeApi.getFocusSessionState()).active, isTrue);
    await tester.scrollUntilVisible(find.text('FOCUS SESSION RUNNING'), -200);
    expect(find.text('FOCUS SESSION RUNNING'), findsOneWidget);
  });

  testWidgets('OvernightScreen displays streak and activates schedule', (
    tester,
  ) async {
    final fakeApi = _FakeHostApi(
      PermissionStatus(
        usageAccess: true,
        accessibility: true,
        overlay: true,
        notifications: true,
        batteryOptimization: true,
        deviceAdmin: false,
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [hostApiProvider.overrideWithValue(fakeApi)],
        child: const StudyHelperApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Continue to StudyHelper'), 200);
    await tester.ensureVisible(find.text('Continue to StudyHelper'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue to StudyHelper'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Overnight Block'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(find.text('Overnight Block'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Overnight Block'));
    await tester.pumpAndSettle();

    expect(find.text('3 Night Streak'), findsOneWidget);
    await tester.ensureVisible(find.text('Activate Overnight Block'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Activate Overnight Block'));
    await tester.pumpAndSettle();

    expect((await fakeApi.getOvernightConfig()).enabled, isTrue);
  });

  testWidgets('30-Day Protection enable, request disable, and cancel flow', (
    tester,
  ) async {
    final fakeApi = _FakeHostApi(
      PermissionStatus(
        usageAccess: true,
        accessibility: true,
        overlay: true,
        notifications: true,
        batteryOptimization: true,
        deviceAdmin: true,
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [hostApiProvider.overrideWithValue(fakeApi)],
        child: const StudyHelperApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Set Up 30-Day Protection'), 200);
    await tester.ensureVisible(find.text('Set Up 30-Day Protection'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Set Up 30-Day Protection'));
    await tester.pumpAndSettle();

    expect(find.text('Friction, not a fortress'), findsOneWidget);
    await tester.ensureVisible(find.text('Enable 30-Day Protection'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enable 30-Day Protection'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), '1234');
    await tester.enterText(find.byType(TextField).at(1), 'I COMMIT TO 30 DAYS');
    await tester.tap(find.text('Enable'));
    await tester.pumpAndSettle();

    expect(
      (await fakeApi.getProtectionState()).status,
      ProtectionLevel.protected,
    );

    // Request disable, then cancel instantly.
    await tester.ensureVisible(find.text('Request to Turn Off Protection'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Request to Turn Off Protection'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), '1234');
    await tester.enterText(find.byType(TextField).at(1), 'I COMMIT TO 30 DAYS');
    await tester.tap(find.text('File Request'));
    await tester.pumpAndSettle();

    expect(
      (await fakeApi.getProtectionState()).status,
      ProtectionLevel.requested,
    );

    await tester.ensureVisible(
      find.text('Cancel Request (Restore Protection)'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel Request (Restore Protection)'));
    await tester.pumpAndSettle();

    expect(
      (await fakeApi.getProtectionState()).status,
      ProtectionLevel.protected,
    );
  });

  testWidgets('Daily check-in goal picker updates Home GoalBar', (
    tester,
  ) async {
    final fakeApi = _FakeHostApi(
      PermissionStatus(
        usageAccess: true,
        accessibility: true,
        overlay: true,
        notifications: true,
        batteryOptimization: true,
        deviceAdmin: false,
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [hostApiProvider.overrideWithValue(fakeApi)],
        child: const StudyHelperApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Continue to StudyHelper'), 200);
    await tester.ensureVisible(find.text('Continue to StudyHelper'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue to StudyHelper'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Choose a goal'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Study 2h uninterrupted'));
    await tester.pumpAndSettle();

    expect(find.text('Study 2h uninterrupted'), findsOneWidget);
  });

  testWidgets('Language switcher translates Settings to Tamil and persists', (
    tester,
  ) async {
    final fakeApi = _FakeHostApi(
      PermissionStatus(
        usageAccess: true,
        accessibility: true,
        overlay: true,
        notifications: true,
        batteryOptimization: true,
        deviceAdmin: false,
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [hostApiProvider.overrideWithValue(fakeApi)],
        child: const StudyHelperApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Continue to StudyHelper'), 200);
    await tester.ensureVisible(find.text('Continue to StudyHelper'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue to StudyHelper'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -420));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Language'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('தமிழ் (Tamil)'));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(CustomScrollView), const Offset(0, 420));
    await tester.pumpAndSettle();
    expect(find.text('அமைப்புகள்'), findsWidgets);
    expect(find.text('தோற்றம்'), findsOneWidget);
    expect(await fakeApi.getLocale(), 'ta');
  });

  testWidgets('Internet Block card opens Internet Blocker and toggles app', (
    tester,
  ) async {
    final fakeApi = _FakeHostApi(
      PermissionStatus(
        usageAccess: true,
        accessibility: true,
        overlay: true,
        notifications: true,
        batteryOptimization: true,
        deviceAdmin: false,
      ),
      [
        AppInfo(
          packageName: 'com.android.chrome',
          appName: 'Chrome',
          isMonitored: false,
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [hostApiProvider.overrideWithValue(fakeApi)],
        child: const StudyHelperApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Continue to StudyHelper'), 200);
    await tester.ensureVisible(find.text('Continue to StudyHelper'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue to StudyHelper'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Internet Block'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(find.text('Internet Block'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Internet Block'));
    await tester.pumpAndSettle();

    expect(find.text('Internet Blocker'), findsOneWidget);
    expect(find.text('Make It Stronger'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Chrome'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(find.text('Chrome'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch).last);
    await tester.pumpAndSettle();
    final state = await fakeApi.getVpnState();
    expect(state.blockedPackages, contains('com.android.chrome'));

    await tester.scrollUntilVisible(
      find.text('Restriction Groups & Schedules'),
      -200,
      scrollable: find
          .descendant(
            of: find.byType(CustomScrollView).last,
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.ensureVisible(find.text('Restriction Groups & Schedules'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Restriction Groups & Schedules'));
    await tester.pumpAndSettle();
    expect(find.text('No groups yet'), findsOneWidget);
  });

  testWidgets('FocusSessionScreen difficulty selection updates session mode', (
    tester,
  ) async {
    final fakeApi = _FakeHostApi(
      PermissionStatus(
        usageAccess: true,
        accessibility: true,
        overlay: true,
        notifications: true,
        batteryOptimization: true,
        deviceAdmin: false,
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [hostApiProvider.overrideWithValue(fakeApi)],
        child: MaterialApp(
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: ThemeMode.dark,
          home: const FocusSessionScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Difficulty'), 200);
    expect(find.text('Difficulty'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Hard Mode'), 200);
    expect(find.text('Easy'), findsOneWidget);
    expect(find.text('Increasing'), findsOneWidget);
    expect(find.text('Hard Mode'), findsOneWidget);

    await tester.ensureVisible(find.text('Hard Mode'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hard Mode'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Hold to Commit (30m)'), 200);
    expect(find.text('Hold to Commit Below'), findsOneWidget);
    expect(find.text('Hold to Commit (30m)'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Increasing'), -200);
    await tester.ensureVisible(find.text('Increasing'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Increasing'));
    await tester.pumpAndSettle();

    expect(find.text('Hold to Commit (30m)'), findsNothing);
    await tester.scrollUntilVisible(find.text('Start'), -200);
    await tester.ensureVisible(find.text('Start'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    final state = await fakeApi.getFocusSessionState();
    expect(state.active, isTrue);
    expect(state.durationMinutes, 30);
    expect(state.locked, isFalse);
    expect(state.difficulty, FocusDifficulty.increasing);
    await tester.scrollUntilVisible(find.text('FOCUS SESSION RUNNING'), -200);
    expect(find.text('FOCUS SESSION RUNNING'), findsOneWidget);
    expect(find.text('Increasing'), findsWidgets);
  });

  testWidgets('SettingsTab Waiting Room toggles call setWaitingRoomConfig', (
    tester,
  ) async {
    final fakeApi = _FakeHostApi(
      PermissionStatus(
        usageAccess: true,
        accessibility: true,
        overlay: true,
        notifications: true,
        batteryOptimization: true,
        deviceAdmin: false,
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [hostApiProvider.overrideWithValue(fakeApi)],
        child: MaterialApp(
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: ThemeMode.dark,
          home: const Scaffold(body: SettingsTab()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Mindful Moments'), 80);
    expect(find.text('Waiting Room'), findsOneWidget);
    await tester.ensureVisible(find.text('Mindful Moments'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mindful Moments'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Brain Games'), 80);
    await tester.ensureVisible(find.text('Brain Games'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Brain Games'));
    await tester.pumpAndSettle();

    expect(fakeApi.waitingRoomUpdates, hasLength(2));
    expect(fakeApi.waitingRoomUpdates[0].mindfulBreathingEnabled, isFalse);
    expect(fakeApi.waitingRoomUpdates[0].brainGameEnabled, isFalse);
    expect(fakeApi.waitingRoomUpdates[0].pauseSeconds, 12);
    expect(fakeApi.waitingRoomUpdates[1].mindfulBreathingEnabled, isFalse);
    expect(fakeApi.waitingRoomUpdates[1].brainGameEnabled, isTrue);
    expect(fakeApi.waitingRoomUpdates[1].pauseSeconds, 12);
    final saved = await fakeApi.getWaitingRoomConfig();
    expect(saved.mindfulBreathingEnabled, isFalse);
    expect(saved.brainGameEnabled, isTrue);
    expect(saved.pauseSeconds, 12);
  });
}
