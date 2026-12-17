# 30-Day Protection & Settings Guard Device Checklist (`PROTECTION_TEST.md`)

Run this manual verification checklist on a physical Android device (`adb`) after installing the release APK.

## Prerequisites
- Accessibility Service, Usage Access, Display Over Other Apps, Notifications, and Device Admin enabled.
- 30-Day Protection Mode enabled in **Onboarding** or **Settings → 30-Day Protection** with a 4+ digit PIN.

## Checklist
1. **Accessibility Page Guard:** Open Android Settings → Accessibility → StudyHelper.
   - *Expected:* StudyHelper returns to Home (`GLOBAL_ACTION_HOME`) and shows the calm "StudyHelper is protected" overlay.
2. **App Info / Force Stop Guard:** Open Android Settings → Apps → StudyHelper.
   - *Expected:* StudyHelper returns to Home and blocks access to Force Stop / Uninstall. Other apps' App Info pages remain accessible.
3. **Device Admin Deactivate Guard:** Open Device Admin settings and tap StudyHelper → Deactivate.
   - *Expected:* `onDisableRequested()` warning appears and/or Settings Guard returns to Home.
4. **Uninstall Dialog Guard:** Attempt to uninstall StudyHelper from the launcher.
   - *Expected:* Blocked by Device Admin + Settings Guard.
5. **Clock Tampering (+40 days):** Disable Automatic Date & Time, set system date +40 days, reopen **30-Day Protection**.
   - *Expected:* Countdown does **not** unlock; a clock-change event appears in **Clock Events Log**.
6. **Reboot Persistence:** Reboot the phone (`adb reboot`).
   - *Expected:* `BootReceiver` + `WorkManager` re-arm `EngineForegroundService`; state remains `PROTECTED` / `REQUESTED`.
7. **Self-Heal Notification:** If Accessibility is turned off (e.g., via ADB `settings put secure enabled_accessibility_services ...`), observe notification shade.
   - *Expected:* High-priority full-screen reminder appears ("StudyHelper protection was turned off") and tamper log records the event. (If `WRITE_SECURE_SETTINGS` was granted via ADB, the service auto-restores.)
8. **Request & Instant Cancel:** In `/protection`, tap **Request to turn off protection**, enter PIN + `"I COMMIT TO 30 DAYS"`, verify `REQUESTED` countdown starts, then tap **Cancel request**.
   - *Expected:* Instantly returns to `PROTECTED`.
