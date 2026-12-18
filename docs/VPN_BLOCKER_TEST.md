# Internet Blocker (Blackhole VPN) Device Test Checklist (`VPN_BLOCKER_TEST.md`)

1. **No `INTERNET` Permission:**
   - Run `aapt dump permissions build/app/outputs/flutter-apk/app-arm64-v8a-release.apk` and confirm `android.permission.INTERNET` is absent.
2. **IPv4 + IPv6 Blackhole (No Leak):**
   - Block `com.android.chrome` in Internet Blocker. Grant local VPN consent.
   - Open Chrome and load an IPv4 and IPv6 site -> both fail immediately; unblocked apps remain online.
   - Verify via `adb shell dumpsys connectivity` and `adb shell ip route` / `ip -6 route`.
3. **Fail-Closed & Process Kill:**
   - Enable Always-on VPN + Block connections without VPN in Android VPN settings.
   - Force-kill StudyHelper UI / check `EngineForegroundService` & `BlackholeVpnService` restart via `EngineHealthWorker` / `START_STICKY`.
4. **Takeover / Revoke Detection:**
   - Start another VPN app while `PROTECTED` -> confirm `BlackholeVpnService.onRevoke()` / `NetworkCallback.onLost` logs a tamper event and posts the reconnect alert notification.
5. **Settings Guard (VPN Dialog Only):**
   - While `PROTECTED`, open Android VPN settings for StudyHelper -> Settings Guard blocks Disconnect / Forget / Always-on toggle.
   - Open VPN settings for another VPN app -> remains usable.
6. **Reboot Persistence:**
   - Reboot device -> `BootReceiver` (`BOOT_COMPLETED` / `LOCKED_BOOT_COMPLETED` / `USER_UNLOCKED`) re-arms `BlackholeVpnService.sync()`.
