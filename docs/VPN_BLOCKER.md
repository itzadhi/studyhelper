# Local Blackhole VPN Internet Blocker (`VPN_BLOCKER.md`)

StudyHelper includes a **100% offline, per-app Internet Blocker** built on Android's `android.net.VpnService` (`BlackholeVpnService.kt`).

## How It Works
- **Per-App Routing Only:** Uses `VpnService.Builder.addAllowedApplication(pkg)` for ONLY the packages resolved by `VpnRuleResolver`. Unblocked apps (and emergency/system essentials) bypass the VPN completely.
- **No Idle VPN:** When the resolved blocked set is empty, `BlackholeVpnService` stops itself immediately.
- **Zero IPv6 Leak & Dummy DNS:** Configures both IPv4 (`10.215.173.1/32`, `0.0.0.0/0`, DNS `10.215.173.2`) and IPv6 (`fd00:dead:beef::1/128`, `::/0`, DNS `fd00:dead:beef::2`).
- **No `INTERNET` Permission:** Never opens a socket and never calls `VpnService.protect()`. All packets read from the TUN file descriptor are immediately discarded after header-only fast-fail replies (TCP SYN -> `RST+ACK`, UDP -> ICMP Port Unreachable) to prevent battery-draining retries.
- **Zero-Gap Rebuild & Socket Drop:** On rule updates, the new TUN interface is established before closing the previous one, and `killBackgroundProcesses` is called for newly blocked packages so cached background sockets do not linger outside the tunnel.
- **Integrity & Policy:** Rules are stored in SQLite with a Keystore-backed HMAC-SHA256 tag (`VpnRulesIntegrity`). Adding/extending blocks is allowed anytime; loosening rules is gated behind the 10-minute Invincible Window and one-way tightening policy.
- **Honest Limits:** Push notifications (FCM) and Google Play Services traffic can still reach apps through Google Play Services' own UID unless Play Services itself is blocked (not recommended). Foreground-active sockets opened before a block starts may require backgrounding/reopening the app if the OS holds the socket descriptor.

## Android Lockdown & Multi-User Behavior
- **Always-on VPN + Block connections without VPN:** When enabled in Android Settings -> Network & internet -> VPN -> StudyHelper, Android holds blocked apps offline even if `BlackholeVpnService` is killed or restarting. Note that on Android 10–15, "Block connections without VPN" applies to apps routed through the VPN profile; unblocked apps remain unaffected while `BlackholeVpnService` runs, and if the service is killed while lockdown is enabled, Android's lockdown behavior depends on OEM/AOSP profile enforcement (documented per test run in `docs/VPN_BLOCKER_TEST.md`).
- **Work Profile / Dual Apps / Cloned Apps:** Android isolates VPNs per user ID (`UserHandle`). Apps in a Work Profile, Samsung Dual Messenger, or Xiaomi Second Space require a separate instance/rule inside that user profile.
- **Shared UID (`sharedUserId`):** Android routes `VpnService` by UID. If two apps share a `sharedUserId`, blocking one blocks both; StudyHelper detects this and displays a warning banner.
