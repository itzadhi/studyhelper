# StudyHelper Agent Rules

Always read `docs/PRINCIPLES.md`, `docs/DESIGN.md`, and `docs/ARCHITECTURE.md` before writing new code.

## Stack
- **UI:** Flutter (Material 3), Dart, Riverpod (`flutter_riverpod`), `go_router`, `fl_chart`
- **Bridge:** Pigeon (type-safe Flutter <-> Kotlin) + `EventChannel` for live streams
- **Native Engine:** Kotlin (Android minSdk 26), Coroutines/Flow, Foreground Service, `AccessibilityService`, `UsageStatsManager`, `WorkManager`, Room, Android Keystore
- **Storage:** Drift (SQLite) on Flutter; Room + Keystore-backed encryption on Kotlin

## Non-Negotiable Principles
1. **100% Offline:** Never add `android.permission.INTERNET` or any network/telemetry/analytics SDK.
2. **Native Engine Owns Blocking:** All app-blocking, consecutive-use timers, and settings-guard logic live in Kotlin so they survive UI kill, swipe-away, and reboot.
3. **Accessibility Discipline:** Only inspect foreground package/class names. Never read or store screen text or user input.
4. **Honest Security:** Friction only ("friction, not a fortress"). Never claim unbypassability.
5. **Small, Feature-First Files:** Organize Dart under `lib/features/<feature>/` and shared UI under `lib/shared/widgets/` using tokens from `docs/DESIGN.md`.
6. **Documentation:** Update `docs/CHANGELOG.md` after every milestone. Record architectural or stack changes in `docs/DECISIONS.md`.
7. **Commits:** Use Conventional Commits (`feat:`, `fix:`, `docs:`, `chore:`).
