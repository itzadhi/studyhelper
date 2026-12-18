# Translating StudyHelper (`TRANSLATING.md`)

StudyHelper supports **English (`en`)** and **Tamil (`ta`)**, with localization infrastructure designed so contributors can add any language without touching Kotlin or Dart UI logic.

## 1. Where Strings Live
- **Flutter UI (ARB / `gen_l10n`):** `lib/l10n/app_en.arb` (template) and `lib/l10n/app_<lang>.arb`.
- **Android Native Engine (Overlays, Notifications, Accessibility/Admin labels):** `android/app/src/main/res/values/strings.xml` and `android/app/src/main/res/values-<lang>/strings.xml`.
- **Android 13+ System Language Picker:** `android/app/src/main/res/xml/locales_config.xml`.
- **Tamil Font Fallback:** `assets/fonts/NotoSansTamil.ttf` (SIL Open Font License 1.1) is bundled offline so Tamil conjuncts render cleanly on all devices.

## 2. Adding a New Language
1. Copy `lib/l10n/app_en.arb` to `lib/l10n/app_<code>.arb` and translate all keys (keep ICU `{placeholders}` intact).
2. Copy `android/app/src/main/res/values/strings.xml` to `android/app/src/main/res/values-<code>/strings.xml`.
3. Add `<locale android:name="<code>" />` to `android/app/src/main/res/xml/locales_config.xml`.
4. Run `flutter gen-l10n` and `dart run scripts/check_l10n.dart` to verify zero missing keys.

## 3. Contributor Workflow (Offline App Guarantee)
Contributors may collaborate via PRs or an external hosted Weblate instance for translation review, **but StudyHelper itself remains 100% offline** — no translation SDK or network call is ever bundled into the app.
