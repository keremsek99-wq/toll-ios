#!/bin/bash
# Print an xcodebuild destination for an available iPhone simulator.
# Some runners list only placeholders until CoreSimulator finishes starting.
set -euo pipefail

for attempt in 1 2 3 4 5 6; do
  xcodebuild -project Toll.xcodeproj -scheme TollPreview -showdestinations > /tmp/toll-destinations.txt 2>&1 || true
  id="$(python3 - <<'PY'
import re
text = open("/tmp/toll-destinations.txt", encoding="utf-8", errors="replace").read()
found = re.findall(
    r"platform:iOS Simulator, arch:arm64, id:([A-F0-9-]+), OS:26\.5, name:([^,}]+)",
    text,
)
exact = [device_id for device_id, name in found if name.strip() == "iPhone 17"]
phones = [device_id for device_id, name in found if "iPhone" in name]
choice = exact[0] if exact else (phones[0] if phones else "")
print(choice)
PY
)"
  if [ -n "$id" ]; then
    echo "platform=iOS Simulator,id=${id}"
    exit 0
  fi
  echo "No iPhone simulator yet (attempt ${attempt})." >&2
  xcrun simctl list devices available >&2 || true
  sleep 8
done

echo "No iPhone simulator became available." >&2
exit 1
