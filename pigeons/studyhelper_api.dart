import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartPackageName: 'studyhelper',
    dartOut: 'lib/core/bridge/studyhelper_api.g.dart',
    dartOptions: DartOptions(),
    kotlinOut: 'android/app/src/main/kotlin/dev/studyhelper/studyhelper/bridge/StudyHelperApi.g.kt',
    kotlinOptions: KotlinOptions(package: 'dev.studyhelper.studyhelper.bridge'),
  ),
)
enum AppThemeMode { system, light, dark }

enum PermissionType {
  usageAccess,
  accessibility,
  overlay,
  notifications,
  batteryOptimization,
  deviceAdmin,
}

class PermissionStatus {
  const PermissionStatus({
    required this.usageAccess,
    required this.accessibility,
    required this.overlay,
    required this.notifications,
    required this.batteryOptimization,
    required this.deviceAdmin,
  });

  final bool usageAccess;
  final bool accessibility;
  final bool overlay;
  final bool notifications;
  final bool batteryOptimization;
  final bool deviceAdmin;
}

class AppInfo {
  const AppInfo({
    required this.packageName,
    required this.appName,
    required this.isMonitored,
    this.iconBytes,
  });

  final String packageName;
  final String appName;
  final bool isMonitored;
  final Uint8List? iconBytes;
}

class AppUsageSummary {
  const AppUsageSummary({
    required this.packageName,
    required this.appName,
    required this.totalSeconds,
    required this.isMonitored,
    this.iconBytes,
  });

  final String packageName;
  final String appName;
  final int totalSeconds;
  final bool isMonitored;
  final Uint8List? iconBytes;
}

class DailyUsagePoint {
  const DailyUsagePoint({required this.dayLabel, required this.totalMinutes});

  final String dayLabel;
  final int totalMinutes;
}

class UsageSession {
  const UsageSession({
    required this.packageName,
    required this.appName,
    required this.startMillis,
    required this.endMillis,
    required this.isMonitored,
    this.iconBytes,
  });

  final String packageName;
  final String appName;
  final int startMillis;
  final int endMillis;
  final bool isMonitored;
  final Uint8List? iconBytes;
}

class UsageStatsSnapshot {
  const UsageStatsSnapshot({
    required this.hasUsageAccess,
    required this.todayTotalSeconds,
    required this.todayHourlyMinutes,
    required this.weeklyPoints,
    required this.appUsages,
    required this.todaySessions,
  });

  final bool hasUsageAccess;
  final int todayTotalSeconds;
  final List<int> todayHourlyMinutes;
  final List<DailyUsagePoint> weeklyPoints;
  final List<AppUsageSummary> appUsages;
  final List<UsageSession> todaySessions;
}

class AntiDoomConfig {
  const AntiDoomConfig({
    required this.enabled,
    required this.usageMinutes,
    required this.blockMinutes,
    required this.cooldownRemainingSeconds,
    required this.reelLimitEnabled,
    required this.maxReels,
    required this.currentReelCount,
  });

  final bool enabled;
  final int usageMinutes;
  final int blockMinutes;
  final int cooldownRemainingSeconds;
  final bool reelLimitEnabled;
  final int maxReels;
  final int currentReelCount;
}

class FocusSessionState {
  const FocusSessionState({
    required this.active,
    required this.durationMinutes,
    required this.remainingSeconds,
    required this.locked,
  });

  final bool active;
  final int durationMinutes;
  final int remainingSeconds;
  final bool locked;
}

class OvernightConfig {
  const OvernightConfig({
    required this.enabled,
    required this.startHour,
    required this.startMinute,
    required this.endHour,
    required this.endMinute,
    required this.nightStreak,
    required this.isCurrentlyBlocking,
  });

  final bool enabled;
  final int startHour;
  final int startMinute;
  final int endHour;
  final int endMinute;
  final int nightStreak;
  final bool isCurrentlyBlocking;
}

enum ProtectionLevel {
  unprotected,
  protected,
  requested,
  unlockWindow,
}

class ProtectionState {
  const ProtectionState({
    required this.status,
    required this.remainingSeconds,
    required this.unlockWindowRemainingSeconds,
    required this.hasWriteSecureSettings,
    required this.hasPin,
  });

  final ProtectionLevel status;
  final int remainingSeconds;
  final int unlockWindowRemainingSeconds;
  final bool hasWriteSecureSettings;
  final bool hasPin;
}

enum PrivilegedBackendKind { none, builtIn, externalShizuku }

class EnhancedBackendState {
  const EnhancedBackendState({
    required this.kind,
    required this.isRunning,
    required this.uid,
    required this.isDevMode,
    required this.companionInstalled,
    required this.selfHealA11y,
    required this.adbLockdown,
    required this.devOptionsGuard,
    required this.appOpsKeeper,
    required this.adbStartCommand,
    required this.sessionToken,
    required this.restoreSettingsSummary,
  });

  final PrivilegedBackendKind kind;
  final bool isRunning;
  final int uid;
  final bool isDevMode;
  final bool companionInstalled;
  final bool selfHealA11y;
  final bool adbLockdown;
  final bool devOptionsGuard;
  final bool appOpsKeeper;
  final String adbStartCommand;
  final String sessionToken;
  final String restoreSettingsSummary;
}

@HostApi()
abstract class StudyHelperHostApi {
  PermissionStatus getPermissionStatus();
  void requestPermission(PermissionType type);
  void openOemBatterySettings();

  @async
  List<AppInfo> getInstalledApps(bool includeIcons);
  List<String> getMonitoredPackages();
  void setAppMonitored(String packageName, bool monitored);
  void setMonitoredPackages(List<String> packages);

  @async
  UsageStatsSnapshot getUsageStats();

  AntiDoomConfig getAntiDoomConfig();
  void setAntiDoomConfig(
    bool enabled,
    int usageMinutes,
    int blockMinutes,
    bool reelLimitEnabled,
    int maxReels,
  );

  String getLocale();
  void setLocale(String localeCode);

  AppThemeMode getThemeMode();
  void setThemeMode(AppThemeMode mode);

  FocusSessionState getFocusSessionState();
  void startFocusSession(int durationMinutes, bool locked);
  void stopFocusSession();

  OvernightConfig getOvernightConfig();
  void setOvernightConfig(
    bool enabled,
    int startHour,
    int startMinute,
    int endHour,
    int endMinute,
  );

  ProtectionState getProtectionState();
  bool enableProtection(String pin);
  bool requestDisable(String pin, String phrase);
  bool requestPinReset(String phrase);
  ProtectionState cancelRequest();
  bool completeDisable(String pin);
  List<String> getTamperLog();
  List<String> getClockEvents();

  EnhancedBackendState getBackendState();
  bool startGuidedSetup();
  void setEnhancedFeature(String feature, bool enabled);
  List<String> getPrivilegedLog();
  String getRestoreSettings();
  bool reactivateProtection();
}
