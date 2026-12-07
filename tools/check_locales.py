#!/usr/bin/env python3
"""Checks the language files in Locales/ against English.

Missing texts are only reported (the addon shows English for them).
A broken placeholder (%s, %.2f ...) is an error, because it would cause a Lua error.
"""
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
DIR = ROOT / "Locales"
KEY = re.compile(r'^\s*L\.([A-Za-z_0-9]+)\s*=\s*"((?:[^"\\]|\\.)*)"', re.M)
FMT = re.compile(r"%[-0-9.]*[sdif]")


def parse(path):
    text = path.read_text(encoding="utf-8")
    keys = dict(KEY.findall(text))
    help_block = re.search(r"L\.HELP\s*=\s*\{(.*?)\n\}", text, re.S)
    if help_block:
        keys["HELP"] = len(re.findall(r'"(?:[^"\\]|\\.)*"', help_block.group(1)))
    return keys


def main():
    base = parse(DIR / "enUS.lua")
    errors = 0
    for path in sorted(DIR.glob("*.lua")):
        if path.name == "enUS.lua":
            continue
        loc = parse(path)
        missing = [k for k in base if k not in loc]
        extra = [k for k in loc if k not in base]
        bad = [k for k, v in loc.items() if k in base and k != "HELP" and
               sorted(FMT.findall(v)) != sorted(FMT.findall(base[k]))]
        status = "ok" if not (missing or bad) else ""
        print(f"{path.stem}: {len(loc)}/{len(base)} {status}")
        if missing:
            print("   fehlt (zeigt Englisch): " + ", ".join(missing))
        if extra:
            print("   unbekannt: " + ", ".join(extra))
        if bad:
            errors += 1
            print("   FEHLER Platzhalter: " + ", ".join(bad))
    sys.exit(1 if errors else 0)


if __name__ == "__main__":
    main()
