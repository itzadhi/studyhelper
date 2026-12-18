# Permissions & Privacy Justification (`PERMISSIONS.md`)

StudyHelper requests only the minimum Android permissions required to function 100% offline. **No `INTERNET` permission is ever requested.**

| Permission / Special Access | Why It Is Needed | What It Never Does |
|---|---|---|
| `PACKAGE_USAGE_STATS` (Usage Access) | Reads `UsageEvents` to calculate accurate foreground app time and daily/weekly screen-time stats. | Never leaves the device or uploads usage history. |
| `BIND_ACCESSIBILITY_SERVICE` (Accessibility) | Detects the current foreground app package name in real time so blocks trigger instantly, and guards StudyHelper's App Info / Uninstall / Device Admin settings while a lock is active. | **Never** reads, logs, or stores screen text, passwords, notifications, or keystrokes. |
| `SYSTEM_ALERT_WINDOW` (Display Over Other Apps) | Shows the native calm block screen over a blocked app immediately. | Never draws invisible tap-jacking overlays. |
| `POST_NOTIFICATIONS` (Android 13+) | Required to show the persistent Foreground Service status notification and gentle cooldown reminders. | Never sends marketing or promotional notifications. |
| `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS` | Prevents Android Doze and aggressive OEM task killers from terminating the blocking service. | Never runs busy-wait polling loops. |
| `BIND_DEVICE_ADMIN` (Optional Friction Guard) | Prevents impulsive one-tap uninstallation while a lock is active. | Never used for enterprise wipe, remote lock, or tracking. |
| `BIND_VPN_SERVICE` (Local Blackhole VPN) | Routes ONLY chosen blocked apps into a local on-device blackhole tunnel (IPv4 + IPv6) with no `INTERNET` permission. | Never forwards traffic, never reads payloads, never opens sockets. |
| `RECEIVE_BOOT_COMPLETED` | Re-arms scheduled Overnight Blocks and active cooldowns after device reboot. | — |
| `QUERY_ALL_PACKAGES` | Lists installed user-facing apps in the App Picker so you can choose which apps to monitor. | Never inventories or transmits installed app lists. |

## Play Store Policy Honesty
Google Play strictly reviews `BIND_ACCESSIBILITY_SERVICE` and `QUERY_ALL_PACKAGES`. If distributed on Google Play in the future, prominent in-app disclosures (included in our Onboarding Wizard) and a clear privacy policy explaining local-only usage are mandatory. F-Droid / GitHub Releases APK distribution has no such gatekeeping, and StudyHelper is designed first for direct APK / F-Droid transparency.
