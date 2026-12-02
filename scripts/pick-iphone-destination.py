#!/usr/bin/env python3
import json
import subprocess
import sys

raw = subprocess.check_output(["xcrun", "simctl", "list", "devices", "available", "-j"])
data = json.loads(raw)
phones = []
for runtime, devices in data.get("devices", {}).items():
    if "iOS" not in runtime:
        continue
    for device in devices:
        if device.get("isAvailable") and "iPhone" in device.get("name", ""):
            phones.append(device)
if not phones:
    sys.exit("No iPhone simulator is available.")
plain = [d for d in phones if all(word not in d["name"] for word in ("Pro", "Max", "Plus", "SE", "mini"))]
chosen = plain[0] if plain else phones[0]
print(f"platform=iOS Simulator,id={chosen['udid']}")
