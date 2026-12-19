# Settings, Tamil L10n, Theme & Protection

Settings controls theme mode, instant English/Tamil localization, 12-hour Invincible Window, 30-Day Protection, local backup, and the tag-free Changelog.

## Sub-features

- `settings-theme` switches between `System`, `Light`, and `Dark` (warm study photo backdrop + translucent cards).
- `settings-l10n` switches between `System default`, `English`, and `தமிழ் (Tamil)` across Flutter and native overlays.
- `settings-changelog` opens `/changelog` showing release notes without scope/ref pill tags.

## How to get to it (user POV)

- Tap the `Settings` tab in `PillNav` (or the tune icon on `Home`).

## Driving it with verify-studyhelper

Preconditions:

- App is running on `.MainActivity`.

- **Switch to Tamil.** Open `Settings` -> `Language` -> `தமிழ் (Tamil)`. Verify `PillNav` labels, `Settings` rows, and `Home` cards update immediately to Tamil with zero clipping.
- **Switch Dark/Light.** Tap `Dark` and `Light` in `Appearance` and confirm theme persistence across tab switches.
- **Open Changelog.** Tap `What's New & Changelog` and confirm release cards display localized titles/items with no scope/ref pill tags.
- **Proof.** Capture `screencap` of `Settings` in Tamil and `Changelog` in `verification-artifacts/<id>/`.

## Gotchas

- Do not enable 30-Day Protection on a personal phone during automated verification unless you intend to keep the 30-day cooling-off lock active.
