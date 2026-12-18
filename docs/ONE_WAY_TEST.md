# One-Way Policy & Restrictions Device Test Checklist (`ONE_WAY_TEST.md`)

1. **Lock In Invincible Mode:**
   - Open Settings -> Invincible Window, pick a time, type `LOCK IN`.
   - Confirm `WindowChip` appears in Home, Groups, Per-App Restrictions, and Settings headers.
2. **Outside the Window (Read-Only):**
   - Outside the 10-minute window, verify all config screens show the lock banner and `"Unlocks HH:MM"` badges, and mutations return `LOCKED_UNTIL`.
3. **Inside the Window (One-Way Tighten Only):**
   - Inside the 10-minute window, open any app's **Per-App Restrictions** screen (from Stats or Home App Monitoring).
   - Set an App timer (e.g. `45m`), then try raising it (`60m`) -> rejected; lowering it (`30m`) -> accepted.
   - Turn Internet access ON -> accepted; try turning it OFF -> disabled/rejected.
   - Join a Restriction Group -> accepted; try leaving -> rejected.
   - In **Restriction Groups**, verify there are no delete buttons or swipe-to-remove.
4. **Controlled Exits & Emergency Whitelist:**
   - Test **Session Undo** inside the same window, and confirm it clears when the window closes.
   - File a **30-day removal request** (`requestRuleRemoval`) and confirm it appears in pending removals.
   - Confirm Phone/Messages/Maps remain accessible on the Emergency Whitelist.
   - Confirm `WindowChip` countdown stays accurate after device reboot and timezone changes.
