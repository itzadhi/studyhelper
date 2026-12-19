# Changelog

All notable changes to StudyHelper will be documented in this file.

## [Unreleased]

### Clean-Slate Overhaul — Sketchbook UI, Pip Companion & Room Engine
- **Design System & Theme:** Replaced `dark_bg.jpg` and `GlassContainer` blur with **Warm Sketchbook Paper** (`#FAF7F0`) and **Midnight Sketchpad** (`#14161A`) solid crisp-ink palettes (`AppColors`), `DoodleCard`, `DoodleHeader`, and `DoodleMotifBackground`.
- **Pip Companion & Logo:** Replaced all dragon mascot assets with original **Pip** (Desk-Lamp & Ink-Spark) SVG poses (`pip_*.svg`), stationery margin motifs (`motif_*.svg`), `app_logo.svg`, launcher icons, and native `PipLampDoodleView.kt`.
- **Clean-Slate Backend:** Replaced legacy SQLite helper, `github` update-check flavor, `NsfwBlocker`, and `ReelsDynamicIslandManager` with Room `EngineDatabase` (`EngineDaos`, `Entities`, `EngineStore`) and `RuleIntegrityManager`, keeping 100% offline zero-`INTERNET` compliance.
- **Verification:** Updated `theme_contrast_test.dart` (WCAG AA + static banned-reference scan), `golden_screens_test.dart`, and `widget_test.dart`.

### Update 7A — Usage Limit & VPN Fixes, Tamil L10n, Dragon Mascot, Cool Theme & Invincible Hero UI
- **Usage Limits:** Added `UsageLimitEvaluator.kt`, `UsageLimitEngine.kt`, `ExactLimitReceiver.kt`, and `daily_usage_state` SQLite table (v14) for mid-session exact `AlarmManager` enforcement, 15s interactive-only heartbeats, `ACTION_SCREEN_OFF` flush, crash recovery, split-screen evaluation, and debug `UsageDiagnosticsScreen`.
- **Blackhole VPN:** Fixed rebuild leak gap (establish new TUN before closing old), reset `selfStopping`, added `killBackgroundProcesses` for newly blocked apps, exact group transition alarms, and exceeded daily-limit sync.
- **Localization (`en` / `ta`):** Wired `flutter_localizations` + `gen_l10n` (`lib/l10n/app_{en,ta}.arb`), bundled `NotoSansTamil.ttf` (OFL), added `res/values-ta/strings.xml`, `res/xml/locales_config.xml`, `LocaleHelper.kt`, `scripts/check_l10n.dart`, and `docs/TRANSLATING.md`.
- **Dragon Mascot & Cool Theme:** Replaced spiky-star assets with original hand-drawn dragon poses (`waving`, `sleeping`, `guarding`, `celebrating`, `book`) and refreshed `AppColors` with Cool dark (`#0D0D0F`, `#1B1B1E`, `#957BFF`, `#3DD6F5`, `#FF7A59`) verified by WCAG AA contrast tests.
- **Invincible Window Hero UI:** Added `InvincibleWindowScreen` (`/invincible-window`) with a 24-hour dial, live "now" marker, sleeping/guarding dragon, Session Undo, Pending Removals, and What's Locked cards.

### Update 6 — Automatic "What's New" Changelog & Optional GitHub Check
- Added `scripts/generate_changelog.py`, `cliff.toml`, `.github/workflows/release.yml`, `assets/changelog.json`, and 500-char Fastlane changelogs.
- Built `ChangelogParser`, `SafeMarkdown` AST sanitizer, `CategoryDoodleIcon` (8 custom doodle line icons), `WhatsNewSheet` (auto-shown once after upgrades, aggregated skipped versions), and `ChangelogScreen` (`/changelog`).
- Split Android product flavors into `offline` (default/F-Droid, zero `INTERNET` permission) and `github` (isolated `GitHubUpdateChecker.kt` + `UpdateCheckWorker` with ETag, 10s timeout, rate-limit backoff, opt-in default OFF).
- Added `docs/RELEASING.md`, `docs/FDROID.md`, `docs/CHANGELOG_TEST.md`, ADR-008, and `test/changelog_test.dart`.

