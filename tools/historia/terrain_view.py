#!/usr/bin/env python3
"""Draws a map's terrain types as a picture, to check a generated map by eye.
   python3 tools/historia/terrain_view.py <map folder> <out.png> [scale]"""
import json
import os
import re
import struct
import sys
from PIL import Image

COLOURS = {"Clear": (108, 122, 78), "Water": (52, 96, 140), "River": (40, 80, 120), "Beach": (196, 180, 120), "Road": (150, 140, 120),
           "Rough": (120, 110, 80), "Rock": (90, 90, 90), "Tree": (40, 80, 40), "Bridge": (190, 150, 90), "Wall": (60, 60, 60)}


def tileset(path):
    """template id -> {tile index: terrain type}"""
    out, current, in_tiles = {}, None, False
    for line in open(path):
        m = re.match(r"\t\tId: (\d+)", line)
        if m:
            current = out.setdefault(int(m.group(1)), {})
            in_tiles = False
        elif re.match(r"\t\tTiles:", line):
            in_tiles = True
        elif in_tiles and current is not None:
            m = re.match(r"\t\t\t(\d+): (\w+)", line)
            if m:
                current[int(m.group(1))] = m.group(2)
            elif not line.startswith("\t\t\t"):
                in_tiles = False
    return out


def tileset_name(folder):
    """The tile set of a battle's map, from its layout file; maps without one are temperate."""
    layout = f"tools/historia/{os.path.basename(os.path.normpath(folder))}-layout.json"
    return json.load(open(layout)).get("tileset", "TEMPERAT") if os.path.exists(layout) else "TEMPERAT"


def terrain(folder, tiles_path=None):
    ts = tileset(tiles_path or f"mods/ra/tilesets/{tileset_name(folder).lower()}.yaml")
    data = open(f"{folder}/map.bin", "rb").read()
    _, w, h, tiles_at, _, _ = struct.unpack_from("<BHHIII", data, 0)
    grid = [[None] * h for _ in range(w)]
    i = tiles_at
    for x in range(w):
        for y in range(h):
            template, index = struct.unpack_from("<HB", data, i)
            i += 3
            grid[x][y] = ts.get(template, {}).get(index, "Clear")
    return w, h, grid


if __name__ == "__main__":
    folder, out = sys.argv[1], sys.argv[2]
    scale = int(sys.argv[3]) if len(sys.argv) > 3 else 5
    w, h, grid = terrain(folder)
    if tileset_name(folder) == "DESERT":
        COLOURS["Clear"] = (176, 140, 96)
    im = Image.new("RGB", (w, h))
    for x in range(w):
        for y in range(h):
            im.putpixel((x, y), COLOURS.get(grid[x][y], (255, 0, 255)))
    # What build_map.py put on the terrain: houses grey, landmarks white, mines yellow
    if os.path.exists(f"{folder}/map.yaml"):
        for name, kind, x, y in re.findall(r"\t(\w+): ([\w.]+)\n\t\tLocation: (\d+),(\d+)", open(f"{folder}/map.yaml").read()):
            colour = (250, 250, 250) if kind.startswith("lm.") else (230, 200, 40) if "mine" in kind else (60, 60, 60) if name.startswith("C") else None
            if colour and int(x) < w and int(y) < h:
                im.putpixel((int(x), int(y)), colour)
    im.resize((w * scale, h * scale), Image.NEAREST).save(out)
