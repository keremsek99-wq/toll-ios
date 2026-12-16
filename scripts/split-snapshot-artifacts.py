#!/usr/bin/env python3
"""Copy xcresulttool attachments into paywall and screen folders with stable names."""

import json
import shutil
import sys
from pathlib import Path


def main() -> None:
    if len(sys.argv) != 4:
        raise SystemExit("usage: split-snapshot-artifacts.py EXPORTED PAYWALL SCREENS")
    exported = Path(sys.argv[1])
    paywall = Path(sys.argv[2])
    screens = Path(sys.argv[3])
    paywall.mkdir(parents=True, exist_ok=True)
    screens.mkdir(parents=True, exist_ok=True)
    manifests = list(exported.rglob("manifest.json"))
    if not manifests:
        raise SystemExit(f"No manifest.json under {exported}")
    for manifest_path in manifests:
        data = json.loads(manifest_path.read_text())
        blocks = data if isinstance(data, list) else [data]
        for block in blocks:
            for attachment in block.get("attachments", []):
                suggested = attachment.get("suggestedHumanReadableName") or ""
                exported_name = attachment.get("exportedFileName")
                if not exported_name or not suggested.lower().endswith(".png"):
                    continue
                source = manifest_path.parent / exported_name
                if not source.exists():
                    continue
                stem = suggested.split("_0_")[0]
                if stem.startswith("screen-") or stem.startswith("large-"):
                    shutil.copyfile(source, screens / f"{stem}.png")
                elif stem.startswith("paywall-") or stem.startswith("onboarding-"):
                    shutil.copyfile(source, paywall / f"{stem}.png")


if __name__ == "__main__":
    main()
