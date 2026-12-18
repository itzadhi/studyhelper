# StudyHelper Master Roadmap & Audit (`ROADMAP.md`)

| # | Area | Status | Evidence / Implementation |
|---|---|---|---|
| 1 | **UI Parity (Light + Dark)** | Done | 3 reference screens verified in Light & Dark (`test/golden_screens_test.dart`, `assets/illustrations/`, `PillNav`, `docs/DESIGN.md`). |
| 2 | **Core Engine & App Picker** | Done | `UsageTracker.kt` (`UsageEvents`), `AppPickerScreen` with real icons, split-screen/PiP/multi-window blocking (`StudyHelperAccessibilityService.kt`). |
| 3 | **Wellbeing Features & Goals** | Done | Anti-Doom (`CooldownScreen`), Focus (`FocusSessionScreen`), Overnight (`OvernightScreen`), Stats (`StatsTab`), Daily Check-in Goals (`DailyGoalController` + `GoalPickerSheet`). |
| 4 | **Block Overlay** | Done | `BlockOverlayManager.kt` + `BlockActivity.kt`: remaining time, breathing exercise, `QuotesRepository.kt`, emergency `WhitelistManager.kt`. |
| 5 | **Protection Mode** | Done | Keystore PIN, 30-day `ProtectionStateMachine`, `TrustedClock`, `SettingsGuard`, `DeviceAdminReceiver`. |
| 6 | **Settings, Backup & L10n (`en`/`ta`)** | Done | Theme (System/Light/Dark, zero cold-start flash), English & Tamil (`AppStrings`), and local JSON backup/export & import (`BackupService`). |
| 7 | **Battery & Reliability** | Done | Event-driven `AccessibilityService` + `UsageEvents`, `EngineForegroundService`, `BootReceiver`, `EngineHealthWorker`, `docs/OEM_BATTERY.md`. |
| 8 | **Accessibility & First-Run UX** | Done | `test/theme_contrast_test.dart` (WCAG AA), TalkBack tooltips/semantics, honest permission wizard in `OnboardingScreen`. |
| 9 | **Quality & CI** | Done | Kotlin + Flutter unit/widget/golden tests, `dart format`/`flutter analyze`, CI `no-INTERNET` check. |
| 10 | **Open-Source Readiness** | Done | `README.md`, `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`, `SECURITY.md`, `THIRD_PARTY.md`, `NOTICE`, `CHANGELOG.md`, and F-Droid `fastlane/metadata/android/en-US/`. |
| 11 | **Per-App Internet Blocker (Blackhole VPN)** | Done | `BlackholeVpnService.kt`, `VpnRuleResolver.kt`, `PacketResponder.kt`, `VpnRulesIntegrity.kt`, `InternetBlockerScreen`, `docs/VPN_BLOCKER.md`, `docs/PRIVACY.md`. |
| 12 | **One-Way Policy, Invincible Window & Per-App Restrictions** | Done | `StrictnessPolicy.kt`, `InvincibleWindowStateMachine.kt`, `AppRestrictionsScreen`, `RestrictionGroupsScreen`, `WindowChip`, `docs/STRICTNESS.md`, `docs/ONE_WAY_TEST.md`. |
| 13 | **Automatic "What's New" Changelog + Flavor Split** | Done | `assets/changelog.json`, `SafeMarkdown`, `WhatsNewSheet`, `ChangelogScreen`, `offline`/`github` flavors, `GitHubUpdateChecker.kt`, `docs/RELEASING.md`, `docs/FDROID.md`. |
| 14 | **Update 7A: Usage Limits, VPN, Tamil L10n, Dragon & Invincible Dial** | Done | `UsageLimitEngine.kt`, zero-gap `BlackholeVpnService.kt`, `gen_l10n` + `NotoSansTamil.ttf` + `values-ta`, dragon mascot poses, Cool theme (`theme_contrast_test.dart`), `InvincibleWindowScreen`. |
