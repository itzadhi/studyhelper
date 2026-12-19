# Home check-in & App Monitoring

Home lets the user set a daily goal, add/remove monitored apps, and jump into Anti-Doom Scrolling, Block All Apps Now, Overnight Block, NSFW Blocker, and Internet Block.

## Sub-features

- `home-goal` picks or enters a daily goal and marks it done/undone.
- `home-monitoring` opens the App Picker and updates the monitored app icons row.
- `home-cards` navigates to Cooldown, Focus Session, Overnight, NSFW, and Internet Blocker.

## How to get to it (user POV)

- Launch StudyHelper (opens on the `Home` tab of `PillNav`).
- Tap the `Home` icon in `PillNav` from any other tab.

## Driving it with verify-studyhelper

Preconditions:

- `verify_studyhelper.ps1 -Action doctor` reports `offline_manifest_clean=True` and `.MainActivity` focused.

- **Pick daily goal.** Tap `Choose a goal` (`GoalBar`), select a preset or enter custom text, and tap `Save Goal`. The `GoalBar` text updates to the chosen goal.
- **Add monitored app.** Tap `+` next to `App Monitoring` to open `/apps`, toggle an app, and return. The app's icon badge appears in the `App Monitoring` row.
- **Proof.** Run `verify_studyhelper.ps1 -Action screencap -RunId <id> -StepName home-after`. Screenshot shows the updated `GoalBar` and monitored app badge.

## Gotchas

- If `POST_NOTIFICATIONS` or `GET_USAGE_STATS` is not granted, cards work but live usage stats will prompt for permission.
- On cold start in dark mode, wait ~500ms for `dark_bg.jpg` decode before taking the baseline screenshot.
