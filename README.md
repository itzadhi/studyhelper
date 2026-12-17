# StudyHelper

**Free, open-source, 100% offline digital wellbeing and app-blocker for Android.**

No accounts. No telemetry. No ads. No `INTERNET` permission.

StudyHelper helps you break doomscrolling habits with consecutive-use cooldowns, focus sessions ("Block All Apps Now"), overnight sleep blocks with streak tracking, daily check-in goals, and honest, local-only friction against impulsive bypasses.

---

## Core Principles

- **100% Offline & Private:** Zero network permissions (`android.permission.INTERNET` is explicitly forbidden and enforced in CI). All usage stats, goals, and PIN hashes stay on your device.
- **Native Engine:** Monitoring and blocking run in a Kotlin Android engine (`AccessibilityService` + `UsageStatsManager` + Foreground Service + `WorkManager`), so blocks keep working even if the Flutter UI is swiped away.
- **Accessibility Disclosure:** StudyHelper uses Android's `AccessibilityService` **only** to detect the current foreground package name and guard StudyHelper's own settings/uninstall screens while a lock is active. It **never** reads, logs, or stores screen text, passwords, or personal content.
- **Honest Security ("Friction, Not a Fortress"):** Designed to stop impulsive, casual bypasses. Advanced bypasses (ADB, root, safe mode, factory reset) are intentionally out of scope. See [docs/THREAT_MODEL.md](docs/THREAT_MODEL.md).

## Features (Roadmap)

- [x] **Milestone 1:** Onboarding & Permission Wizard (Usage Access, Accessibility, Overlay, Notifications, Battery Exemption, Device Admin)
- [x] **Milestone 2:** App Picker & App Monitoring
- [x] **Milestone 3:** Accurate Usage Tracking (`UsageEvents`) & Daily/Weekly Stats
- [x] **Milestone 4:** Anti-Doom Scrolling (Consecutive-use limit → forced cooldown)
- [x] **Milestone 5:** Block All Apps Now (Timed focus session + emergency whitelist)
- [x] **Milestone 6:** Overnight Block + Night Streak Counter
- [x] **Milestone 7:** Daily Check-in & Goal System
- [x] **Milestone 8:** "Time Detoxed" Stats & Area Charts
- [x] **Milestone 9:** Native Block Overlay (Countdown, breathing prompt, quotes, no easy dismiss)
- [x] **Milestone 10:** Friction Guard (Settings guard, 30-day cooling-off unlock, trusted clock, Keystore PIN)
- [x] **Milestone 11:** Settings, Dark/Light Themes, Local Backup/Export, Localization (`en`, `ta`)

## Tech Stack

- **UI:** Flutter (Material 3), Dart, Riverpod, `go_router`, `fl_chart`
- **Bridge:** Pigeon (type-safe Flutter ↔ Kotlin) + `EventChannel`
- **Native Engine:** Kotlin (Android minSdk 26), Coroutines/Flow, Foreground Service, `AccessibilityService`, `UsageStatsManager`, `WorkManager`, Room
- **Local Storage:** Drift (SQLite) on Flutter, Room + Android Keystore on Kotlin

## Building from Source

See [CONTRIBUTING.md](CONTRIBUTING.md) for prerequisites, local keystore signing, and `adb` installation steps.

## License

Licensed under the [GNU General Public License v3.0](LICENSE).
