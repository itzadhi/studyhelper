# F-Droid Policy & Distribution (`FDROID.md`)

F-Droid's Inclusion Policy flags any app that ships non-free network services, tracking, or self-updating APK downloaders (`AntiFeatures: NonFreeNet` / `Application` updates).

- **Default (`offline` / F-Droid) Flavor:** Compiled with `ENABLE_ONLINE_UPDATE_CHECK = false` and **zero** `android.permission.INTERNET`. The online update checker is compiled out completely (`UpdateCheckBridge.kt` no-op). Bundled **"What's new"** (`assets/changelog.json`) works 100% offline in all builds.
- **`github` Flavor:** Optional flavor that adds `android.permission.INTERNET` solely for `GitHubUpdateChecker.kt` (opt-in, default OFF). Even in the `github` flavor, StudyHelper **never** requests `REQUEST_INSTALL_PACKAGES` and never downloads or installs APKs in-app; it only opens the GitHub release page in the external browser.
