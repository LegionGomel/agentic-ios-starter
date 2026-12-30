#!/usr/bin/env python3
"""Pick a valid iPhone simulator UDID for the active Xcode.

Uses `xcodebuild -showdestinations` so the simulator runtime is supported by the
installed Xcode, then prefers a booted device, the newest iOS runtime and a
modern large-screen iPhone (never iPhone SE).
"""

import json
import re
import subprocess
import sys


def run(cmd: list[str]) -> str:
    return subprocess.check_output(cmd, text=True, stderr=subprocess.DEVNULL)


def booted_udids() -> set[str]:
    raw = json.loads(run(["xcrun", "simctl", "list", "devices", "-j"]))
    booted: set[str] = set()
    for devices in raw.get("devices", {}).values():
        for device in devices:
            if device.get("state") == "Booted":
                booted.add(device["udid"])
    return booted


def version_tuple(os_version: str) -> tuple[int, ...]:
    parts = []
    for part in re.split(r"[._-]", os_version):
        digits = re.match(r"\d+", part)
        if not digits:
            break
        parts.append(int(digits.group(0)))
    return tuple(parts) if parts else (0,)


def model_score(name: str) -> int:
    if "SE" in name:
        return -1
    if "Pro Max" in name:
        return 50
    if "Pro" in name:
        return 40
    if "Plus" in name:
        return 35
    if "Air" in name:
        return 30
    if name.endswith("e"):
        return 10
    return 20


def destinations() -> list[tuple[str, str, str]]:
    output = run(
        [
            "xcodebuild",
            "-showdestinations",
            "-project",
            "SpecBoard.xcodeproj",
            "-scheme",
            "SpecBoard",
        ]
    )
    pattern = re.compile(
        r"\{ platform:iOS Simulator,[^}]*id:([^,}]+),[^}]*OS:([^,}]+),[^}]*name:([^}]+)\}"
    )
    result = []
    for match in pattern.finditer(output):
        udid, os_version, name = (part.strip() for part in match.groups())
        if "iPhone" not in name or "placeholder" in udid:
            continue
        result.append((udid, os_version, name))
    return result


def main() -> int:
    try:
        booted = booted_udids()
    except Exception:
        booted = set()
    try:
        candidates = destinations()
    except Exception as error:
        print(f"Unable to query xcodebuild destinations: {error}", file=sys.stderr)
        return 1

    scored = []
    for udid, os_version, name in candidates:
        if model_score(name) < 0:
            continue
        scored.append(
            (
                udid in booted,
                version_tuple(os_version),
                model_score(name),
                name,
                udid,
            )
        )

    if not scored:
        print("No available iPhone simulator destination found", file=sys.stderr)
        return 1

    scored.sort(reverse=True)
    selected = scored[0]
    print(selected[4])
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
