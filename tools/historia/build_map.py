#!/usr/bin/env python3
"""Writes a battle's map.yaml (and a blank map.bin if the terrain has not been generated), and the menu background's.

Run from the repo root:  python3 tools/historia/build_map.py [battle ...]     (no name: every battle)
What goes on the map is data: tools/historia/<battle>-map.json (players, landmarks, towns, villages, minefields).
Terrain comes from the --historia-terrain utility command (map.bin, terrain-actors.yaml).
"""
import glob
import json
import os
import random
import re
import shutil
import struct
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import terrain_view

HOUSES = ["v02", "v03", "v04", "v05", "v06", "v07", "v08", "v09", "v10", "v11", "rushouse", "rushouse", "rushouse", "rushouse"]

HEADER = """MapFormat: 12

RequiresMod: ra

Title: {title}

Author: Historia

Tileset: {tileset}

MapSize: {w},{h}

Bounds: 1,1,{bw},{bh}

Visibility: MissionSelector

Categories: Historia

LockPreview: True

Players:
	PlayerReference@Neutral:
		Name: Neutral
		OwnsWorld: True
		NonCombatant: True
		Faction: allies
	PlayerReference@Creeps:
		Name: Creeps
		NonCombatant: True
		Faction: allies
"""

FOOTER = """
Rules: ra|rules/campaign-rules.yaml, ra|rules/historia-battle.yaml, {rules}rules.yaml

FluentMessages: ra|fluent/lua.ftl, ra|fluent/campaign.ftl, ra|fluent/historia-battle.ftl, {text}map.ftl
"""


def blank_bin(path, w, h):
    """All clear ground. Format: see OpenRA.Game/Map/Map.cs."""
    with open(path, "wb") as f:
        f.write(struct.pack("<BHHIII", 2, w, h, 17, 0, 17 + 3 * w * h))
        f.write(struct.pack("<HB", 255, 0) * (w * h))
        f.write(bytes(2 * w * h))


