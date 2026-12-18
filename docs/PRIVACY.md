# StudyHelper Privacy Policy (`PRIVACY.md`)

StudyHelper is **100% offline**. There are no accounts, no analytics, no telemetry, no crash reporters, and **no `android.permission.INTERNET`**.

## Local Blackhole VPN (`BlackholeVpnService`)
- **On-Device Only:** The VPN tunnel runs strictly on your device (`10.215.173.1` / `fd00:dead:beef::1`) with no remote server.
- **No Traffic Leaves Your Phone:** Packets from blocked apps are read from the local TUN interface and immediately discarded (with optional fast-fail TCP RST / ICMP Unreachable replies).
- **Zero Payload or Destination Logging:** StudyHelper never stores, logs, or inspects packet payloads, URLs, IP addresses, or DNS queries inside the VPN.
- **Counters Only:** Only per-app, per-day blocked attempt counts and approximate blocked seconds are stored locally in SQLite for the Stats screen.

## Deleting Your Data
- All data (monitored apps, usage stats, VPN rules, attempt counters, and PIN) is stored locally on your device. Uninstalling StudyHelper (or clearing app data in Android Settings after unlocking Protection Mode) permanently deletes all data.
