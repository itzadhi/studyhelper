# OEM Battery & Background Survival Guide (`OEM_BATTERY.md`)

Android OEMs aggressively kill background services to save battery—even when `ForegroundService` and `AccessibilityService` are enabled. See [dontkillmyapp.com](https://dontkillmyapp.com/) for device-specific details.

## How StudyHelper Stays Alive Without Draining Battery
1. **Event-Driven Detection:** `StudyHelperAccessibilityService` wakes only on `TYPE_WINDOW_STATE_CHANGED`, not via polling loops.
2. **No Continuous WakeLocks:** Timers rely on `SystemClock.elapsedRealtime()` and scheduled alarms/`WorkManager` rather than holding CPU wake locks.
3. **WorkManager + `BOOT_COMPLETED`:** Restores active blocks after reboot and checks service health every 15 minutes (minimum WorkManager interval) without keeping a second process.

## Per-OEM User Steps

### Xiaomi (MIUI / HyperOS)
1. **Settings → Apps → Manage apps → StudyHelper → Autostart:** Enable **Autostart**.
2. **Battery saver:** Set to **No restrictions**.
3. **Recent apps:** Lock StudyHelper in the recents switcher (long-press → padlock icon).

### Samsung (One UI)
1. **Settings → Battery → Background usage limits:** Add StudyHelper to **Never auto sleeping apps**.
2. **App info → Battery:** Select **Unrestricted**.

### Oppo / Realme / OnePlus (ColorOS / OxygenOS)
1. **App info → Battery usage:** Enable **Allow background activity** and **Allow auto launch**.
2. Lock StudyHelper in Recents.

### Vivo / iQOO (FuntouchOS / OriginOS)
1. **Settings → Battery → Background power consumption management:** Set StudyHelper to **High background power consumption**.
2. Enable **Autostart** in iManager.

### Stock Android / Pixel
1. **App info → App battery usage:** Select **Unrestricted** (handled in our Onboarding Wizard via `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS`).
