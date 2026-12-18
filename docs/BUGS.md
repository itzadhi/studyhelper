# Confirmed Bugs & Root-Cause Log (`BUGS.md`)

## 1. Blackhole VPN Crash on Android 15/16 (`targetSDK=36`) — FIXED in `2935304`
- **Symptom:** App repeatedly crashed ("StudyHelper keeps stopping") whenever `BlackholeVpnService` started.
- **Root Cause (`adb logcat`):** `android.app.MissingForegroundServiceTypeException: Starting FGS without a type ... targetSDK=36` at `BlackholeVpnService.onStartCommand`.
- **Fix:** Declared `android:foregroundServiceType="specialUse"` + `PROPERTY_SPECIAL_USE_FGS_SUBTYPE` in `AndroidManifest.xml` and passed `ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE` on API 34+.

## 2. Silent No-Op When Toggling Apps Before VPN Consent — FIXED
- **Symptom:** Toggling an app's internet-block switch before tapping "Grant Local VPN Permission" saved the rule in SQLite, but `BlackholeVpnService.sync()` aborted silently (`"Cannot start Blackhole VPN: user consent needed"`) without prompting Android's `VpnService.prepare()` dialog.
- **Device Evidence (`RZCW81WJY8Y`):**
  - `aapt dump permissions` confirmed zero `android.permission.INTERNET`.
  - Once consent is granted, `dumpsys connectivity` and `ip route` / `ip -6 route` confirmed `tun0` IS established without `INTERNET` permission (`UIDs: [10233-10233, 20233-20233]`, `default dev tun0` IPv4 + `default dev tun0` IPv6).
- **Fix:** Toggling any internet-block switch/trigger/group ON while `!hasConsent` now automatically triggers `requestVpnConsent()`, and a debug-only `VpnDiagnosticsScreen` exposes live tunnel/packet/sync/error telemetry.

## 3. App Usage Limits Not Enforced Mid-Session or During Screen-Off/Split-Screen — FIXED
- **Symptom:** Per-app daily timers and group combined daily limits only triggered on app launch (`TYPE_WINDOW_STATE_CHANGED`), never mid-session when crossing the limit, and split-screen / crash recovery / screen-off tracking were inaccurate.
- **Root Cause:**
  1. `StudyHelperAccessibilityService` checked `dailyTimerMinutes` and `group.dailyLimitMinutes` only inside `TYPE_WINDOW_STATE_CHANGED` without scheduling a `Handler` timer or `AlarmManager` exact alarm for `limit - used`.
  2. `UsageTracker.collectSnapshot` ran a full 7-day + PNG icon encode synchronously on launch and did not close active intervals on `SCREEN_NON_INTERACTIVE` / `DEVICE_SHUTDOWN`, nor persist incremental foreground heartbeats for crash recovery.
  3. `checkActiveResumedForPipOrSplitScreen` only checked Focus/Overnight/Cooldown and skipped per-app and group daily limits.
- **Fix:** Added `UsageLimitEvaluator` + `UsageLimitEngine` + `ExactLimitReceiver` + `daily_usage_state` SQLite table (separate from `ConfigGate`), scheduling exact `AlarmManager` + in-service `Handler` enforcement at `limit - used`, 15s interactive-only heartbeats with `ACTION_SCREEN_OFF` flush, split-screen evaluation, and debug `UsageDiagnosticsScreen`.

## 4. Blackhole VPN Rebuild Gap, Sticky `selfStopping`, and Stale Group/Limit Sync — FIXED
- **Symptom:** Updating VPN rules tore down the tunnel before establishing the new one, `selfStopping = true` persisted across restarts disabling `NetworkCallback.onLost`, already-open background sockets survived block start, and scheduled group ends / per-app daily limits did not trigger `BlackholeVpnService.sync`.
- **Root Cause:**
  1. `BlackholeVpnService.restartTunnel` called `teardownTunnel()` before `builder.establish()`, creating a leak window on every rule change.
  2. `selfStopping` was never reset to `false` in `onStartCommand`.
  3. No `killBackgroundProcesses` was called for newly blocked packages, and no `AlarmManager` transition was scheduled for group schedule end times.
- **Fix:** Establish the new TUN interface and start the new reader thread before closing the old TUN, reset `selfStopping = false` on start, call `killBackgroundProcesses` on newly blocked packages, schedule exact group transition alarms, and include exceeded per-app/group daily limits in `computeCurrentBlockedSet`.

## 5. Tamil Translation Not Applied Across Material Widgets, Native Engine, or Font Shaping — FIXED
- **Symptom:** Switching language to Tamil left Material pickers/dates, native block overlays/notifications, and many screens in English, and Tamil glyphs lacked a bundled fallback font.
- **Root Cause:** `MaterialApp.router` in `lib/app/app.dart` had no `locale` / `supportedLocales` / `localizationsDelegates` (`flutter_localizations` + `gen_l10n`), Android had no `res/values-ta/strings.xml` or `locales_config.xml` (`LocaleManager`), and no Tamil font (`NotoSansTamil`) was bundled.
- **Fix:** Added `flutter_localizations` + `l10n.yaml` + `lib/l10n/app_{en,ta}.arb`, `NotoSansTamil.ttf` (OFL) font fallback, `res/values-ta/strings.xml`, `res/xml/locales_config.xml`, `LocaleHelper.kt`, System/English/தமிழ் picker, and `scripts/check_l10n.dart` CI check.

## 6. One-Way Policy Active Without Invincible Mode & VPN Not Starting on Per-App Toggle — FIXED
- **Symptom:** Loosening rules was rejected even when Invincible Mode was off, `savePerAppRestriction` left apps stuck in VPN `blockedPackages`, and toggling per-app internet blocks did not create the VPN if `quickBlockEnabled` was false.
- **Root Cause:** `applyVpnConfigChange` still enforced legacy `VpnChangePolicy.canApply` even when `!invincible.enabled`, `AppRestrictionsScreen` hardcoded one-way UI locks regardless of `invincible.enabled`, `openVpnEditWindow` bypassed `InvincibleWindow`, `setAppMonitored`/`setAntiDoomConfig`/`setOvernightConfig`/`setNsfwBlockEnabled` lacked one-way checks when `invincible.enabled` was true, and `setInternetBlock` did not enable `quickBlockEnabled`.
- **Fix:** Unified all gating under `InvincibleWindow` (`invincible.enabled == false` allows free editing/loosening; `invincible.enabled == true` enforces window + one-way policy across all mutating endpoints), auto-enabled `quickBlockEnabled` on `setInternetBlock(..., true)`, synced `internetBlocked = false` removals, and removed legacy `_EditWindowLockedCard` from `InternetBlockerScreen`.
