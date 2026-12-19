# Focus & Anti-Doom Scrolling

Cooldown limits consecutive usage (by minutes or Reels/Shorts count) before triggering a native block overlay; Focus Session ("Block All Apps Now") blocks all non-whitelisted apps for a chosen duration.

## Sub-features

- `cooldown-time` sets usage and block durations and activates Anti-Doom Scrolling.
- `cooldown-reels` switches to reel-count mode and activates the Dynamic Island counter.
- `focus-session` starts a timed Block All Apps Now session (with optional lock-in).

## How to get to it (user POV)

- Tap `Set Anti-Doom Scrolling` or `Block All Apps Now` on `Home`.
- Or open `Settings` -> `Anti-Doom Scrolling`.

## Driving it with verify-studyhelper

Preconditions:

- `SYSTEM_ALERT_WINDOW`, `GET_USAGE_STATS`, and `StudyHelperAccessibilityService` are granted.

- **Activate Anti-Doom.** Open `/cooldown`, adjust the slider, and tap `Activate`. Return to `Home`; the `Set Anti-Doom Scrolling` chip shows `<N>m -> <M>m`.
- **Start Focus Session.** Open `/focus`, choose a duration, and tap `Start Focus Session`. Launch a non-whitelisted app; `BlockOverlayManager` displays the native block overlay.
- **Proof.** Run `verify_studyhelper.ps1 -Action screencap -RunId <id> -StepName block-overlay` while the native overlay is visible.

## Gotchas

- Dialer, Messages, Maps, and Emergency apps remain whitelisted during Focus Sessions.
- Reel counting activates strictly inside Shorts/Reels views; normal feeds do not trigger the Dynamic Island.
