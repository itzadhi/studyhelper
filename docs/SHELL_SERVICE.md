# Built-In Privileged Shell Service (`SHELL_SERVICE.md`)

StudyHelper includes a built-in, Shizuku-style privileged `shell-server` (`ShellServerMain`) inside the main APK. It runs as `shell` (UID 2000) or `root` (UID 0) via `app_process` and exposes a strictly whitelisted AIDL interface (`IStudyHelperShellService.aidl`) — never arbitrary shell command execution.

## 4 Ways to Start

### A) Wireless Debugging (Android 11+, No PC) — via `studyhelper-link`
1. Install `studyhelper-link` (`dev.studyhelper.link`, signed with the same key).
2. Open **Settings → 30-Day Protection → Enhanced Protection → Guided Setup**.
3. In `studyhelper-link`, tap **Pair via Notification** (or enter the 6-digit pairing code) while viewing **Developer Options → Wireless Debugging**.
4. Tap **Connect & Start Shell Server**. `studyhelper-link` connects strictly to `127.0.0.1` (loopback), starts `ShellServerMain`, delivers the Binder to StudyHelper, and exits.

### B) PC ADB Script (Any Android 8+ Device)
Run from your computer with USB debugging connected:
```sh
sh scripts/start-shell-server.sh <SESSION_TOKEN>
```
Or tap the one-line command inside **Enhanced Protection** to copy it with your session token prefilled.

### C) Root (`su`)
Tap **Re-activate** in **Enhanced Protection** (or reboot). If `su` is available, `PrivilegedBackendManager.tryStartViaRoot()` starts `ShellServerMain` directly.

### D) External Shizuku (Optional Fallback)
If you already run the Shizuku app and grant StudyHelper permission, `ExternalShizukuBackend` binds `ShizukuUserService` automatically whenever the built-in server isn't running.

## Auto-Start After Reboot (Limits)
- **Rooted devices:** `BootReceiver` restarts `ShellServerMain` via `su` on `BOOT_COMPLETED`.
- **Non-root (Android 11+):** If `WRITE_SECURE_SETTINGS` was granted and `studyhelper-link` is paired, `BootReceiver` briefly toggles `adb_wifi_enabled` so `studyhelper-link` can reconnect over `127.0.0.1` and start `ShellServerMain`, then ADB lockdown turns it back off.
  - *Limits:* Requires Wi-Fi at boot and may be delayed by OEM background restrictions. If auto-start fails, `EngineForegroundService` / `EngineHealthWorker` posts a **"Re-activate protection"** reminder.

## DEV_MODE Safety & Recovery
- `debug` builds (`BuildConfig.DEV_MODE == true`) **never** enforce ADB lockdown or Developer Options guard and display a `DEV MODE` badge.
- `release` builds enforce ADB lockdown only after explicit user confirmation of Protection Mode, and save previous `adb_enabled`, `adb_wifi_enabled`, and `development_settings_enabled` values to restore when `UNLOCK_WINDOW` opens or `UNPROTECTED` is reached.
- Recovery: Wait for the 30-day `UNLOCK_WINDOW` (48 hours) to relax all guards automatically, or factory reset (out of scope per `docs/THREAT_MODEL.md`).
