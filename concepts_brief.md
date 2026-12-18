# StudyHelper Update 7B — 12h Time, Complete L10n, Anti-Bypass Hardening & UI Redesign

* **Author:** Adhi
* **Date:** 2026-12-18

## Overview
A multi-lens audit of StudyHelper identified remaining 24-hour time strings, incomplete Tamil localization across Flutter and native Kotlin services, VPN/overlay bypass vectors, broken Restriction Group toggle/delete/select flows, unvirtualized Internet Blocker lists, outdated Changelog entries, and the unwanted `InvisibleWindow` ("Hide from Recents & Screenshots") setting.

## Analysis
1. **12-Hour Format Everywhere:** `InvincibleWindowStateMachine.formatMinute`, `app_restrictions_screen.dart._fmtMin`, OS-dependent `TimeOfDay.format(context)`, and `showTimePicker` without `alwaysUse24HourFormat: false` leaked 24-hour times. A single `formatTime12h` + `showTimePicker12h` utility and updated `InvincibleWindowStateMachine.formatMinute` enforce `h:mm AM/PM` everywhere.
2. **Complete English/Tamil Localization:** `LocaleHelper.localizedContext` was unused by `BlockOverlayManager`, `BlockActivity`, `EngineForegroundService`, `BlackholeVpnService`, and `StudyHelperAccessibilityService`, and Flutter screens contained hardcoded English literals. Centralizing native strings in `values/` + `values-ta/` and expanding `app_en.arb`/`app_ta.arb` + `AppStrings` fixes both layers.
3. **VPN & Overlay Hardening:** `SettingsGuard` required `mentionsOurApp` (`"StudyHelper"`) even on Android's `VpnDialog`, allowing Disconnect/Forget bypasses. `BlockOverlayManager` lacked `KEYCODE_BACK` interception and dismissed before `onGoHome()`, creating a reopen race, and `BlockActivity` lacked `resizeableActivity="false"`.
4. **Restriction Groups, Internet Blocker & Changelog:** `_GroupDoodleCard` disabled `Switch` whenever `group.enabled` was true, omitted the `onDelete` button, hardcoded `progress: 0.35`, and ignored `daysMask` in `_WeekMapCard`. `InternetBlockerScreen` lacked list virtualization and filter chips. `assets/changelog.json` only contained `1.0.0` in English.
5. **Remove `InvisibleWindow`:** Removed `invisibleWindowProvider`, UI row, ARB keys, Pigeon methods, `StudyHelperHostApiImpl` overrides, and `MainActivity.applyInvisibleWindow`.

## Goals vs. Non-Goals
* **In-Scope Goals:** Consistent 12h AM/PM time, complete `en`/`ta` localization, hardened VPN Settings Guard + anti-bypass overlay, working Restriction Group toggle/delete/select + redesigned cards, virtualized Internet Blocker with filters, localized Changelog, and removal of `InvisibleWindow`.
* **Out-of-Scope Non-Goals:** Changing `offline` APK's zero-`INTERNET` guarantee or claiming defense against `adb`/root/safe-mode (`docs/THREAT_MODEL.md`).

## Alternatives Weighed
* **12h Time:** OS-dependent `DateFormat.jm` vs forced `formatTime12h` + `alwaysUse24HourFormat: false` (chosen: prevents 24h OS leaks).
* **Native L10n:** Passing strings over Pigeon vs `values-ta/strings.xml` + `LocaleHelper.localizedContext` (chosen: works in boot/background services before Flutter starts).
* **Overlay Hardening:** `BlockActivity` only vs hardened `BlockOverlayManager` + `resizeableActivity="false"` + post-Home re-check (chosen: stops Recents/Back/Split-screen races).

## Key Decisions & Staging for Next Steps
* Implement `time_format.dart`, remove `InvisibleWindow` and regenerate Pigeon, wire `LocaleHelper` across all Kotlin services, harden `SettingsGuard` + `BlockOverlayManager`, redesign `RestrictionGroupsScreen` / `InternetBlockerScreen` / `ChangelogScreen`, and verify all CI checks + device install.
