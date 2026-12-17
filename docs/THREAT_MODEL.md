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

## Emergency Safety Valve
A user must never be locked out of critical communication:
- **Always Whitelisted:** Phone dialer, default SMS/Messages, Maps/Navigation, and Emergency Dialer.
- **Deliberate Emergency Unlock:** A slow, multi-step path (waiting timer + typing a commitment phrase) is always available so a user is never permanently trapped.
