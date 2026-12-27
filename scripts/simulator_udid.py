#!/usr/bin/env python3
"""Pick an iPhone simulator UDID (prefer booted, then latest runtime)."""

import json
import subprocess
import sys


def main() -> int:
    raw = subprocess.check_output(
        ["xcrun", "simctl", "list", "devices", "available", "-j"], text=True
    )
    data = json.loads(raw)
    candidates = []
    for runtime, devices in data.get("devices", {}).items():
        if "iOS" not in runtime:
            continue
        for device in devices:
            if not device.get("isAvailable", False):
                continue
            if "iPhone" not in device.get("name", ""):
                continue
            is_booted = device.get("state") == "Booted"
            # Sort key: booted first, then newest runtime, then name.
            candidates.append((is_booted, runtime, device["name"], device["udid"]))
    if not candidates:
        print("No available iPhone simulator found", file=sys.stderr)
        return 1
    candidates.sort(reverse=True)
    print(candidates[0][3])
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
