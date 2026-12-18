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

class VpnGroup {
  const VpnGroup({
    required this.id,
    required this.name,
    required this.packages,
    required this.enabled,
    required this.scheduleEnabled,
    required this.startMinute,
    required this.endMinute,
    this.dailyLimitMinutes = 0,
    this.daysMask = 127,
    this.cutInternet = true,
  });

  final String id;
  final String name;
  final List<String> packages;
  final bool enabled;
  final bool scheduleEnabled;
  final int startMinute;
  final int endMinute;
  final int dailyLimitMinutes;
  final int daysMask;
  final bool cutInternet;
}

enum AppReminderStyle { toast, notification, off }

class PerAppRestrictionState {
  const PerAppRestrictionState({
    required this.packageName,
    required this.appName,
    required this.dailyTimerMinutes,
    required this.todayUsedSeconds,
    required this.launchLimit,
    required this.todayLaunchCount,
    required this.activeStartMinute,
    required this.activeEndMinute,
    required this.reminderStyle,
    required this.internetBlocked,
    this.groupId,
  });

  final String packageName;
  final String appName;
  final int dailyTimerMinutes;
  final int todayUsedSeconds;
  final int launchLimit;
  final int todayLaunchCount;
  final int activeStartMinute;
  final int activeEndMinute;
  final AppReminderStyle reminderStyle;
  final bool internetBlocked;
  final String? groupId;
}

class SessionUndoItem {
  const SessionUndoItem({required this.id, required this.label});

  final int id;
  final String label;
}

class PendingRemovalItem {
  const PendingRemovalItem({
    required this.id,
    required this.targetType,
    required this.targetId,
    required this.label,
    required this.remainingSeconds,
    required this.matured,
  });

  final int id;
  final String targetType;
  final String targetId;
  final String label;
  final int remainingSeconds;
  final bool matured;
}

class RemoteReleaseInfo {
  const RemoteReleaseInfo({
    required this.tagName,
    required this.publishedAt,
    required this.body,
    required this.htmlUrl,
    required this.checkedAtMs,
  });

  final String tagName;
  final String publishedAt;
  final String body;
  final String htmlUrl;
  final int checkedAtMs;
}

class AppVersionInfo {
  const AppVersionInfo({
    required this.versionName,
    required this.versionCode,
    required this.lastSeenVersionCode,
    required this.onlineCheckSupported,
    required this.autoCheckEnabled,
    this.cachedRemoteRelease,
  });

  final String versionName;
  final int versionCode;
  final int lastSeenVersionCode;
  final bool onlineCheckSupported;
  final bool autoCheckEnabled;
  final RemoteReleaseInfo? cachedRemoteRelease;
}

class VpnSharedUidWarning {
  const VpnSharedUidWarning({
    required this.sharedUid,
    required this.packages,
  });

  final String sharedUid;
  final List<String> packages;
}

class VpnState {
  const VpnState({
    required this.hasConsent,
    required this.isRunning,
    required this.quickBlockEnabled,
    required this.blockedPackages,
    required this.activeBlockedPackages,
    required this.groups,
    required this.blockOnUsageLimit,
    required this.blockOnOvernight,
    required this.blockOnFocus,
    required this.editWindowOpen,
    required this.editWindowRemainingSeconds,
    required this.todayBlockedAttempts,
    required this.sharedUidWarnings,
  });

  final bool hasConsent;
  final bool isRunning;
  final bool quickBlockEnabled;
  final List<String> blockedPackages;
  final List<String> activeBlockedPackages;
  final List<VpnGroup> groups;
  final bool blockOnUsageLimit;
  final bool blockOnOvernight;
  final bool blockOnFocus;
  final bool editWindowOpen;
  final int editWindowRemainingSeconds;
  final int todayBlockedAttempts;
  final List<VpnSharedUidWarning> sharedUidWarnings;
}

class VpnAttemptStat {
  const VpnAttemptStat({
    required this.dayKey,
    required this.packageName,
    required this.attemptCount,
    required this.blockedSeconds,
  });

