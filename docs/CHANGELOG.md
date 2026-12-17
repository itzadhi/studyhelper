# Changelog

All notable changes to StudyHelper will be documented in this file.

## [Unreleased]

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
