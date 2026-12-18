# What's New & Optional Update Check Test Checklist (`CHANGELOG_TEST.md`)

1. **Offline Bundled "What's New":**
   - Fresh install: `lastSeenVersionCode` is seeded to `currentVersionCode` -> bottom sheet does NOT show.
   - Upgrade (`versionCode` N -> N+1 via `adb install -r`): What's New sheet appears once on Home, dismisses cleanly, and does not reappear.
   - Skipped versions (N -> N+2): newest version expanded, intermediate version(s) collapsed.
   - Downgrade: What's New sheet does NOT show.
   - Airplane mode: What's New sheet and Settings -> What's New & Changelog work 100% offline.
2. **Network Isolation (`offline` vs `github` flavor):**
   - `aapt dump permissions app-offline-arm64-v8a-release.apk`: zero `android.permission.INTERNET`.
   - With "Check automatically once a day" OFF in `github` flavor: zero network usage in Android Network Usage / `dumpsys netstats`.
   - With `github` flavor check ON: `GitHubUpdateChecker` sends `If-None-Match` ETag, respects 403/429 backoff, never downloads APKs, and opens GitHub in external browser.
