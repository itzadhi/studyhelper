# Threat Model: "Friction, Not a Fortress" (`THREAT_MODEL.md`)

## Goal
StudyHelper is a **digital wellbeing tool**, not an enterprise MDM or parental-control rootkit. Its goal is to add calm, deliberate **friction** against impulsive, half-asleep, or habitual app-opening—giving your prefrontal cortex a moment to catch up.

## In Scope (What We Defend Against)
1. **Impulsive App Switching:** Instant native overlay when a monitored app hits its consecutive-use limit or is opened during a Focus / Overnight block.
2. **One-Tap Uninstall / Force Stop:** Optional Device Admin + Accessibility Settings Guard intercepts StudyHelper's App Info, Accessibility toggle, and Device Admin deactivation screens while a lock is active.
3. **System Clock Tampering:** Cooldown and lock timers use monotonic `SystemClock.elapsedRealtime()` (plus persisted boot/wall offsets) so changing the phone's date/time does not skip a cooldown.
4. **Accidental Service Kill:** `WorkManager` periodic health check + `BOOT_COMPLETED` receiver re-arms active blocks and alerts the user if a permission was revoked.
5. **Casual PIN Guessing:** App PIN is stored as a salted hash backed by `AndroidKeystore`, with `allowBackup="false"` and R8 obfuscation on release builds.

## Out of Scope (Honest Limitations)
We **do not** attempt to defend against:
- `adb` (`adb uninstall`, `adb shell pm disable-user`, `adb shell am force-stop`)
- Rooted devices, Magisk/Xposed modules, custom ROMs
- Booting into Android Safe Mode (which disables third-party Accessibility/Device Admin services)
- Factory reset or flashing firmware

## 30-Day Cooling-Off Protection & Trusted Clock Limits
When the user opts into **Protection Mode**:
- **State Machine:** `PROTECTED` → `REQUESTED` (30-day trusted countdown) → `UNLOCK_WINDOW` (48-hour relax window) → `UNPROTECTED`. Cancelling a request is instant; disabling requires PIN + typed commitment phrase (`"I COMMIT TO 30 DAYS"`) + 30 days. Forgotten PIN resets follow the same 30-day request flow.
- **Trusted Clock:** Uses `SystemClock.elapsedRealtime()` deltas while booted plus `Settings.Global.BOOT_COUNT` to detect reboots. Powered-off time across a reboot is credited **only** if `Settings.Global.AUTO_TIME == 1`, no `ACTION_TIME_CHANGED` / `ACTION_TIMEZONE_CHANGED` broadcast occurred, and the wall-clock delta is positive.
  - *Consequence:* Keeping the phone powered off, or turning off automatic network time, earns **zero** off-time credit toward the 30 days. Manual date/time jumps (+40 days or -40 days) are ignored and logged locally.
- **Settings Guard Limits:** Blocks only StudyHelper's own App Info, Accessibility detail, Device Admin deactivate, and Uninstall dialogs using `assets/guard_matchers.json` without ever trapping the rest of Android Settings. Android OS restrictions prevent intercepting the hardware volume-key Accessibility shortcut or Quick Settings tile on some Android versions; if the service is disabled anyway, the Foreground Service `ContentObserver` posts a high-priority full-screen reminder (or auto-restores if the user voluntarily granted `WRITE_SECURE_SETTINGS` via ADB).

## Emergency Safety Valve
A user must never be locked out of critical communication:
- **Always Whitelisted:** Phone dialer, default SMS/Messages, Maps/Navigation, and Emergency Dialer.
- **Deliberate Emergency Unlock:** A slow, multi-step path (waiting timer + typing a commitment phrase) is always available so a user is never permanently trapped.

## Local Blackhole VPN Limits
- **One VPN at a time:** Android allows only one active `VpnService` per user profile. Starting another VPN app disconnects StudyHelper's local VPN; while `PROTECTED`/`REQUESTED`, `BlackholeVpnService` logs a tamper event and posts a high-priority reconnect alert.
- **App-scope only:** We cannot block opening the same website inside a different, unblocked browser/app.
- **Multi-user / Work Profile / Dual Apps:** Android isolates VPN profiles per user (`UserHandle`), so cloned/work-profile apps require their own rule inside that profile. Apps sharing a `sharedUserId` are routed together by Android.
