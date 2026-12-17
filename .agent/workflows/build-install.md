---
description: Build release APK and install/verify on a connected Android device via ADB
---
1. Run static checks and tests:
   ```powershell
   dart format --output=none --set-exit-if-changed .
   flutter analyze
   flutter test
   ```
2. Verify no `INTERNET` permission exists in `android/`:
   ```powershell
   Select-String -Path android\app\src\main\AndroidManifest.xml -Pattern "INTERNET"
   ```
3. Build release APK (split per ABI):
   ```powershell
   flutter build apk --release --split-per-abi
   ```
4. Check connected device and install:
   ```powershell
   adb devices
   adb install -r build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
   adb shell am start -n dev.studyhelper.studyhelper/.MainActivity
   ```
5. Monitor native engine logs:
   ```powershell
   adb logcat -s StudyHelper:* StudyHelperEngine:*
   ```
