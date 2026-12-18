# Dark Background Glassmorphism, Tag-Free Changelog & GitHub APK Distribution

* **Author:** Adhi
* **Date:** 2026-12-18

## Overview

This brief covers three connected refinements for StudyHelper:
1. Moving dark-theme frosted/ambient visual depth from individual cards to the app background while keeping cards opaque and high-contrast.
2. Removing inline developer `scope` and `ref` pill tags from the in-app Changelog and What's New views.
3. Clarifying and tightening APK distribution on GitHub without misusing GitHub Packages (`ghcr.io` / Maven), which does not serve Android `.apk` files for direct phone installation.

## Analysis

### 1. Dark-Theme Background Depth vs. GPU Cost & Route Transitions
* **Contradiction identified:** Using a live full-screen `BackdropFilter` behind transparent `Scaffold`s forces the GPU to allocate an offscreen `saveLayer` and run a Gaussian blur pass every frame during scrolling and `GoRouter` route transitions (`_smoothPage` in `lib/app/router.dart`). Worse, when cards are opaque, that live blur is only visible in the narrow 16–20dp gutters between cards, while transparent `Scaffold`s cause visual ghosting when incoming and outgoing pages overlap mid-transition.
* **Resolved design:**
  * **App background:** Render a static, `RepaintBoundary`-isolated dark ambient backdrop (`#000000` OLED base with 2–3 soft `RadialGradient` glows / pre-blurred `MaskFilter.blur` orbs) inside `MaterialApp.router`'s `builder` (`lib/app/app.dart`) or a shared dark shell, rather than running a live per-frame `BackdropFilter` across the entire viewport. Keep `GoRouter` route transitions opaque or isolate the backdrop beneath a single `Navigator` background so pages never bleed through each other mid-fade.
  * **Cards:** Strip `BackdropFilter` from `GlassContainer` (`lib/shared/widgets/glass_container.dart`) and revert `BlockCard`, `StreakCard`, `StatCard`, `ChartCard`, and `RestrictionGroupsScreen` cards to opaque dark surfaces (`AppColors.dark` `#14141A` and deep tinted `#1F1933` / `#112330` / `#2C171E` / `#181D36`) with a crisp `1dp` directional border. This preserves WCAG AA contrast (`test/theme_contrast_test.dart`) and 120fps scrolling.
  * **Floating chrome:** Keep `BackdropFilter` only on `PillNav` (`lib/shared/widgets/pill_nav.dart`), where scrolling content actually passes underneath.
  * **Documentation sync:** Update `docs/DESIGN.md` to reflect `AppColors.dark`, the 4-tab `PillNav`, and the background/card/floating-chrome split.

### 2. Tag-Free Changelog & What's New UI
* **Issue:** `ChangelogScreen` (`lib/features/changelog/presentation/changelog_screen.dart`) renders `item.scope` using `TimerChip` (a widget meant for countdowns), and `WhatsNewSheet` (`lib/features/changelog/presentation/whats_new_sheet.dart`) renders both `TimerChip` for `scope` and `ActionChip` for `refs`. These developer-centric tags add visual clutter and expose external commit/issue links inside the offline build.
* **Resolved design:** Remove the `scope` (`TimerChip`) and `refs` (`ActionChip`) rendering blocks from `ChangelogScreen` and `WhatsNewSheet`, while keeping category section headers (`Added`, `Changed`, `Fixed`, `Security`, etc. with `CategoryDoodleIcon`) and the version/date header for supportability. Keep `scope` and `refs` as optional non-rendered fields in `ChangelogItem` and `assets/changelog.json` so `scripts/generate_changelog.py` and `schemaVersion: 1` stay backward-compatible, and keep `v*.*.*` git tag triggers in `.github/workflows/release.yml`.

