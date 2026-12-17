# Privileged Shell Service Device Checklist (`SHELL_SERVICE_TEST.md`)

1. **Wireless Pairing (`studyhelper-link`):** Install `studyhelper-link` alongside StudyHelper, open **Enhanced Protection → Guided Setup**, pair via Wireless Debugging, and verify status becomes `Running (Built-in UID 2000)`.
2. **PC ADB Script:** Run `sh scripts/start-shell-server.sh <TOKEN>` and confirm Binder delivery in **Privileged Audit Log**.
3. **Instant Accessibility Self-Heal:** Turn off StudyHelper's Accessibility Service (or run `adb shell settings put secure enabled_accessibility_services ""` while `PROTECTED`) and verify it is immediately re-enabled.
4. **ADB Lockdown (Release build only):** While `PROTECTED` on a release build, toggle USB Debugging / Developer Options on; verify `adb_enabled` is reverted to `0` and logged.
5. **App Process Kill:** Swipe StudyHelper away from Recents; confirm `studyhelper_shell` stays alive (`adb shell ps -A | grep studyhelper_shell`).
6. **App Uninstall:** Uninstall `dev.studyhelper.studyhelper`; confirm `studyhelper_shell` exits within 30 seconds.
7. **Reboot:** Reboot device; confirm `BootReceiver` auto-starts (or posts "Re-activate protection" reminder if Wi-Fi is off).
8. **DEV_MODE Safety:** Install a `debug` build with `PROTECTED` active; confirm `DEV MODE` badge is visible and USB debugging is **not** locked out.
9. **CI Privacy Checks:** Confirm `android/` has zero `android.permission.INTERNET` references and `companion/` has zero non-loopback addresses.
