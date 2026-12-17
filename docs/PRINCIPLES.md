# StudyHelper Golden Principles

1. **Offline-First, Privacy-First:**
   - Zero `android.permission.INTERNET` in `AndroidManifest.xml` (enforced by CI).
   - Zero analytics, zero crash-reporting SDKs, zero accounts, zero ads, zero network libraries.
2. **Minimal Permissions:**
   - Every Android permission must be strictly necessary and justified in [docs/PERMISSIONS.md](PERMISSIONS.md).
3. **Honest Security ("Friction, Not a Fortress"):**
   - Designed to stop impulsive, casual bypasses. Advanced bypasses (`adb`, root, factory reset, safe mode) are out of scope and documented in [docs/THREAT_MODEL.md](THREAT_MODEL.md). Never claim "unbypassable".
4. **Battery-Efficient:**
   - Event-driven (`AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED` + `UsageStatsManager.queryEvents`), no busy polling, no unnecessary wake locks.
5. **Reliable Native Engine:**
   - All blocking and monitoring logic runs in Kotlin (`ForegroundService` + `AccessibilityService` + `WorkManager` + `BOOT_COMPLETED`), surviving UI swipe-away, process death, and reboot.
6. **Accessibility Service Discipline:**
   - Used **only** for foreground-app detection and the settings guard while a lock is active.
   - **Never** reads, logs, or stores screen content, text, or keystrokes.
7. **Clean Architecture & Accessibility:**
   - Feature-first folders, small focused files, unit/engine tests, TalkBack labels, high contrast, dark & light Material 3 themes.
8. **Code Quality:**
   - `dart format`, `flutter analyze`, `ktlint`/Gradle checks in CI, and Conventional Commits.