### 3. APK Distribution: GitHub Releases & Actions Artifacts vs. GitHub Packages
* **Core finding:** GitHub Packages only hosts language/container registries (Maven, npm, Docker/`ghcr.io`, NuGet). Wrapping an `.apk` inside an OCI container image on `ghcr.io` or a Maven `.aar`/`.jar` package breaks direct Android browser downloads, requires registry client tooling or authentication, and is incompatible with StudyHelper's in-app GitHub release link (`ChangelogScreen`) and Obtainium.
* **Resolved design:**
  * **End-user downloads:** Use **GitHub Releases** (`.github/workflows/release.yml` via `softprops/action-gh-release@v2`) as the sole canonical APK download channel, with clear human-readable filenames (`StudyHelper-offline-arm64.apk`, `StudyHelper-github-arm64.apk`, or all split ABIs consistently verified) and direct `/releases/latest/download/` links in `README.md`.
  * **CI test builds:** Use **GitHub Actions Artifacts** (`.github/workflows/ci.yml` via `actions/upload-artifact@v4`) with `retention-days: 7` (or `14`) so ephemeral CI builds do not exhaust storage quota.
  * **GitHub Packages:** Explicitly excluded for APK distribution.

## Goals vs. Non-Goals

* **In-Scope Goals:**
  * Static ambient-glow dark background behind routes with zero route-transition ghosting and zero full-screen `BackdropFilter` overdraw.
  * Opaque, high-contrast dark-theme cards (removing `BackdropFilter` from `GlassContainer` / cards while keeping `BackdropFilter` on `PillNav`).
  * Tag-free `ChangelogScreen` and `WhatsNewSheet` (no `scope` or `refs` pill chips), preserving category sections and `assets/changelog.json` schema compatibility.
  * Consistent ABI/flavor APK publishing in `.github/workflows/release.yml`, `retention-days` on `.github/workflows/ci.yml` artifacts, and a clear Download section in `README.md` + `docs/RELEASING.md`.
* **Out-of-Scope Non-Goals:**
  * Android OS `windowBlurBehind` / translucent window over the system wallpaper (OEM-inconsistent and breaks contrast guarantees).
  * Publishing APKs to GitHub Packages (`ghcr.io` OCI/ORAS or Maven).
  * Removing `v*.*.*` git tag triggers from `.github/workflows/release.yml` or breaking `assets/changelog.json` `schemaVersion: 1`.

## Alternatives Weighed

* **Live full-viewport `BackdropFilter` behind transparent `Scaffold`s:** Rejected. Causes a permanent full-screen `saveLayer` GPU pass, hurts scroll/transition frame rates, and produces visual ghosting during `GoRouter` fade/slide transitions while cards are opaque.
* **Publishing APKs to GitHub Packages (`ghcr.io` via ORAS):** Rejected. Android browsers and Obtainium cannot install `.apk` files directly from an OCI manifest, and GitHub Packages adds auth/tooling friction with zero user benefit over GitHub Releases.
* **Stripping `scope`/`refs` from `assets/changelog.json` and `scripts/generate_changelog.py`:** Rejected. Keeping them as optional non-rendered metadata avoids breaking `schemaVersion: 1` and existing release tooling.

## Key Decisions & Staging for Next Steps

1. Replace per-card `BackdropFilter` in `GlassContainer` with opaque dark surfaces + subtle directional border, and add a `RepaintBoundary`-isolated radial-glow dark backdrop at the app shell level (retaining `BackdropFilter` only on `PillNav`).
2. Remove `scope` (`TimerChip`) and `refs` (`ActionChip`) rendering from `ChangelogScreen` and `WhatsNewSheet` while keeping `assets/changelog.json` schema unchanged.
3. Keep APK distribution on **GitHub Releases** (tagged releases) and **GitHub Actions Artifacts** (CI runs with `retention-days`), skip GitHub Packages (`ghcr.io`), and align `README.md`, `CONTRIBUTING.md`, `docs/DESIGN.md`, and `docs/RELEASING.md`.
