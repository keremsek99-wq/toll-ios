#!/usr/bin/env python3
"""Fail if user-facing Swift strings use words the product does not say."""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PHRASES = (
    "unbypassable",
    "can't be turned off",
    "cant be turned off",
    "cannot be turned off",
    "no way out",
    "bulletproof",
    "limited time",
    "only today",
    "last chance",
    "guaranteed",
    "cut your screen time in half",
)
WORD = re.compile(r"\b(parental|child|kids)\b", re.IGNORECASE)
STRING = re.compile(r'"""(.*?)"""|"(?:\\.|[^"\\])*"', re.DOTALL)

failures = []
for path in ROOT.rglob("*.swift"):
    if any(part.startswith(".") or part == "Tests" for part in path.parts):
        continue
    text = path.read_text(encoding="utf-8").replace("openParentalControlsApp", "")
    for match in STRING.finditer(text):
        literal = match.group(0)
        lowered = literal.lower()
        for phrase in PHRASES:
            if phrase in lowered:
                failures.append(f"{path}: {phrase}")
        if WORD.search(literal):
            failures.append(f"{path}: {WORD.search(literal).group(0)}")

if failures:
    print("Banned wording in Swift strings:")
    for line in failures:
        print(f"  {line}")
    sys.exit(1)
print("User-facing strings are clear of banned wording.")
