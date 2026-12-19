---
name: verify-studyhelper
description: "Project-local verification skill for StudyHelper (Flutter + Kotlin Android digital wellbeing app). Launches, checks, drives via ADB UIAutomator/input (or headless Flutter/Gradle stand-in when no device is attached), captures screenshots/logs/dumpsys evidence, and cleans up."
---

# Verify StudyHelper

StudyHelper is an offline-first Android app (`dev.studyhelper.studyhelper`) with a Flutter UI and a Kotlin native engine (`StudyHelperAccessibilityService`, `BlackholeVpnService`, `UsageStatsManager`, Room).

## Surface & Isolation

- **Primary surface:** Android mobile UI (`dev.studyhelper.studyhelper/.MainActivity`) + native overlays/services.
- **Isolation:** Android allows one `dev.studyhelper.studyhelper` instance per device user profile. Before driving a connected device, confirm it is a test/dev device and not in an active 30-day Protection lock you do not intend to trigger.

## Launch

### Real Device (ADB)

1. Build the offline release APK:
   ```powershell
   flutter build apk --release --flavor offline --split-per-abi
   ```
2. Install onto target `<SERIAL>`, grant runtime/special permissions, and launch `.MainActivity`:
   ```powershell
   $serial = (adb devices | Select-String "\tdevice$" | Select-Object -First 1).ToString().Split("`t")[0]
   adb -s $serial install -r build\app\outputs\flutter-apk\app-arm64-v8a-offline-release.apk
   adb -s $serial shell pm grant dev.studyhelper.studyhelper android.permission.POST_NOTIFICATIONS
   adb -s $serial shell appops set dev.studyhelper.studyhelper GET_USAGE_STATS allow
   adb -s $serial shell appops set dev.studyhelper.studyhelper SYSTEM_ALERT_WINDOW allow
   adb -s $serial shell dumpsys deviceidle whitelist +dev.studyhelper.studyhelper
   adb -s $serial shell settings put secure enabled_accessibility_services dev.studyhelper.studyhelper/dev.studyhelper.studyhelper.service.StudyHelperAccessibilityService
   adb -s $serial shell settings put secure accessibility_enabled 1
   adb -s $serial shell am start -n dev.studyhelper.studyhelper/.MainActivity
   ```
3. **Usable state check:** `adb -s $serial shell dumpsys window | Select-String "mCurrentFocus"` shows `dev.studyhelper.studyhelper/.MainActivity`, and `adb -s $serial shell dumpsys activity services dev.studyhelper.studyhelper` shows `StudyHelperAccessibilityService` bound.

### Headless Stand-In (No Device Attached)

When no ADB device or AVD emulator is attached, run the deterministic Flutter + Kotlin test suites via the helper:
```powershell
.\.agents\skills\verify-studyhelper\scripts\verify_studyhelper.ps1 -Action standin -RunId "run-01"
```

## Doctor

Run the read-only preflight check before driving:
```powershell
.\.agents\skills\verify-studyhelper\scripts\verify_studyhelper.ps1 -Action doctor
```
It verifies:
- Whether an ADB device is attached (`device` state), `dev.studyhelper.studyhelper` is installed, its `versionCode`/`versionName`, and whether `StudyHelperAccessibilityService`, `GET_USAGE_STATS`, and `SYSTEM_ALERT_WINDOW` are active.
- Offline privacy invariant: `android/app/src/main/AndroidManifest.xml` does not declare `android.permission.INTERNET`.

## Drive

Use the helper script or `adb shell` commands grounded in UIAutomator XML (`uiautomator dump`) and `Semantics`/text labels rather than blind coordinates:

- Capture UI hierarchy XML to locate button bounds:
  ```powershell
  .\.agents\skills\verify-studyhelper\scripts\verify_studyhelper.ps1 -Action uidump -RunId "run-01" -StepName "home"
  ```
- Capture screenshot proof:
  ```powershell
  .\.agents\skills\verify-studyhelper\scripts\verify_studyhelper.ps1 -Action screencap -RunId "run-01" -StepName "home"
  ```
- Tap a control by center `(x, y)` parsed from the UIAutomator `bounds="[x1,y1][x2,y2]"` attribute:
  ```powershell
  adb -s $serial shell input tap <x> <y>
  ```
- Navigate tabs via `PillNav` (`Home`, `Stats`, `Groups`, `Settings`) or inspect [features/README.md](features/README.md) for per-feature recipes.

## Evidence

Store all proof artifacts under `verification-artifacts/<RunId>/` (never deleted by cleanup):
- **Real device:** `*.png` screenshots (action + resulting state), `*.xml` UIAutomator dumps, `dumpsys` outputs (VPN/appops/accessibility), and `logcat` excerpts.
- **Stand-in:** `standin-log.txt` containing exact commands, exit codes, `l10n` key count, `flutter analyze`, `flutter test`, and Gradle unit test summaries.
- **Proof standards:** Exercise the real user path; verify side effects (`dumpsys connectivity`, `appops`, `settings`, or persisted UI state after tab switch/relaunch); never weaken a failing assertion.

## Cleanup

Tear down only what the verification run started (stop `am force-stop dev.studyhelper.studyhelper` if desired, restore any temporary test rules/VPN toggles, and remove temporary `/sdcard/` dump files on device) while preserving `verification-artifacts/<RunId>/`:
```powershell
.\.agents\skills\verify-studyhelper\scripts\verify_studyhelper.ps1 -Action cleanup -RunId "run-01"
```

## Helpers

- [scripts/verify_studyhelper.ps1](scripts/verify_studyhelper.ps1): PowerShell helper for `doctor`, `screencap`, `uidump`, `standin`, and `cleanup`.
- [features/README.md](features/README.md): Index of user-facing feature verification maps.
