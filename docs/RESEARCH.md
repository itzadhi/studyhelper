# Reference Repository Research (`RESEARCH.md`)

Before designing StudyHelper, we studied existing open-source Android digital wellbeing and app-blocker projects to understand proven patterns and common pitfalls. *(Ideas and architectural lessons only—zero code copied.)*

## Surveyed Projects

### 1. Mindful (`akaMrNagar/Mindful`, GPL-3.0)
- **Foreground Detection:** Combines `UsageStatsManager` (accurate daily/weekly stats and quotas) with `AccessibilityService` (`TYPE_WINDOW_STATE_CHANGED`) for instant app-launch interception.
- **Blocking:** Native Kotlin foreground service + `WindowManager` overlay/redirect; also uses a local `VpnService` for website filtering.
- **OEM Survival:** `ForegroundService` + `BOOT_COMPLETED` + `WorkManager` periodic checks.
- **Lessons / Weaknesses to Improve:** Hybrid Flutter + Kotlin via `MethodChannel` works well, though untyped `MethodChannel` calls are error-prone compared to **Pigeon**. StudyHelper avoids `VpnService` (not needed for app-only focus) to keep permissions minimal.

### 2. Nudge (`astraedus/nudge`, Open Source / Zero-Internet)
- **Foreground Detection:** `AccessibilityService` window state events.
- **Blocking:** Uses `SYSTEM_ALERT_WINDOW` overlay with delay/breathing exercises and reel/short counters.
- **Privacy:** Explicitly omits `android.permission.INTERNET`—strong inspiration for our CI `INTERNET` guard.
- **Lessons / Weaknesses:** Minimalist UI; lacks consecutive-use cooldown sliders and overnight streak mechanics.

### 3. Reef (`PranavPurwar/Reef`, FOSS)
- **Foreground Detection:** `UsageStatsManager` + `AccessibilityService`.
- **Blocking:** Focus modes with whitelists and scheduled blocks.
- **Lessons / Weaknesses:** Good Material You polish, but needs stronger friction against casual Settings/App Info force-stops.

### 4. Open TimeLimit (`fossdroid` / Open TimeLimit)
- **Foreground Detection:** `UsageEvents` (`ACTIVITY_RESUMED` / `ACTIVITY_PAUSED`) + `AccessibilityService`.
- **Blocking:** `WindowManager` overlay when quota reaches zero.
- **Lessons / Weaknesses:** Historically Java/XML-heavy; `UsageEvents` parsing must carefully handle warm starts, split-screen, and midnight rollovers.

### 5. Reality (`pawanwashudev-official/Reality`)
- **Friction Guard:** Uses Device Administrator to prevent one-tap uninstalls during strict focus locks.
- **Lessons / Weaknesses:** Very strict lockouts can trap users if no emergency dialer/unlock path exists—StudyHelper always whitelists Phone/Messages/Maps/Emergency and provides a slow deliberate unlock.

## Architectural Synthesis for StudyHelper
- **Pigeon + `EventChannel`** instead of raw `MethodChannel` strings.
- **Kotlin Room + Android Keystore** for engine state so the blocker never depends on Flutter or Drift being alive.
- **Native Overlay** (fast, zero Flutter-engine cold-start delay) + **Flutter Material 3 UI** for rich charts, onboarding, and daily check-ins.
