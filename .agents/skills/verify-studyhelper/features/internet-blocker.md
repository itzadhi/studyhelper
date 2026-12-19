# Internet Blocker (Local VPN)

Internet Blocker uses a local-only blackhole `VpnService` (`BlackholeVpnService`) to cut IPv4 and IPv6 connectivity for selected apps without declaring `android.permission.INTERNET` in the offline build.

## Sub-features

- `vpn-consent` grants Android VPN consent and establishes `tun0` only when the blocked set is non-empty.
- `vpn-filter` filters the app list by `All`, `Blocked`, and `Monitored` chips plus search.
- `vpn-cut` blocks network requests inside chosen apps while keeping unblocked apps online.

## How to get to it (user POV)

- Tap `Internet Block` on `Home`.
- Or open `Settings` -> `Internet Blocker (Local VPN)`.

## Driving it with verify-studyhelper

Preconditions:

- `BlackholeVpnService` has VPN consent (`hasConsent == true`).

- **Filter & toggle app.** Open `/vpn`, tap the `All` or `Monitored` chip, search for a browser (e.g. Chrome), and toggle it on.
- **Verify tunnel.** Run `adb -s <serial> shell dumpsys connectivity | Select-String -Pattern "VPN|StudyHelper"` and verify `BlackholeVpnService` is active.
- **Verify isolation.** Open the blocked browser and load any page (fails offline), then open an unblocked app (remains online).
- **Proof.** Capture `screencap` of the offline browser + `dumpsys connectivity` output in `verification-artifacts/<id>/`.

## Gotchas

- If no apps are blocked, `BlackholeVpnService` stops itself intentionally (no idle VPN).
- Always toggle the test browser back off during cleanup if Invincible Mode is inactive.
