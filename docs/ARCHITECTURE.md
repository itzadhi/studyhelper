# StudyHelper Architecture (`ARCHITECTURE.md`)

## High-Level Overview

StudyHelper splits **UI & reflection** (Flutter) from **monitoring & enforcement** (Kotlin) so that blocking continues reliably even when the Flutter UI is closed or swiped away.

```
+-------------------------------------------------------------------+
|                        FLUTTER UI (Dart)                          |
|  Riverpod + go_router + Material 3 + fl_chart + Drift (SQLite)    |
+---------------------------------+---------------------------------+
                                  |
                    Pigeon (Type-safe RPC) + EventChannel
                                  |
+---------------------------------v---------------------------------+
|                     KOTLIN NATIVE ENGINE (Android)                |
|                     (ZERO INTERNET PERMISSION)                    |
|                                                                   |
|  +---------------------+   +------------------+   +------------+  |
|  | AccessibilityService|   | UsageStatsManager|   | SQLite +   |  |
|  | (Foreground pkg +   |-->| (UsageEvents     |-->| Keystore   |  |
|  |  Settings Guard)    |   |  session timing) |   | (PIN/Rules)|  |
|  +----------+----------+   +------------------+   +------------+  |
|             |                                           ^         |
|             v                                           |         |
|  +---------------------+   +------------------+   +-----+------+  |
|  | ForegroundService   |   | Native Overlay   |   | Privileged |  |
|  | (Active timers &    |-->| (WindowManager / |   | Backend    |  |
|  |  notification)      |   |  BlockActivity)  |   | (AIDL)     |  |
|  +---------------------+   +------------------+   +-----+------+  |
+---------------------------------------------------------|---------+
                                                          |
                Binder delivered via ContentProvider.call()
                (signature perm + UID 2000/0 + token check)
                                                          |
+---------------------------------------------------------v---------+
|          shell-server (Dex entry inside APK via app_process)      |
|  Runs as shell (UID 2000) or root (UID 0). Typed AIDL whitelist:  |
|  self-grant WRITE_SECURE_SETTINGS, adb lockdown, AppOps keeper.   |
+---------------------------------------------------------^---------+
                                                          |
                                 Localhost ADB (`app_process` exec)
                                                          |
+---------------------------------------------------------|---------+
|        studyhelper-link (Separate companion APK in companion/)    |
|  ONLY component with INTERNET (loopback-only wireless debugging). |
|  Pairs/connects to 127.0.0.1 / localhost, starts shell-server, exits|
+-------------------------------------------------------------------+
```

## Layer Responsibilities

1. **Flutter UI (`lib/`):**
   - Onboarding & Permission Wizard
   - Home / Daily Check-in, Cooldown Slider, App Picker, Stats (`fl_chart`), Settings
   - Drift SQLite database for daily check-in goals, journal/notes, and detox history
2. **Pigeon Bridge (`pigeons/studyhelper_api.dart`):**
   - Type-safe synchronous/async calls between Dart and Kotlin:
     - Permission status checks & deep-link settings intents
     - Installed apps list, monitored app rules, focus/overnight/cooldown state
     - PIN setup/verification & friction guard status
   - `EventChannel` for live countdown ticks and engine state updates
3. **Kotlin Engine (`android/app/src/main/kotlin/dev/studyhelper/studyhelper/`):**
   - `StudyHelperAccessibilityService`: Listens to `TYPE_WINDOW_STATE_CHANGED` only; detects foreground package name and enforces active blocks or the Settings Guard.
   - `EngineService` (Foreground Service): Maintains active focus/cooldown/overnight timers using `SystemClock.elapsedRealtime()` so clock tampering cannot skip cooldowns.
   - `UsageTracker`: Queries `UsageStatsManager.queryEvents()` for accurate foreground intervals.
   - `BlockOverlayManager` / `BlockActivity`: Native overlay/activity rendered immediately without waiting for Flutter engine warm-up.
   - `Room` + `AndroidKeystore`: Stores engine rules, active lock timestamps, and salted PIN hashes independently of Flutter.
   - `BootReceiver` & `EngineHealthWorker` (`WorkManager`): Re-arms schedules after reboot and notifies if permissions were revoked.
