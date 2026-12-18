# CI Offline Privacy Check, Full Tamil Localization & Dark Glass Background

* **Author:** Adhi
* **Date:** 2026-12-18

## Overview

This brief covers three fixes surfaced after the previous release:
1. **CI `offline-privacy-check` false positive:** `.github/workflows/ci.yml` grepped all of `android/app/src/main/` and failed on a Kotlin docstring comment in `BlackholeVpnService.kt` mentioning `android.permission.INTERNET`.
2. **Incomplete Tamil (`ta`) UI:** `AppLocalizations` (`app_en.arb` / `app_ta.arb`) was wired into `MaterialApp`, but screens still used a parallel `AppStrings` class or hardcoded English strings.
3. **Dark-theme glass background visibility:** `_DarkGlassBackdrop` in `lib/app/app.dart` was too dim (`#000000` + `0.32` black scrim) and `AppBarTheme.backgroundColor` painted an opaque `#000000` bar over it.

## Analysis

### 1. CI Offline Privacy Check & VPN Wording
* **Root cause:** `grep -rn "android.permission.INTERNET" android/app/src/main/` scans comments in Kotlin files (`BlackholeVpnService.kt:43`) rather than manifest XML declarations, while missing any `INTERNET` permission merged from transitive Gradle dependencies.
* **Resolved design:**
  * Scope `offline-privacy-check` in `.github/workflows/ci.yml` to `AndroidManifest.xml` files under `android/app/src/main/` (and `android/app/src/offline/` if present), with clear error output explaining why `offline` builds must never declare `INTERNET`.
  * Add a post-build `aapt dump permissions` check inside `flutter-ci` right after `flutter build apk --release --flavor offline --split-per-abi` (matching `release.yml`) to verify the final compiled `offline` APKs declare zero `INTERNET` permission.
  * Clarify `BlackholeVpnService.kt` comments that the local-only `VpnService` loopback blocks internet for chosen apps without opening sockets or requiring network permission in the `offline` flavor.

### 2. Full Tamil (`ta`) Localization via `AppLocalizations`
* **Root cause:** `lib/core/l10n/app_strings.dart` (`AppStrings`) and hardcoded literals in screens (`HomeScreen`, `StatsTab`, `SettingsTab`, `PillNav`, `CooldownScreen`, `FocusSessionScreen`, `OvernightScreen`, `ProtectionScreen`, `OnboardingScreen`, `RestrictionGroupsScreen`, `InternetBlockerScreen`, `ChangelogScreen`, etc.) bypassed `AppLocalizations`.
* **Resolved design:**
  * Add a concise `BuildContext.l10n` getter (`AppLocalizations.of(this)`) and retire `AppStrings` string getters (keeping only `localeProvider` / `LocaleController`).
  * Expand `lib/l10n/app_en.arb` and `lib/l10n/app_ta.arb` with complete English and Tamil strings across navigation, Home, Stats, Groups, Cooldown, Focus Session, Overnight, Protection, Onboarding, Internet Blocker, NSFW Blocker, and Settings.
  * Ensure widget tests use `AppLocalizations.localizationsDelegates` and `supportedLocales` so `Locale('ta')` renders cleanly without `RenderFlex` overflows.

### 3. Visible Dark Glass Background + Opaque Cards
* **Root cause:** `_DarkGlassBackdrop` used low-alpha orbs behind a `0.32` black scrim on `#000000`, making the frosted glass layer nearly invisible, and `AppBarTheme.backgroundColor` in `lib/core/theme/app_theme.dart` used opaque `colors.bgCanvas`.
* **Resolved design:**
  * Set `AppBarTheme.backgroundColor` to `Colors.transparent` in dark mode so `AppBar`s blend seamlessly with `_DarkGlassBackdrop`.
  * Upgrade `_DarkGlassBackdrop` (`RepaintBoundary`-isolated) with a deep slate-indigo `#05050A` base, multi-tone soft ambient radial glows, a frosted `BackdropFilter(sigmaX: 32, sigmaY: 32)`, and a subtle translucent glass sheen gradient (`0x18FFFFFF` -> `0x05FFFFFF`) so the background reads unmistakably as dark frosted glass while cards (`GlassContainer`, `BlockCard`, `StreakCard`, `StatCard`, `ChartCard`) remain crisp and opaque.

## Goals vs. Non-Goals

* **In-Scope Goals:**
  * Manifest-scoped `offline-privacy-check` + post-build `aapt dump permissions` check in `.github/workflows/ci.yml`.
  * Single `AppLocalizations` (`context.l10n`) localization source across primary Flutter screens and shared widgets, with full Tamil (`ta`) translations.
  * Visible frosted dark-glass background (`_DarkGlassBackdrop`) with transparent `AppBar`s and opaque cards in dark mode.
* **Out-of-Scope Non-Goals:**
  * Pointer/touch-reactive animated background shaders (avoided for battery efficiency per `docs/PRINCIPLES.md`).
  * Removing `INTERNET` from the opt-in `github` flavor (`android/app/src/github/AndroidManifest.xml`), which only powers the opt-in GitHub release check.

## Key Decisions & Staging for Next Steps

1. Fix `.github/workflows/ci.yml` (`offline-privacy-check` + `aapt` verification) and `BlackholeVpnService.kt` wording.
2. Expand `app_en.arb` / `app_ta.arb`, retire `AppStrings` getters, and wire `context.l10n` across all primary screens and shared widgets.
3. Enhance `_DarkGlassBackdrop` + transparent dark `AppBarTheme` and update `docs/DESIGN.md`.
