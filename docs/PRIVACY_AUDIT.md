# Privacy Audit (`PRIVACY_AUDIT.md`)

Every privacy claim in `PRIVACY.md` and onboarding has been audited against the codebase:

| Claim | Code Verification |
|---|---|
| Zero `INTERNET` permission | `android/app/src/main/AndroidManifest.xml` declares zero `INTERNET` / `ACCESS_NETWORK_STATE` outbound socket usage; verified via `aapt dump permissions`. |
| Local VPN never forwards packets or opens sockets | `BlackholeVpnService.kt` never creates `Socket`/`DatagramSocket` and never calls `VpnService.protect()`; `runBlackholeLoop` discards payloads after `PacketResponder.buildFastFailReply`. |
| Zero IP/domain/payload storage | `EngineDatabaseHelper.kt` (`vpn_attempt_stats`) stores only `(day_key, package_name, attempt_count, blocked_seconds)`. |
| Accessibility never stores screen text | `StudyHelperAccessibilityService.kt` and `SettingsGuard.kt` evaluate local booleans only (`shouldBlock` / `nsfwBlocker.shouldBlock`). |
| Optional update check isolated to `github` flavor | `offline` flavor compiles `UpdateCheckBridge.kt` no-op with zero `INTERNET`; `github` flavor isolates HTTPS GET to `GitHubUpdateChecker.kt` (opt-in, default OFF). |
| F-Droid AntiFeatures | None expected: 100% FOSS, offline, no ads, no tracking, no non-free network services. |
