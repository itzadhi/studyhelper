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

## ADR-004: Dark "Study" Default + Light Pastel Theme (Superseded by ADR-009)
- **Status:** Superseded by ADR-009.
- **Decision:** Default to the calm dark espresso/charcoal "Study" aesthetic with a Material 3 theme switch to the pastel lavender/sky/blush Light theme.
- **Reasoning:** Matches the user's visual reference while reducing eye strain during late-night study and overnight blocks.

## ADR-005: `elapsedRealtime()` for Cooldown & Lock Timers
- **Decision:** Store monotonic `SystemClock.elapsedRealtime()` deltas (with boot-count awareness) for active cooldowns and friction-guard delays.
- **Reasoning:** Prevents casual bypass by changing the device's wall-clock time in Android Settings.

## ADR-006: Native `SQLiteOpenHelper` (`EngineDatabaseHelper`) for Kotlin Engine State (Superseded by ADR-009)
- **Status:** Superseded by ADR-009.
- **Decision:** Use Android's built-in `SQLiteOpenHelper` (`studyhelper_engine.db`) in Kotlin instead of Room/KSP.
- **Reasoning:** Provides zero-dependency, fast builds with AGP 9.3 / Kotlin 2.4 without KSP/annotation-processor version churn, while keeping engine state 100% independent of Flutter.

## ADR-007: Built-In Privileged Shell Service + Isolated `studyhelper-link` Companion (Removed)
- **Status:** Removed in the Shizuku/ADB & `studyhelper-link` removal milestone; friction-only mode is now the sole architecture.
- **Decision:** Originally planned a Shizuku-style privileged `shell-server` dex entry point and `companion/` APK (`dev.studyhelper.link`).
- **License Compatibility Check (against GPL-3.0):**
  - `RikkaApps/Shizuku` & `dev.rikka.shizuku:api` / `provider` (`13.1.5`): **Apache-2.0** — compatible with GPL-3.0.
  - `MuntashirAkon/libadb-android` (`3.1.1`): **Dual GPL-3.0-or-later / Apache-2.0** — compatible with GPL-3.0.
  - `LSPosed/AndroidHiddenApiBypass` (`org.lsposed.hiddenapibypass:hiddenapibypass:6.2`): **Apache-2.0** — compatible with GPL-3.0.
- **Reasoning:** Removed to keep the codebase 100% self-contained, single-APK, and free of `INTERNET` permissions anywhere in the repo.

## ADR-008: `git-cliff` + Offline Bundled "What's New" (Superseded in part by ADR-009)
- **Status:** Offline bundled `assets/changelog.json` remains active; the `github` flavor / `GitHubUpdateChecker.kt` split was removed in ADR-009.
- **Decision:** Use `git-cliff` (MIT/Apache-2.0, GPL-3.0 compatible) + `scripts/generate_changelog.py` at build time to bundle `assets/changelog.json` and 500-char Fastlane notes.
- **Reasoning:** Zero network permission is ever added to the APK, while users still see rich formatted release notes offline.

## ADR-009: Clean-Slate Sketchbook UI, Pip Companion & Room Engine
- **Status:** Active.
- **Decision:** Replace the legacy dragon mascot, `dark_bg.jpg` photo backdrop, `GlassContainer` blur surfaces, `github` update-check flavor, `NsfwBlocker`, and `ReelsDynamicIslandManager` with a unified **Warm Sketchbook Paper** (Light) / **Midnight Sketchpad** (Dark) design system featuring **Pip** (Desk-Lamp & Ink-Spark companion), `DoodleCard` / `DoodleHeader` / `DoodleMotifBackground`, and a clean-slate Kotlin **Room** `EngineDatabase` + `RuleIntegrityManager`.
- **Reasoning:** Eliminates visual clutter, removes unused/fragile surface layers (`DecorationImage`, `BackdropFilter`), simplifies Android build to a single 100% offline APK (`no-INTERNET` invariant), and gives the native engine type-safe Room persistence with Keystore-backed rule integrity.
