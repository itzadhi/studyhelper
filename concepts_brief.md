# Dark Obsidian Slate-Mist Backdrop, Focus Score & AVG Delta Bars

* **Author:** Adhi
* **Date:** 2026-12-18

## Overview

Evaluates adapting the attached Opal-inspired dark UI aesthetic and progress metrics into StudyHelper:
1. Replacing the white-orb `_DarkGlassBackdrop` with a deep obsidian (`#07090B`) canvas and soft top-center slate-mist radial spotlight (`#242B33` -> `#07090B`).
2. Adding a Focus Score semi-circle arc gauge (`0–100`), 3 frosted-glass metric pill rings, and a plain-language explainer on `StatsTab`.
3. Adding `Screen Time` vs. 7-day AVG and `Distracting Apps` comparison bars with directional delta indicators.

## Analysis

### 1. Deep Obsidian + Slate-Mist Radial Spotlight (vs. White Orbs & GPU Blur)
* **Issue with current backdrop:** `_DarkGlassBackdrop` in `lib/app/app.dart` paints `#000000` with 3 white radial orbs under a full-screen `BackdropFilter(sigmaX: 34, sigmaY: 34)`, which reads as blotchy white circles rather than the smooth obsidian spotlight in the reference.
* **Resolved design:**
  * Replace the white orbs and redundant full-screen `BackdropFilter` with a `RepaintBoundary`-isolated obsidian `#07090B` base + a soft top-center `RadialGradient` slate-mist spotlight (`#242B33` -> `#12161B` -> `#07090B`) with dithering enabled (prevents 8-bit OLED gradient banding).
  * Set `AppColors.dark.bgCanvas` to `#07090B` and keep `AppBarTheme.backgroundColor` `Colors.transparent` in dark mode so headers blend seamlessly.
  * Keep cards opaque (`#14141A` / `#101318`) with a crisp `1px` top-lit border, and **do not** put 3 separate `BackdropFilter` widgets inside `StatsTab`'s `CustomScrollView` (per-pill `BackdropFilter` over a smooth static gradient wastes GPU fill-rate for negligible visual difference; emulate frosted glass with a translucent two-zone bezel + feathered dark core scrim, and keep `BackdropFilter` strictly on `PillNav`).

### 2. Honest Focus Score & 3 Frosted Pill Rings (No Fake Sleep Tracking)
* **Critical Goldfish objections:**
  1. **No fake "Sleep" metric:** StudyHelper has no sleep or wearable sensors. Labeling a ring "Sleep" would mislead users. Instead, name the 3 pillars honestly after observed signals: **Overnight** (`OvernightConfig.nightStreak` + overnight lock status), **Focus** (active/completed Focus Session & Anti-Doom adherence), and **Detox** (monitored/distracting app restraint from `UsageStatsSnapshot.appUsages` filtered by `isMonitored`).
  2. **Cold-start & empty states:** On Day 1 or when `hasUsageAccess == false`, show an explicit "Building baseline" / permission prompt rather than a misleading `0` or `100`.
  3. **Tamil (`ta`) & accessibility:** Allow multi-line/intrinsic pill heights (no fixed widths that clip Tamil vowel signs), set `letterSpacing: 0` for Tamil, add TalkBack `Semantics` labels, and pair every ring/delta with icons + text (`▲`/`▼`) rather than color alone.

### 3. Screen Time & Distracting Apps Comparison Bars (Zero New Native Polling Overhead)
* **Critical Goldfish findings:**
  * `UsageStatsSnapshot.weeklyPoints` (`List<DailyUsagePoint>`) already provides 7-day total screen time (`totalMinutes`), so **Screen Time vs. completed 6-day/7-day AVG** can be computed in pure Dart with zero Pigeon/Kotlin changes and zero extra 15-second polling load.
  * `UsageStatsSnapshot` does **not** currently store a 7-day history of `isMonitored`-only minutes (`appUsages` is today-only). Rather than fabricating a 7-day distracting-app average or adding heavy 7-day `UsageEvents` queries to the 15s refresh tick, show **Distracting Apps Share Today** (`monitoredMinutes / totalMinutes`) directly from `snapshot.appUsages` (with a clear bar + percentage), and optionally add cached 7-day monitored history in Kotlin/Room later if needed.
  * Extract all new `StatsTab` widgets into `lib/features/stats/presentation/widgets/` and localize all labels in `app_en.arb` + `app_ta.arb`.

## Goals vs. Non-Goals

* **In-Scope Goals:**
  * Obsidian `#07090B` + dithered slate-mist `#242B33` top spotlight dark backdrop (`RepaintBoundary`-isolated, zero full-screen `BackdropFilter` waste).
  * Frosted-look pill rings (`Overnight`, `Focus`, `Detox`) using two-zone bezel + dark core scrim (no scrolling `BackdropFilter` jank) + honest `0–100` Focus Score arc gauge + explainer card on `StatsTab`.
  * `Screen Time vs. 7d AVG` (pure Dart from `weeklyPoints`) and `Distracting Apps Today` (pure Dart from `appUsages`) comparison bars with `▲`/`▼` indicators and full English + Tamil l10n.
  * Reconciling `docs/DESIGN.md` with the obsidian palette and 4-tab `PillNav`.
* **Out-of-Scope Non-Goals:**
  * Labeling any metric "Sleep" or inferring biological sleep from screen-off time.
  * Adding heavy 7-day per-package `UsageEvents` queries onto `StatsTab`'s 15-second auto-refresh tick.
  * Running 3 live `BackdropFilter` layers inside a `CustomScrollView`.

## Alternatives Weighed

* **3 live `BackdropFilter` pills inside `StatsTab`:** Rejected. Forces 3 offscreen GPU blur passes per scroll frame over a smooth radial gradient that already looks identical with a two-zone translucent bezel + inner scrim.
* **Extending `UsageStatsSnapshot` in Pigeon with 7-day monitored-app history now:** Deferred. Requires Room schema/aggregator changes and increases 15s polling cost; today's monitored-app share (`appUsages`) and 7-day total AVG (`weeklyPoints`) are already available in Dart with zero IPC overhead.

## Key Decisions & Staging for Next Steps

1. Switch `_DarkGlassBackdrop` and `AppColors.dark.bgCanvas` to `#07090B` with a dithered `#242B33` top-center radial spotlight (removing white orbs and redundant full-screen blur).
2. Extract `FocusScoreCard` (semi-circle `0–100` arc + 3 frosted-look `Overnight` / `Focus` / `Detox` pill rings + explainer) and `UsageComparisonCard` (`Screen Time` vs. AVG + `Distracting Apps` share) into `lib/features/stats/presentation/widgets/` with full `app_en.arb` + `app_ta.arb` localization.
3. Update `docs/DESIGN.md` to match the obsidian spotlight palette and 4-tab `PillNav`.