### Update 5 — One-Way Restrictions Policy + Per-App Restrictions & Redesigned Groups
- Added `StrictnessPolicy.kt` (one-way ratchet: `TIGHTEN`/`SAME`/`LOOSEN` classification, `ALLOW_DELAYED_REMOVAL = true`), `SessionUndo`, and 30-day `PendingRemoval` in `EngineDatabaseHelper` (v13) + `StudyHelperHostApiImpl.kt`.
- Enforced per-app daily timers, launch limits, allowed active periods, and combined group daily limits in `StudyHelperAccessibilityService.kt`.
- Built `WindowChip`, `UsageRing`, `SettingsGroupCard`, `RestrictionRow`, `LockedBadge`, and `AppRestrictionsScreen` (`/app-restrictions/:pkg`) reachable from Home, Stats, and Groups.
- Removed delete buttons from `RestrictionGroupsScreen` and added `UsageRing` + strict one-way toggles, `docs/STRICTNESS.md`, and `docs/ONE_WAY_TEST.md`.

### Per-App Internet Blocker (Blackhole VPN)
- Added `BlackholeVpnService.kt` (`android.net.VpnService`, `exported="false"`, zero `INTERNET` permission) routing ONLY blocked apps via `addAllowedApplication(pkg)` into an IPv4 + IPv6 blackhole with dummy DNS and fast-fail TCP `RST+ACK` / ICMP Port Unreachable responses (`PacketResponder.kt`).
- Added `VpnRuleResolver.kt`, `VpnChangePolicy` (tighten anytime; loosen only in PIN-unlocked Edit Window), Keystore HMAC integrity (`VpnRulesIntegrity.kt`), `sharedUserId` detection, `NetworkCallback` + `onRevoke()` tamper alerts, and VPN Settings Guard matchers.
- Built `InternetBlockerScreen` (`/vpn`), Home **Internet Block** doodle card, Stats 7-day blocked-attempts card (counts only), Onboarding local VPN card, and `docs/VPN_BLOCKER.md`, `docs/VPN_BLOCKER_TEST.md`, `docs/PRIVACY.md`, `docs/PRIVACY_AUDIT.md`.

### Phase 0 — Project Setup & Documentation
- Initialized Flutter (`dev.studyhelper.studyhelper`) + Kotlin Android project with Git and GitHub CI.
- Added GPL-3.0 `LICENSE`, `README.md`, `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`, `SECURITY.md`, issue/PR templates, and CI workflow (including mandatory `no-INTERNET` permission check).
- Added persistent agent rules (`AGENTS.md`) and workflows (`.agent/workflows/`).
- Documented `PRINCIPLES.md`, `DESIGN.md`, `ARCHITECTURE.md`, `PERMISSIONS.md`, `THREAT_MODEL.md`, `OEM_BATTERY.md`, `RESEARCH.md`, and `DECISIONS.md`.

### Milestone 1 — Onboarding & Permission Wizard
- Added core dependencies (`flutter_riverpod`, `go_router`, `pigeon`, etc.) and Material 3 Dark ("Study") + Light (Pastel) themes in `lib/core/theme/app_theme.dart`.
- Implemented original vector mascot (`LumiMascot`) using `CustomPainter`.
- Built Pigeon API (`pigeons/studyhelper_api.dart`) + Kotlin `PermissionManager` & `DeviceAdminReceiver` for checking and requesting: Usage Access, Accessibility Service, Display Over Other Apps, Notifications, Battery Optimization Exemption, and Device Admin.
- Built Onboarding & Permission Wizard UI with plain-language explanations of why each permission is needed and live status refresh on resume.

### Milestone 2 — App Picker & App Monitoring
- Extended Pigeon bridge (`StudyHelperHostApi`) with `getInstalledApps`, `getMonitoredPackages`, `setAppMonitored`, and `setMonitoredPackages`.
- Implemented `EngineDatabaseHelper` (native SQLite store) and `InstalledAppsRepository` (launchable apps + PNG icons on background thread).
- Added shared design-system widgets: `AppIconBadge`, `GoalBar`, `BlockCard`, `StreakCard`, and floating `PillNav`.
- Built `HomeScreen` (Daily check-in hero, App Monitoring row, Anti-Doom / Block All / Overnight cards) and `AppPickerScreen` (search, monitored filter, live toggle).

