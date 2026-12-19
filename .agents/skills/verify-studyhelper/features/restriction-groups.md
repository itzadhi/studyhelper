# Restriction Groups

Restriction Groups let the user bundle apps under a shared daily limit, day-of-week schedule, and optional local VPN internet cut via a 3-step wizard.

## Sub-features

- `group-wizard` creates a group across Preset & Name, Select Apps, and Rules & Schedule (12-hour AM/PM pickers, `Mon`–`Sun` chips).
- `group-week-map` renders active groups per full weekday (`Monday`–`Sunday`).
- `group-toggle-delete` enables/pauses or deletes a group when editable.

## How to get to it (user POV)

- Tap the `Groups` tab in `PillNav`.
- Or open `Internet Blocker` -> `Restriction Groups`.

## Driving it with verify-studyhelper

Preconditions:

- Invincible Window is either disabled or currently open.

- **Create group.** Tap `Create Group`, enter a name (or pick a preset), tap `Next`, select at least one app, tap `Next`, enable schedule/internet cut, and tap `Save Group`.
- **Verify Week Map & card.** Confirm the new group card renders with full weekday bars in `Week Map` and shows `Cuts internet` only if enabled.
- **Toggle & delete.** Toggle the group switch off/on, then tap the delete icon to clean up the test group.
- **Proof.** Capture `screencap` of the created group card and `Week Map` in `verification-artifacts/<id>/`.

## Gotchas

- When one-way Invincible Mode is locked in and the 10-minute window is closed, mutating controls show a lock banner and reject edits.
