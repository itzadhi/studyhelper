# StudyHelper Fix Pack & Dark-Theme Polish

* **Author:** Adhi
* **Date:** 2026-12-18

## Overview
StudyHelper's core blocking, Invincible Window gating, dark-theme contrast, and GitHub CI workflows had logic and integration gaps across Kotlin and Flutter. This brief records the multi-lens review findings and fixes for: (1) opt-in Invincible Window + one-way policy alignment, (2) per-app/group usage limits + automatic local Blackhole VPN enforcement, (3) pure OLED dark theme + borderless mascot integration without a radial glow halo, and (4) GitHub Actions CI & Release workflow parity.

## Analysis
1. **Invincible Window & One-Way Policy Gaps:**
   - `StrictnessPolicy.VpnGroupRule.toFull()` hardcoded `dailyLimitMinutes = 0`, `daysMask = 0b1111111`, and `cutInternet = true`, skipping one-way checks on group limits/days/internet toggles.
   - `RestrictionGroupsScreen` (`onToggle`) omitted `dailyLimitMinutes`, `daysMask`, and `cutInternet` when toggling a group, resetting group settings and triggering false `LOOSEN` rejections.
   - `AppRestrictionsScreen._joinGroup` blocked leaving a group even when Invincible Mode was OFF.
   - `StudyHelperHostApiImpl.undoSessionChange` restored `PerAppRule` without removing `internetBlocked` from `vpn_rules.blockedPackages` or syncing `EngineForegroundService`.
   - `openVpnEditWindow` (`VpnChangePolicy`) overlapped with `InvincibleWindowStateMachine`.
2. **Per-App Limit + VPN Enforcement Gaps:**
   - `BlackholeVpnService.computeCurrentBlockedSet` read only SQLite `used_ms`, diverging from `UsageLimitEngine` (`max(sqlite, UsageEvents) + liveDelta`).
   - `EngineDatabaseHelper` defaulted `blockOnUsageLimit` to `false`, and `EngineForegroundService.sync` omitted `vpnActive` and active per-app rules when deciding whether to keep the foreground engine alive.
   - `AppRestrictionsScreen` and `RestrictionGroupsScreen` did not prompt for VPN consent (`requestVpnConsent`) when enabling internet blocks without consent.
3. **Dark Mode Purity & Mascot Glow:**
   - `MascotHeader` rendered a 148dp circular `RadialGradient` behind the dragon in dark mode, creating a detached halo over the header gradient.
   - `AppColors.dark` (`#0D0D0F` / `#1B1B1E`) and `docs/DESIGN.md` needed pure OLED neutral alignment (`#000000` canvas, `#121215` surface, `#1C1C22` alt) and cleaner header tinting.
4. **GitHub CI & Release Failures:**
   - `.github/workflows/ci.yml` ran `flutter build apk --release --split-per-abi` without `--flavor offline` and `./gradlew testDebugUnitTest` instead of flavor-qualified `testOfflineDebugUnitTest testGithubDebugUnitTest`.
   - `restriction_groups_screen.dart` had an unused `_fmtMin` method (`unused_element`) and unformatted Dart files failed `dart format --output=none --set-exit-if-changed`.
   - `.github/workflows/release.yml` lacked `actions/setup-java@v4` and used swapped APK names (`app-offline-arm64-v8a-release.apk` instead of `app-arm64-v8a-offline-release.apk`).

## Goals vs. Non-Goals
* **In-Scope Goals:**
  - Single opt-in Invincible Window gate (OFF = free editing/loosening; ON = read-only outside window, one-way tightening inside window).
  - Unified `UsageLimitEngine` + `BlackholeVpnService` usage calculation, `blockOnUsageLimit` enabled by default for per-app/group limits, and VPN consent prompt from Restrictions/Groups.
  - Pure `#000000` OLED dark canvas, `#121215` surfaces, and zero radial glow halo in `MascotHeader`.
  - All `.github/workflows/ci.yml` and `release.yml` checks passing locally and in GitHub Actions.
* **Out-of-Scope Non-Goals:**
  - Adding `INTERNET` permission to the `offline` build.
  - Defending against `adb`, root, safe mode, or factory reset (`docs/THREAT_MODEL.md`).

## Alternatives Weighed
* **Per-App Limit -> VPN Block:** Keep behind `blockOnUsageLimit = false` vs. default `true` and prompt VPN consent on save. Chosen: default `true` and prompt consent on save so per-app internet blocking works out-of-the-box.
* **Dark Mode Canvas:** `#08080A` near-black vs. `#000000` pure OLED black with `#121215` surfaces. Chosen: `#000000` canvas + `#121215` surface for clean contrast once the mascot halo is removed.
* **Edit Window Gate:** Keep both `VpnChangePolicy` and `InvincibleWindowStateMachine` vs. deprecate `openVpnEditWindow` in favor of `InvincibleWindowStateMachine`. Chosen: single `InvincibleWindowStateMachine` gate.

## Key Decisions & Staging for Next Steps
* Fix `StrictnessPolicy.toFull()`, `undoSessionChange`, `EngineForegroundService.sync`, `BlackholeVpnService` usage reconciliation, `AppRestrictionsScreen`, `RestrictionGroupsScreen`, `MascotHeader`, `AppColors.dark`, `ci.yml`, and `release.yml` immediately.
