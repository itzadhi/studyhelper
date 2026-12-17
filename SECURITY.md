# Security Policy

## Threat Model

StudyHelper is **friction, not a fortress**. It is designed to stop impulsive, casual bypasses of app limits—not to defend against `adb`, root access, safe mode, or factory reset. See [docs/THREAT_MODEL.md](docs/THREAT_MODEL.md) for full details.

## Reporting a Vulnerability

If you discover a security or privacy issue (for example, accidental data leakage, PIN bypass without the intended cooldown, or unintended network calls):

1. **Do not** open a public issue with exploit details if it puts users' PINs or privacy at risk.
2. Use GitHub's **Private Vulnerability Reporting** ("Security" tab → "Report a vulnerability") on this repository.
3. Include steps to reproduce, Android version, and device model.

We aim to acknowledge reports within 72 hours.