  final String dayKey;
  final String packageName;
  final int attemptCount;
  final int blockedSeconds;
}

class VpnHardeningStatus {
  const VpnHardeningStatus({
    required this.hasConsent,
    required this.isRunning,
    required this.isAlwaysOn,
    required this.isLockdown,
    required this.batteryExempt,
    required this.settingsGuardActive,
    required this.rulesIntegrityValid,
  });

  final bool hasConsent;
  final bool isRunning;
  final bool isAlwaysOn;
  final bool isLockdown;
  final bool batteryExempt;
  final bool settingsGuardActive;
  final bool rulesIntegrityValid;
}

class VpnDiagnostics {
  const VpnDiagnostics({
    required this.hasConsent,
    required this.isRunning,
    required this.allowedPackageCount,
    required this.lastException,
    required this.packetsRead,
    required this.packetsDropped,
    required this.fastFailSent,
    required this.activeRuleSet,
    required this.lastSyncEpochMs,
    required this.anotherVpnActive,
  });

  final bool hasConsent;
  final bool isRunning;
  final int allowedPackageCount;
  final String lastException;
  final int packetsRead;
  final int packetsDropped;
  final int fastFailSent;
  final List<String> activeRuleSet;
  final int lastSyncEpochMs;
  final bool anotherVpnActive;
}

class InvincibleWindowState {
  const InvincibleWindowState({
    required this.enabled,
    required this.isOpen,
    required this.windowStartMinute,
    required this.timezoneId,
    required this.pendingStartMinute,
    required this.remainingSeconds,
    required this.opensAtLabel,
    required this.notifyOnOpen,
    required this.timezoneMismatch,
  });

  final bool enabled;
  final bool isOpen;
  final int windowStartMinute;
  final String timezoneId;
  final int pendingStartMinute;
  final int remainingSeconds;
  final String opensAtLabel;
  final bool notifyOnOpen;
  final bool timezoneMismatch;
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

  bool getNsfwBlockEnabled();
  void setNsfwBlockEnabled(bool enabled);
  List<String> getCustomNsfwPatterns();
  void setCustomNsfwPatterns(List<String> patterns);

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

  VpnState getVpnState();
  bool setInternetBlock(String packageName, bool enabled);
  bool setVpnGroup(VpnGroup group);
  bool deleteVpnGroup(String groupId);
  bool setVpnQuickToggle(bool enabled);
  bool setVpnTriggerOptions(
    bool blockOnUsageLimit,
    bool blockOnOvernight,
    bool blockOnFocus,
  );
  bool openVpnEditWindow(String pin);
  List<VpnAttemptStat> getBlockedAttemptStats();
  VpnHardeningStatus getVpnHardeningStatus();
  VpnDiagnostics getVpnDiagnostics();
  void requestVpnConsent();
  void openVpnSettings();

  bool getInvisibleWindow();
  void setInvisibleWindow(bool enabled);
  void openExternalUrl(String url);

  InvincibleWindowState getInvincibleWindowState();
  bool enableInvincibleMode(int startMinute, String timezoneId, String phrase);
  bool scheduleInvincibleWindowTime(int newStartMinute);
  bool confirmInvincibleTimezone(String newTimezoneId);
  bool setInvincibleWindowNotify(bool notify);

  PerAppRestrictionState getPerAppRestriction(String packageName);
  bool savePerAppRestriction(PerAppRestrictionState rule);
  void launchApp(String packageName);
  void openAppSystemSettings(String packageName);
  List<SessionUndoItem> getSessionUndos();
  bool undoSessionChange(int undoId);
  List<PendingRemovalItem> getPendingRemovals();
  bool requestRuleRemoval(
    String targetType,
    String targetId,
    String label,
    String pin,
  );
  void cancelRemovalRequest(int removalId);
  int executeMaturedRemovals();

  AppVersionInfo getAppVersionInfo();
  void markChangelogSeen(int versionCode);
  void setAutoUpdateCheck(bool enabled);

  @async
  RemoteReleaseInfo? checkForUpdatesNow();
}
