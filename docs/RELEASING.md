# Releasing StudyHelper (`RELEASING.md`)

StudyHelper uses `CHANGELOG.md` + `assets/changelog.json` (validated by `scripts/generate_changelog.py`) and `git-cliff` as the single source of truth for release notes.

## Commit Conventions
- `feat(scope): ...` -> **Added**
- `fix(scope): ...` -> **Fixed**
- `perf(scope): ...` -> **Performance**
- `security(scope): ...` -> **Security**
- `refactor(scope): ...` -> **Changed**
- `docs(scope): ...` -> **Docs**
- `chore:` / `ci:` / `test:` -> hidden unless marked user-facing.

## Cutting a Release
1. Bump `version: X.Y.Z+N` in `pubspec.yaml` (strictly increasing `versionCode` `N`).
2. Add the new release entry at the top of `assets/changelog.json` and `docs/CHANGELOG.md`.
3. Run `python3 scripts/generate_changelog.py` to validate schema & generate `fastlane/metadata/android/en-US/changelogs/<N>.txt` (<= 500 chars).
4. Commit, tag `vX.Y.Z`, and push:
   ```sh
   git tag vX.Y.Z && git push origin main --tags
   ```
5. GitHub Actions (`release.yml`) verifies zero `INTERNET` permission in the `offline` APK and publishes both `offline` (F-Droid) and `github` APKs.
