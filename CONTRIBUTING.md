# Contributing to StudyHelper

Thank you for helping keep StudyHelper free, offline, and respectful of user privacy!

## Non-Negotiable Rules

1. **No `INTERNET` permission:** Never add `android.permission.INTERNET` or any networking/analytics/crash-reporting SDK. CI will fail the build if `INTERNET` appears in `AndroidManifest.xml` or `pubspec.yaml`.
2. **Accessibility Discipline:** Never read or store screen content (`getRootInActiveWindow` text traversal, keylogging, etc.). Only inspect foreground package/class names for app blocking and the settings guard.
3. **Small, Feature-First Files:** Keep Dart and Kotlin files focused and modular. Follow `docs/DESIGN.md` tokens and shared widgets.
4. **Update Docs:** Update `docs/CHANGELOG.md` and `docs/DECISIONS.md` for behavioral or architectural changes.

## Prerequisites

- Flutter SDK (stable channel, Dart 3.10+)
- Android SDK (API 26+ minSdk, latest targetSdk) & JDK 17
- `adb` (Android Platform Tools) for device testing

## Local Development & Build

```bash
# 1. Fetch dependencies
flutter pub get

# 2. Static analysis & formatting
dart format --output=none --set-exit-if-changed .
flutter analyze

# 3. Run unit & widget tests
flutter test

# 4. Build release APK (split per ABI)
flutter build apk --release --split-per-abi
```

## Local Release Signing (Never Commit Keys!)

1. Generate a local keystore outside the repo (or in a gitignored path):
   ```bash
   keytool -genkey -v -keystore studyhelper-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias studyhelper
   ```
2. Create `android/key.properties` (already in `.gitignore`):
   ```properties
   storePassword=YOUR_STORE_PASSWORD
   keyPassword=YOUR_KEY_PASSWORD
   keyAlias=studyhelper
   storeFile=../../studyhelper-release.jks
   ```
3. Build signed release APKs with `flutter build apk --release --split-per-abi`.

## Installing via ADB

```bash
adb devices
adb install -r build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
adb shell am start -n dev.studyhelper.studyhelper/.MainActivity
```

## Commit Style

Use [Conventional Commits](https://www.conventionalcommits.org/):
- `feat: add cooldown slider screen`
- `fix: handle UsageEvents midnight rollover`
- `docs: document Xiaomi MIUI autostart steps`

## Adding OEM Settings Guard Matchers

StudyHelper's Settings Guard loads `assets/guard_matchers.json` to detect StudyHelper-specific App Info, Accessibility detail, Device Admin, and Uninstall pages across OEM skins (AOSP, Samsung One UI, Xiaomi MIUI/HyperOS, Oppo/Realme ColorOS, Vivo, OnePlus) and locales (`en`, `ta`).

To add support for a new device or language:
1. Add package names, class substrings, and localized title/action keywords in `assets/guard_matchers.json`.
2. Add a unit test in `android/app/src/test/kotlin/dev/studyhelper/studyhelper/protection/SettingsGuardTest.kt` verifying both that your device's StudyHelper page matches **and** that general Settings / other apps do not match.