def build(battle):
    data = json.load(open(f"tools/historia/{battle}-map.json"))
    layout = json.load(open(f"tools/historia/{battle}-layout.json"))
    size = layout["size"]
    out = f"mods/ra/maps/{battle}"
    w, h = size[0] + 2, size[1] + 2  # one-cell border around the playable area

    os.makedirs(out, exist_ok=True)
    if not os.path.exists(f"{out}/map.bin"):
        blank_bin(f"{out}/map.bin", w, h)

    header = HEADER.format(title=data["title"], tileset=layout.get("tileset", "TEMPERAT"), w=w, h=h, bw=w - 2, bh=h - 2)
    for name, lines in data["players"].items():
        header += f"\tPlayerReference@{name}:\n\t\tName: {name}\n" + "".join(f"\t\t{line}\n" for line in lines)
    header += "\n"

    actors = []

    def add(kind, x, y, owner="Neutral", name=None, **extra):
        lines = [f"\t{name or 'A' + str(len(actors))}: {kind}", f"\t\tLocation: {x},{y}", f"\t\tOwner: {owner}"]
        lines += [f"\t\t{k}: {v}" for k, v in extra.items()]
        actors.append("\n".join(lines))

    for x, y in data["spawns"]:
        add("mpspawn", x, y)

    # Cells nothing may be built on: water, shores, roads, bridges and trees (layout coordinates)
    _, _, grid = terrain_view.terrain(out)
    taken = {(x - 1, y - 1) for x in range(w) for y in range(h) if grid[x][y] not in ("Clear", "Rough")}
    if os.path.exists(f"{out}/terrain-actors.yaml"):
        for m in re.finditer(r"Location: (\d+),(\d+)", open(f"{out}/terrain-actors.yaml").read()):
            tx, ty = int(m.group(1)) - 1, int(m.group(2)) - 1
            taken.update({(tx + dx, ty + dy) for dx in (0, 1) for dy in (0, 1)})

    # Stalingrad's villages may hang over the map edge, as they always did; newer maps keep everything inside
    inside = data.get("inside", False)

    def reserve(x, y, bw, bh, margin=1):
        cells = {(cx, cy) for cx in range(x - margin, x + bw + margin) for cy in range(y - margin, y + bh + margin)}
        if cells & taken or (inside and (x < 1 or y < 1 or x + bw > w - 3 or y + bh > h - 3)):
            return False
        taken.update(cells)
        return True

    columns = data.get("bank", {}).get("columns")

    def bank(y):
        """The first shore or water cell of the river going east in a row (layout coordinates)."""
        for x in range(columns[0], columns[1]):
            if grid[x + 1][int(y) + 1] in ("Water", "Beach"):
                return x
        return columns[1]

    # Landmarks: the script finds them by name. Those on the river are placed from the real bank, then moved west until they fit.
    for l in data["landmarks"]:
        bw, bh = l["size"]
        y = l["y"]
        x = l["x"] if "x" in l else bank(y + bh / 2) - l["gap"] - bw
        # The nearest free spot, preferring to stay in the same row
        spots = sorted(((dx, dy) for dx in range(-12, 13) for dy in range(-6, 7)), key=lambda o: abs(o[0]) + 2.5 * abs(o[1]))
        dx, dy = next(o for o in spots if reserve(x + o[0], y + o[1], bw, bh, 0))
        add(l["actor"], x + dx + 1, y + dy + 1, name=l["name"])

    rng = random.Random(data.get("strip", data.get("towns", {})).get("seed", 1))
    # The house of the town blocks and villages is the Russian one unless the battle names others ("houses" in its map file)
    row_house = data.get("houses", {}).get("row", "rushouse")
    village_houses = data.get("houses", {}).get("village", HOUSES[:6])

    def block(x, y):
        """Fill one 2 x 2 block with buildings, if it is free."""
        if not reserve(x, y, 2, 2, 0):
            return 0
        kind = rng.random()
        if kind < 0.30:
            # Now and then a church, a hospital or a works building instead of a house
            add(rng.choice(["v02", "v03", "v04", "v02", "v03", "v04", "v01", "hosp", "bio"]), x + 1, y + 1, name=f"C{len(actors)}")
            return 1
        if kind < 0.85:
            for dx in (0, 1):
                add(rng.choice(row_house) if isinstance(row_house, list) else row_house, x + dx + 1, y + 1, name=f"C{len(actors)}")
            return 2
        if kind < 0.95:
            for dy in (0, 1):
                add(rng.choice(["v05", "v06", "v07"]), x + 1, y + dy + 1, name=f"C{len(actors)}")
            return 2
        for dx in (0, 1):
            for dy in (0, 1):
                add(rng.choice(["v08", "v09", "v10", "v11"]), x + dx + 1, y + dy + 1, name=f"C{len(actors)}")
        return 4

    # A city along a river: blocks of buildings on a street grid behind the bank.
    # A block is 2 x 2 cells with a one-cell street on every side, so units can always get through.
    strip = data.get("strip")
    if strip:
        # Rows of buildings two cells deep with a street between rows, and a cross street every seventh column
        houses = 0
        for y in range(*strip["rows"]):
            depth = strip["depth"] if strip["deep"][0] <= y <= strip["deep"][1] else strip["shallow"]
            east = bank(y) - 2
            for x in range(east - 1, east - depth, -1):
                # Three plots, then a cross street
                if x % 7 not in (1, 3, 5):
                    continue
                # The western edge is ragged, and a plot is left open here and there
                if (east - x > depth - 7 and rng.random() < 0.4) or rng.random() < 0.04:
                    continue
                houses += block(x, y)

        # Scattered houses on the outskirts
        outskirts = 0
        for _ in range(20000):
            if outskirts >= strip["outskirts"]:
                break
            y = round(rng.uniform(*strip["outskirts_rows"]))
            x = round(bank(y) - 34 - abs(rng.gauss(0, 8)))
            if (x, y) not in taken and reserve(x, y, 3, 3, 0):
                add(rng.choice(HOUSES), x + 1, y + 1, name=f"C{len(actors)}")
                outskirts += 1

        print(f"{battle}: city buildings: {houses}, outskirts: {outskirts}")

    # Towns: the same street grid in a box around a centre; the edge is ragged
    towns = data.get("towns")
    if towns:
        total = 0
        for name, cx, cy, tw, th in towns["at"]:
            houses = 0
            for y in range(cy - th // 2, cy + (th + 1) // 2, 3):
                for x in range(cx - tw // 2, cx + (tw + 1) // 2):
                    if x % 7 not in (1, 3, 5):
                        continue
                    edge = min(x - (cx - tw // 2), cx + (tw + 1) // 2 - 1 - x) < 3 or y in (cy - th // 2, cy - th // 2 + 3 * ((th - 1) // 3))
                    if (edge and tw > 8 and rng.random() < 0.15) or rng.random() < 0.04:
                        continue
                    houses += block(x, y)
            total += houses
            print(f"{battle}: {name}: {houses} buildings")
        print(f"{battle}: town buildings: {total}")

    # Villages elsewhere
    villages = data.get("villages")
    if villages:
        sx, sy = villages["spread"]
        # A map in another tile set names its own houses; a village may give its own number of them: [x, y, houses]
        kinds = villages.get("kinds", village_houses)
        for vx, vy, *count in villages["at"]:
            placed = 0
            for _ in range(60):
                x, y = vx + rng.randint(-sx, sx), vy + rng.randint(-sy, sy)
                if placed < (count[0] if count else villages["houses"]) and reserve(x, y, 3, 3, 0):
                    placed += 1
                    add(rng.choice(kinds), x + 1, y + 1, name=f"C{len(actors)}")

    # Minefields: a mine on every other free cell along each line, a few cells deep.
    # A field is one line ("from", "to") or several joined ("path"); its rows lie two cells apart to the south, or "across": [dx, dy]
    mines = 0
    fields = []
    for field in data.get("minefields", []):
        path = field.get("path") or [field["from"], field["to"]]
        fields += [(field, a, b) for a, b in zip(path, path[1:])]
    for field, (x1, y1), (x2, y2) in fields:
        ax, ay = field.get("across", [0, 2])
        steps = max(abs(x2 - x1), abs(y2 - y1), 1)
        for i in range(steps + 1):
            for row in range(field.get("rows", 1)):
                x, y = round(x1 + (x2 - x1) * i / steps) + row * ax, round(y1 + (y2 - y1) * i / steps) + row * ay
                if (x + y + row) % 2 == 0 and (x, y) not in taken and reserve(x, y, 1, 1, 0):
                    add(field["actor"], x + 1, y + 1, owner=field["owner"], name=f"M{len(actors)}")
                    mines += 1
    if mines:
        print(f"{battle}: mines: {mines}")

    terrain = ""
    if os.path.exists(f"{out}/terrain-actors.yaml"):
        lines = open(f"{out}/terrain-actors.yaml").read().rstrip().split("\n")
        terrain = "\n".join("\t" + line for line in lines) + "\n"

    body = "Actors:\n" + "\n".join(actors) + "\n" + terrain
    with open(f"{out}/map.yaml", "w") as f:
        f.write(header + body + FOOTER.format(rules="", text=""))

    # The same battlefield behind the menu: nobody plays, the script loops part of the battle
    if "shell" in data:
        shell = f"mods/ra/maps/{data['shell']}"
        os.makedirs(shell, exist_ok=True)
        shutil.copyfile(f"{out}/map.bin", f"{shell}/map.bin")
        header = header.replace(f"Title: {data['title']}", "Title: Historia menu").replace("Visibility: MissionSelector", "Visibility: Shellmap")
        for line in ("\t\tPlayable: True\n", "\t\tAllowBots: True\n", "\t\tBot: scripted\n", "\t\tLockSpawn: True\n", "\t\tSpawn: 1\n", "\t\tSpawn: 2\n"):
            header = header.replace(line, "")
        spawns = "".join(a + "\n" for a in actors[:len(data["spawns"])])
        with open(f"{shell}/map.yaml", "w") as f:
            f.write(header + body.replace(spawns, "") + FOOTER.format(rules=f"ra|maps/{battle}/rules.yaml, ", text=f"ra|maps/{battle}/"))


if __name__ == "__main__":
    for name in sys.argv[1:] or sorted(os.path.basename(p)[:-9] for p in glob.glob("tools/historia/*-map.json")):
        build(name)
