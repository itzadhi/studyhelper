#!/usr/bin/env python3
"""
Validates and generates:
1. assets/changelog.json (newest-first, excluding Unreleased)
2. fastlane/metadata/android/en-US/changelogs/<versionCode>.txt (<= 500 chars)

Used both locally and as a CI release gate.
"""

from __future__ import annotations

import json
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parents[1]
CHANGELOG_JSON = ROOT / "assets" / "changelog.json"
FASTLANE_DIR = ROOT / "fastlane" / "metadata" / "android" / "en-US" / "changelogs"

VALID_CATEGORIES = {
    "added",
    "changed",
    "fixed",
    "security",
    "performance",
    "removed",
    "deprecated",
    "docs",
}

COMMIT_TYPE_MAP = {
    "feat": "added",
    "fix": "fixed",
    "perf": "performance",
    "security": "security",
    "refactor": "changed",
    "docs": "docs",
    "deprecate": "deprecated",
    "remove": "removed",
}


def map_commit_type(commit_type: str, user_facing: bool = False) -> str | None:
    t = commit_type.strip().lower()
    if t in COMMIT_TYPE_MAP:
        return COMMIT_TYPE_MAP[t]
    if t in {"chore", "ci", "test", "build", "style"}:
        return "changed" if user_facing else None
    return None


def validate_changelog(data: dict) -> None:
    if not isinstance(data, dict) or "releases" not in data:
        raise ValueError("changelog.json must contain a 'releases' list")
    releases = data["releases"]
    if not isinstance(releases, list) or not releases:
        raise ValueError("releases must be a non-empty list")

    prev_code: int | None = None
    for idx, rel in enumerate(releases):
        ver = rel.get("version", "")
        if not re.match(r"^\d+\.\d+\.\d+$", ver):
            raise ValueError(f"Release {idx} has invalid semver: {ver!r}")
        if "unreleased" in ver.lower():
            raise ValueError("Unreleased entries must not appear in changelog.json")
        code = rel.get("versionCode")
        if not isinstance(code, int) or code <= 0:
            raise ValueError(f"Release {ver} invalid versionCode: {code!r}")
        if prev_code is not None and code >= prev_code:
            raise ValueError(
                f"Releases must be newest-first with strictly increasing versionCode ({prev_code} -> {code})"
            )
        prev_code = code

        sections = rel.get("sections", [])
        if not isinstance(sections, list) or not sections:
            raise ValueError(f"Release {ver} must have at least one section")
        for sec in sections:
            cat = sec.get("category")
            if cat not in VALID_CATEGORIES:
                raise ValueError(f"Release {ver} invalid category: {cat!r}")
            items = sec.get("items", [])
            if not isinstance(items, list):
                raise ValueError(f"Release {ver} section {cat} items must be a list")
            for item in items:
                if not isinstance(item.get("text"), str) or not item["text"].strip():
                    raise ValueError(f"Release {ver} section {cat} has empty item text")


def write_fastlane_changelogs(data: dict) -> None:
    FASTLANE_DIR.mkdir(parents=True, exist_ok=True)
    for rel in data["releases"]:
        code = rel["versionCode"]
        lines = []
        for h in rel.get("highlights", []):
            lines.append(f"• {h}")
        if not lines:
            for sec in rel.get("sections", []):
                for item in sec.get("items", []):
                    lines.append(f"• {item['text']}")
        body = "\n".join(lines).strip()
        if len(body) > 500:
            body = body[:497].rstrip() + "..."
        (FASTLANE_DIR / f"{code}.txt").write_text(body + "\n", encoding="utf-8")


def main() -> int:
    if not CHANGELOG_JSON.exists():
        print(f"Missing {CHANGELOG_JSON}", file=sys.stderr)
        return 1
    data = json.loads(CHANGELOG_JSON.read_text(encoding="utf-8"))
    validate_changelog(data)
    write_fastlane_changelogs(data)
    print(
        f"Validated {len(data['releases'])} release(s) in assets/changelog.json "
        f"and updated fastlane changelogs."
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
