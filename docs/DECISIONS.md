# Architectural Decisions (`DECISIONS.md`)

## ADR-001: License — GNU GPL-3.0
- **Decision:** Use GPL-3.0 (`LICENSE`).
- **Reasoning:** Ensures StudyHelper and any forks or redistributed modifications remain free, open-source, and auditable (no closed-source ad-ware clones).

## ADR-002: Native Kotlin Engine + Pigeon Bridge
- **Decision:** Keep all foreground detection, timers, and blocking overlays in Kotlin (`android/`), communicating with Flutter via **Pigeon** + `EventChannel`.
- **Reasoning:** Flutter's UI engine can be swiped away or killed by Android. A native Kotlin `ForegroundService` + `AccessibilityService` + `Room` database guarantees blocks continue working with minimal RAM and zero Flutter cold-start delay when showing the block overlay.

## ADR-003: Native Block Overlay (View/Compose) vs Flutter Activity
- **Decision:** Render the block overlay natively in Kotlin (`WindowManager` / dedicated native `BlockActivity`).
- **Reasoning:** Instantaneous appearance (<50ms) when a user opens a blocked app, avoiding the ~300-800ms Flutter engine warm-up flash where the distracting app would otherwise be visible.

## ADR-004: Dark "Study" Default + Light Pastel Theme
- **Decision:** Default to the calm dark espresso/charcoal "Study" aesthetic with a Material 3 theme switch to the pastel lavender/sky/blush Light theme.
- **Reasoning:** Matches the user's visual reference while reducing eye strain during late-night study and overnight blocks.

## ADR-005: `elapsedRealtime()` for Cooldown & Lock Timers
- **Decision:** Store monotonic `SystemClock.elapsedRealtime()` deltas (with boot-count awareness) for active cooldowns and friction-guard delays.
- **Reasoning:** Prevents casual bypass by changing the device's wall-clock time in Android Settings.

## ADR-006: Native `SQLiteOpenHelper` (`EngineDatabaseHelper`) for Kotlin Engine State
- **Decision:** Use Android's built-in `SQLiteOpenHelper` (`studyhelper_engine.db`) in Kotlin instead of Room/KSP.
- **Reasoning:** Provides zero-dependency, fast builds with AGP 9.3 / Kotlin 2.4 without KSP/annotation-processor version churn, while keeping engine state 100% independent of Flutter.

## ADR-007: Built-In Privileged Shell Service + Isolated `studyhelper-link` Companion
- **Decision:** Implement a Shizuku-style privileged `shell-server` dex entry point inside the main APK (`app_process` running as UID 2000/0), delivering its `IBinder` via a signature-protected `ContentProvider.call()`, and isolate the local wireless-debugging ADB socket (`INTERNET` permission) into a separate companion APK (`companion/` -> `dev.studyhelper.link`, signed with the same key).
- **License Compatibility Check (against GPL-3.0):**
  - `RikkaApps/Shizuku` & `dev.rikka.shizuku:api` / `provider` (`13.1.5`): **Apache-2.0** — compatible with GPL-3.0.
  - `MuntashirAkon/libadb-android` (`3.1.1`): **Dual GPL-3.0-or-later / Apache-2.0** — compatible with GPL-3.0.
  - `LSPosed/AndroidHiddenApiBypass` (`org.lsposed.hiddenapibypass:hiddenapibypass:6.2`): **Apache-2.0** — compatible with GPL-3.0.
- **Reasoning:** Keeps the main `studyhelper` APK 100% free of `android.permission.INTERNET` (preserving the CI invariant and offline trust guarantee), while allowing users to pair wireless debugging locally without needing a PC or third-party Shizuku install. External Shizuku remains supported as an optional fallback via `PrivilegedBackend`.

## ADR-008: `git-cliff` + `offline` / `github` Flavor Split for "What's New"
- **Decision:** Use `git-cliff` (MIT/Apache-2.0, GPL-3.0 compatible) + `scripts/generate_changelog.py` at build time to bundle `assets/changelog.json` and 500-char Fastlane notes. Keep the default (`offline` / F-Droid) flavor 100% free of `INTERNET`, and isolate optional GitHub release checks into the `github` flavor (`GitHubUpdateChecker.kt`, opt-in, default OFF).
- **Reasoning:** Zero network permission is ever added to the default/F-Droid build, while GitHub-release users can still opt into an explicit HTTPS check against `api.github.com`.
