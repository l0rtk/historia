#!/usr/bin/env python3
"""Packs the game files the browser needs into one download.

Usage: pack.py OUTPUT [CONTENT_DIR]
"""
import pathlib
import struct
import sys

root = pathlib.Path(__file__).resolve().parent.parent
content = pathlib.Path(sys.argv[2] if len(sys.argv) > 2 else "~/.config/openra/Content").expanduser()

files = {"VERSION": root / "VERSION", "global mix database.dat": root / "global mix database.dat"}
for folder in ["glsl", "mods/common", "mods/common-content", "mods/ra", "mods/ra-content"]:
    files |= {str(f.relative_to(root)): f for f in sorted((root / folder).rglob("*")) if f.is_file()}

original = sorted(f for f in (content / "ra").rglob("*") if f.is_file())
if not original:
    sys.exit(f"No Red Alert content found in {content}. Run the desktop game once to install it.")
files |= {"support/Content/" + str(f.relative_to(content)): f for f in original}

with open(sys.argv[1], "wb") as out:
    for name, path in files.items():
        encoded, data = name.encode(), path.read_bytes()
        out.write(struct.pack("<i", len(encoded)) + encoded + struct.pack("<i", len(data)) + data)

print(f"{len(files)} files, {pathlib.Path(sys.argv[1]).stat().st_size / 1e6:.0f} MB")
