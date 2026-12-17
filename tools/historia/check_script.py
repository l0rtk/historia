#!/usr/bin/env python3
"""Checks a battle script's positions against the generated terrain.
   Every keyframe end of every army group must be on ground a unit can stand on, in one of the map's two
   largest pieces of land, so a group is not sent somewhere it cannot reach.
   python3 tools/historia/check_script.py [battle ...]     (no name: every battle)"""
import glob
import os
import re
import sys

sys.path.insert(0, "tools/historia")
import terrain_view

GROUND = ("Clear", "Rough", "Road", "Bridge", "Beach")


def check(battle):
    folder = f"mods/ra/maps/{battle}"
    w, h, grid = terrain_view.terrain(folder)
    blocked = set()
    bridges = set()
    for kind, x, y in re.findall(r"T\d+: (\w+)\n\tOwner: \w+\n\tLocation: (\d+),(\d+)", open(f"{folder}/terrain-actors.yaml").read()):
        if kind.startswith("t") and kind[1:].isdigit() or kind.startswith("tc"):
            blocked.add((int(x), int(y)))
        elif kind.startswith("br") or kind.startswith("bridge"):
            bridges.add((int(x), int(y)))

    # Flood fill ground regions; cells under a bridge actor count as ground
    region = {}
    names = []
    for sx in range(w):
        for sy in range(h):
            if (sx, sy) in region or grid[sx][sy] not in GROUND or (sx, sy) in blocked:
                continue
            stack, size = [(sx, sy)], 0
            region[(sx, sy)] = len(names)
            while stack:
                x, y = stack.pop()
                size += 1
                for nx, ny in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1), (x + 1, y + 1), (x - 1, y - 1), (x + 1, y - 1), (x - 1, y + 1)):
                    if 0 <= nx < w and 0 <= ny < h and (nx, ny) not in region and grid[nx][ny] in GROUND and (nx, ny) not in blocked:
                        region[(nx, ny)] = len(names)
                        stack.append((nx, ny))
            names.append(size)

    big = sorted(range(len(names)), key=lambda i: -names[i])[:4]
    print(f"{battle}: ground regions (cells):", [names[i] for i in big])

    lua = open(f"{folder}/{battle}.lua").read()
    bad = 0
    for gid, body in re.findall(r'Id = "(\w+)".*?Keys =\s*\{(.*?)\n\t\}', lua, re.S):
        for key in re.findall(r"\{([^{}]+)\}", body):
            v = [float(t) for t in key.split(",")]
            pts = [(v[1], v[2])] + ([(v[4], v[5])] if len(v) > 4 else [])
            for px, py in pts:
                cell = (round(px) + 1, round(py) + 1)
                t = grid[cell[0]][cell[1]] if 0 <= cell[0] < w and 0 <= cell[1] < h else "off map"
                r = region.get(cell)
                if t not in GROUND or r not in big[:2]:
                    bad += 1
                    print(f"  {gid} day {v[0]:g}: ({px:g},{py:g}) is {t}, region {'none' if r is None else names[r]}")
    print(f"{battle}: positions to fix:", bad)
    return bad


if __name__ == "__main__":
    battles = sys.argv[1:] or sorted(os.path.basename(os.path.dirname(p)) for p in glob.glob("mods/ra/maps/*/terrain-actors.yaml") if os.path.exists(p[:-19] + os.path.basename(os.path.dirname(p)) + ".lua"))
    sys.exit(1 if sum(check(b) for b in battles) else 0)