### Milestone 3 — Accurate Usage Tracking (`UsageEvents`) & Daily/Weekly Stats
- Improved Light-mode contrast on `BlockCard`, `StreakCard`, `OnboardingScreen` permission badges, and `AppPickerScreen` selection chip.
- Implemented `SettingsTab` with theme switch, Permissions Manager link (with back navigation), App Monitoring shortcut, and OEM Battery settings link.
- Implemented `UsageTracker.kt` using `UsageStatsManager.queryEvents()` for accurate foreground intervals, 24-hour distribution, 7-day history, and per-app totals.
- Built `ChartCard` (`fl_chart` area chart) and `StatsTab` (today's screen time, 7-day bar chart, and per-app usage breakdown).

### Milestone 4 — Anti-Doom Scrolling & Native Blocking Engine
- Extended Pigeon bridge with `AntiDoomConfig` (`getAntiDoomConfig`, `setAntiDoomConfig`).
- Upgraded `EngineDatabaseHelper` (v2) to store Anti-Doom config and monotonic `elapsedRealtime()` cooldown timestamps.
- Implemented `EngineForegroundService`, `BootReceiver`, and native `BlockActivity` (instantaneous dark-mode block screen with countdown & breathing prompt).
- Wired `StudyHelperAccessibilityService` to track consecutive monitored-app usage and trigger `BlockActivity` when the limit is reached.
- Built `StatCard` and `CooldownScreen` (Usage/Block selector, preset tick-slider, Activate/Deactivate).

### UI Match Loop & Dark Mode Redo
- Audited and documented layout/token diffs in `docs/UI_DIFF.md`; updated `docs/DESIGN.md`.
- Rebuilt `AppColors` (`ThemeExtension`) with exact Light pastel tokens (`#EFEFF4`, `#D5B9F2`, `#9ED1EA`, `#FFC1D1`, `#BFC6F2`) and warm Study Dark tokens (`#14100F`, `#1E1917`, `#2A2321`, `#F2EAE4`, `#3B2F55`, `#4D2C38`, `#2D3459`, `#1F3B4C`, `#B79BE0`).
- Added `CircleArrowButton`, `TimerChip`, `MascotHeader` (with dark gradient fade + radial glow), and System/Light/Dark persistence with zero-flash `MainActivity` startup.
- Added WCAG AA contrast unit tests (`test/theme_contrast_test.dart`) and Light/Dark golden tests (`test/golden_screens_test.dart`).

### Milestone 5 — Block All Apps Now (Timed Focus Session + Emergency Whitelist)
- Extended Pigeon bridge with `FocusSessionState` (`getFocusSessionState`, `startFocusSession`, `stopFocusSession`).
- Upgraded `EngineDatabaseHelper` (v3) and `EngineForegroundService` to persist and maintain timed Focus Sessions via `elapsedRealtime()`.
- Added `WhitelistManager.kt` to dynamically preserve access to Phone dialer, default SMS/Messages, Maps, Launchers, and Emergency Dialer.
- Updated `StudyHelperAccessibilityService` and `BlockActivity` to enforce active Focus Sessions.
- Built `FocusSessionScreen` (`/focus`) and wired live countdown chips onto `HomeScreen` and `StatsTab`.

### Milestone 6 — Overnight Block & Night Streak Counter
- Extended Pigeon bridge with `OvernightConfig` (`getOvernightConfig`, `setOvernightConfig`).
- Upgraded `EngineDatabaseHelper` (v4) to store Bedtime/Wake-up schedule and auto-increment `night_streak` once per completed night.
- Wired `StudyHelperAccessibilityService`, `BlockActivity`, and `EngineForegroundService` to enforce Overnight Block while preserving the essential whitelist.
- Built `OvernightScreen` (`/overnight`) with 12-hour `AM/PM` time pickers and live Night Streak display on `HomeScreen` & `StatsTab`.

### Reliability, Custom Timers & Settings Redesign
- Added `BlockOverlayManager.kt` (`TYPE_APPLICATION_OVERLAY` via `WindowManager`) so blocks appear instantaneously over any foreground app without Android 10+ background activity launch delays.
- Added `QuotesRepository.kt` to show rotating offline motivational quotes on both `BlockOverlayManager` and `BlockActivity`.
- Added `showCustomMinutesDialog` so users can enter any custom minutes on `CooldownScreen` (1–180m) and `FocusSessionScreen` (1–480m).
- Redesigned `SettingsTab` (System / Light / Dark phone-mockup cards + clean grouped rows) and `PillNav` (expanding active pill with icon + label).

### Milestone 10 — Accessibility Defense & 30-Day Cooling-Off Unlock
- Implemented Keystore-backed `PinManager.kt` (AES-256-GCM + PBKDF2-HMAC-SHA256) and `ProtectionStateMachine.kt` (`UNPROTECTED` ↔ `PROTECTED` → `REQUESTED` 30d → `UNLOCK_WINDOW` 48h).
- Implemented `TrustedClock.kt` using `SystemClock.elapsedRealtime()` deltas + `BOOT_COUNT`, ignoring manual clock jumps and only crediting powered-off gaps when `AUTO_TIME == 1` with no time-change broadcasts.
- Implemented JSON-driven `SettingsGuard.kt` + `assets/guard_matchers.json` (AOSP, Samsung, Xiaomi, Oppo/Realme, Vivo, OnePlus; `en` + `ta`) in `StudyHelperAccessibilityService` and `StudyHelperDeviceAdminReceiver.onDisableRequested()`.
- Added `ContentObserver` self-heal in `EngineForegroundService` (auto-restore with optional `WRITE_SECURE_SETTINGS`, or high-priority full-screen notification) and 15-min `WorkManager` `EngineHealthWorker`.
- Built `/protection` screen (`ProtectionScreen`), wired into `SettingsTab` and `OnboardingScreen` opt-in consent card, plus unit/widget tests and `docs/PROTECTION_TEST.md`.

### Task B — Built-In Privileged Shell Service & `studyhelper-link` Companion
- Added typed `IStudyHelperShellService.aidl`, `ShellWhitelistValidator.kt`, and `ShellServerMain.kt` (`app_process` UID 2000/0 dex entry point) with `ContentProvider.call()` Binder delivery (`StudyHelperShellProvider.kt`).
- Implemented `PrivilegedBackend` abstraction (`BuiltInBackend`, `ExternalShizukuBackend` via `dev.rikka.shizuku:api:13.1.5`, `NoBackend`), `EnhancedLockdownPolicy` (`BuildConfig.DEV_MODE` safety), and `EngineDatabaseHelper` v7 audit log + pre-lockdown settings backup/restore.
- Built isolated `studyhelper-link` companion APK (`companion/`, `dev.studyhelper.link`) using `libadb-android` (`127.0.0.1` loopback-only Wireless Debugging pairing + notification reply + boot auto-start) and `scripts/start-shell-server.sh`.
- Built **Enhanced Protection** screen (`/protection/enhanced`), documented `THIRD_PARTY.md`, `NOTICE`, `docs/SHELL_SERVICE.md`, `docs/SHELL_SERVICE_TEST.md`, `docs/PERMISSIONS.md`, and `docs/DECISIONS.md` (ADR-007), and added CI loopback checks.

### Milestones 7 & 11 — Daily Check-in Goals, `en`/`ta` Localization, Local Backup & F-Droid Readiness
- Wired `GoalBar` on `HomeScreen` to `DailyGoalController` + `GoalPickerSheet` (preset goals, custom goal text, and completion toggle).
- Added `AppStrings` (`en` and `ta`) + Language switcher in `SettingsTab`.
- Added `BackupService` for local-only JSON export/import in `SettingsTab` (zero cloud/network).
- Audited all 10 areas in `docs/ROADMAP.md` and added F-Droid metadata (`fastlane/metadata/android/en-US/`).

### Reels Counter (Dynamic Island), Anti-Doom Timer Fix, L10n Persistence & ADB Unlock
- Fixed Anti-Doom Scrolling consecutive timer resets when keyboards/IMEs or permission dialogs open (`StudyHelperAccessibilityService.kt`).
- Added real-time **Reels Counter** mode (`typeViewScrolled` with 1.4s debounce, zero screen-text reading) and `ReelsDynamicIslandManager.kt` (translucent black glass Dynamic Island pill at top center).
- Removed ADB lockdown & Developer options guard (`EnhancedLockdownPolicy.kt`, `EngineForegroundService.kt`, `StudyHelperAccessibilityService.kt`) so USB/Wireless debugging is never blocked.
- Persisted `en`/`ta` locale via Pigeon (`getLocale`/`setLocale`) and expanded Tamil translations across Home and Settings.

### Offline NSFW Blocker, Shorts-Only Dynamic Island & Time Timer Fix
- Added 2-second `antiDoomTicker` heartbeat in `StudyHelperAccessibilityService.kt` so consecutive-time Anti-Doom Scrolling blocks reliably even across transient system windows.
- Scoped Reel Counter & Dynamic Island strictly to Shorts/Reels contexts (`ReelScrollDetector.isShortVideoContext`), upgraded `ReelsDynamicIslandManager.kt` with a live progress bar, removed duplicate bottom reel toggle in `CooldownScreen`, and added a **Custom Reels** button.
- Added 100% offline **NSFW Website Blocker** (`NsfwBlocker.kt`, `assets/nsfw_domains.json`, `NsfwBlockerTest.kt`, and Settings toggle).
