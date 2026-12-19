# StudyHelper verification map

This directory is the maintained source for verifying user-facing behavior in StudyHelper. Read this index before driving the app, then follow the matching feature file.

## Baseline preconditions

- Run `.\.agents\skills\verify-studyhelper\scripts\verify_studyhelper.ps1 -Action doctor` first.
- If an ADB device is attached, install `app-arm64-v8a-offline-release.apk`, grant `POST_NOTIFICATIONS`, `GET_USAGE_STATS`, `SYSTEM_ALERT_WINDOW`, battery whitelist, and enable `StudyHelperAccessibilityService`, then launch `.MainActivity`.
- If no ADB device is attached, run `-Action standin -RunId <id>` and record clearly in your report which on-device steps remain unverified until a phone is connected.
- Save all screenshots, UI dumps, and logs under `verification-artifacts/<RunId>/`. Never delete `verification-artifacts/` during cleanup.

## Driving conventions

- Prefer `uiautomator dump` bounds and `Semantics` labels (`Home`, `Stats`, `Groups`, `Settings`) over hardcoded pixel coordinates.
- Capture both the action and the resulting state (and a second view/relaunch check for persisted mutations).

## Feature entry contract

Each feature file has an H1 title, a one-paragraph summary, and four H2 sections: `Sub-features`, `How to get to it (user POV)`, `Driving it with verify-studyhelper`, and `Gotchas`.

## Features

- [Home check-in & App Monitoring](./home-checkin.md) covers daily goal selection, monitored apps, and quick feature cards.
- [Focus & Anti-Doom Scrolling](./focus-and-cooldown.md) covers time/reel cooldowns and Block All Apps Now sessions.
- [Internet Blocker (Local VPN)](./internet-blocker.md) covers per-app offline blocking, filters, and IPv4/IPv6 proof.
- [Restriction Groups](./restriction-groups.md) covers the 3-step group wizard, Week Map, toggle, and deletion.
- [Settings, Tamil L10n, Theme & Protection](./settings-l10n-theme.md) covers theme/language switching, Invincible Window, 30-Day Protection, and Changelog.
