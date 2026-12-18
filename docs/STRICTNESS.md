# One-Way Strictness & Config Policy (`STRICTNESS.md`)

Once **Invincible Mode** is locked in, configuration follows a **one-way ratchet** enforced in Kotlin (`StrictnessPolicy.kt` + `ConfigGate` in `StudyHelperHostApiImpl.kt`).

## Strictness Ordering Per Field

| Field | `TIGHTEN` (Allowed inside Invincible Window) | `LOOSEN` (Rejected directly) |
|---|---|---|
| `dailyTimerMinutes` (app / group) | `0` (unlimited) -> `> 0`, or lower positive value | `> 0` -> `0`, or higher positive value |
| `launchLimit` (per-app opens/day) | `0` (unlimited) -> `> 0`, or lower positive value | `> 0` -> `0`, or higher positive value |
| `activePeriod` (allowed hours) | None -> range, or subset of previous allowed minutes | Range -> None, or any minute added outside previous allowed set |
| `blockedSchedule` (groups / overnight) | Off -> On, or superset of blocked minutes & days | On -> Off, or any blocked minute/day removed |
| `internetBlocked` / `nsfwBlockEnabled` | `false` -> `true` | `true` -> `false` |
| `monitoredPackages` / group members | Superset (adding apps) | Removing any app |
| `groupId` (per-app group membership) | `null` -> group ID (joining) | Leaving or switching away |
| `antiDoomConfig` | Enabling, lowering `usageMinutes` / `maxReels`, raising `blockMinutes` | Disabling, raising limits, lowering cooldown |
| `invincibleWindow` start time | Scheduled via 24h pending delay inside window | Immediate change or outside window |

## Non-Restriction Preferences (Always Editable)
These preferences never weaken what is blocked and remain editable anytime:
- Theme mode (`System` / `Light` / `Dark`)
- Language (`en` / `ta`)
- Per-app `reminderStyle` (`Toast` / `Notification` / `Off`)
- Invisible Window (`FLAG_SECURE` / Exclude from Recents)

## Two Controlled Exits
1. **Session Undo:** Changes made during the **current** open 10-minute Invincible Window can be undone while that same window remains open. When the window closes, they become permanent.
2. **Delayed Removal (`ALLOW_DELAYED_REMOVAL = true`):** Inside an open window, the user can file a 30-day removal request (e.g. remove a rule/group or reset all rules). It matures after 30 days on the `TrustedClock` and executes at the next Invincible Window after maturity. Cancelling a removal request is allowed anytime (it only tightens).
