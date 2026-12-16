#!/usr/bin/env python3
"""Writes mods/ra/maps/stalingrad/map.yaml (and a blank map.bin if the terrain has not been generated).

Run from the repo root:  python3 tools/historia/build_map.py
Terrain comes from the --historia-terrain utility command (map.bin, terrain-actors.yaml).
"""
import os
import random
import re
import shutil
import struct

import terrain_view

OUT = "mods/ra/maps/stalingrad"
SHELL = "mods/ra/maps/historia-shellmap"
W, H = 162, 178  # one-cell border around the 160 x 176 playable area

# name the script uses, actor, row of its top edge, cells between it and the river bank (None: fixed x), footprint size
LANDMARKS = [
    ("Rynok", "lm.rynok", 45, 2, 2, 2),
    ("TractorFactory", "lm.tractor", 53, 2, 3, 3),
    ("Barrikady", "lm.barrikady", 58, 2, 3, 4),
    ("RedOctober", "lm.redoctober", 63, 2, 3, 4),
    ("MamayevKurgan", "lm.mamayev", 69, 3, 2, 3),
    ("PavlovsHouse", "lm.pavlov", 76, 2, 1, 2),
    ("CityCentre", "lm.centre", 79, 4, 2, 2),
    ("GrainElevator", "lm.elevator", 84, 4, 3, 3),
    ("Beketovka", "lm.beketovka", 110, 3, 2, 2),
    ("Pitomnik", "lm.pitomnik", 77, None, 3, 2, 96),
    ("Gumrak", "lm.gumrak", 67, None, 3, 2, 104),
    ("Kalach", "lm.kalach", 89, None, 2, 2, 57),
    ("Sovetsky", "lm.sovetsky", 87, None, 2, 2, 71),
]

HOUSES = ["v02", "v03", "v04", "v05", "v06", "v07", "v08", "v09", "v10", "v11", "rushouse", "rushouse", "rushouse", "rushouse"]

# Serafimovich, Kletskaya, Kotelnikovo, Abganerovo, Verkhne-Kumsky, Kotluban, Vertyachy, Krasnaya Sloboda, Karpovka, Surovikino
VILLAGES = [(18, 9), (37, 30), (38, 170), (96, 131), (56, 136), (102, 57), (88, 60), (142, 82), (88, 82), (28, 84),
            (10, 40), (50, 40), (60, 60), (24, 62), (44, 76), (80, 100), (66, 112), (30, 110), (84, 140), (60, 160),
            (100, 150), (132, 150), (146, 110), (150, 70), (148, 36), (112, 28), (84, 30), (116, 96), (74, 86)]

HEADER = f"""MapFormat: 12

RequiresMod: ra

Title: Battle of Stalingrad

Author: Historia

Tileset: TEMPERAT

MapSize: {W},{H}

Bounds: 1,1,{W - 2},{H - 2}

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
	PlayerReference@USSR:
		Name: USSR
		Playable: True
		AllowBots: True
		LockFaction: True
		Faction: russia
		LockColor: True
		Color: D9483B
		LockSpawn: True
		Spawn: 1
		LockTeam: True
		Team: 1
		Enemies: Germany, Romania
	PlayerReference@Germany:
		Name: Germany
		Playable: True
		AllowBots: True
		LockFaction: True
		Faction: germany
		LockColor: True
		Color: 8E97A2
		LockSpawn: True
		Spawn: 2
		LockTeam: True
		Team: 2
		Allies: Romania
		Enemies: USSR
	PlayerReference@Romania:
		Name: Romania
		Bot: scripted
		Faction: france
		Color: DCB53E
		Allies: Germany
		Enemies: USSR

"""

FOOTER = """
Rules: ra|rules/campaign-rules.yaml, rules.yaml

FluentMessages: ra|fluent/lua.ftl, ra|fluent/campaign.ftl, map.ftl
"""


SHELL_FOOTER = """
Rules: ra|rules/campaign-rules.yaml, ra|maps/stalingrad/rules.yaml, rules.yaml

FluentMessages: ra|fluent/lua.ftl, ra|fluent/campaign.ftl, ra|maps/stalingrad/map.ftl
"""


def blank_bin(path):
    """All clear ground. Format: see OpenRA.Game/Map/Map.cs."""
    with open(path, "wb") as f:
        f.write(struct.pack("<BHHIII", 2, W, H, 17, 0, 17 + 3 * W * H))
        f.write(struct.pack("<HB", 255, 0) * (W * H))
        f.write(bytes(2 * W * H))


def main():
    os.makedirs(OUT, exist_ok=True)
    if not os.path.exists(f"{OUT}/map.bin"):
        blank_bin(f"{OUT}/map.bin")

    actors = []

    def add(kind, x, y, owner="Neutral", name=None, **extra):
        lines = [f"\t{name or 'A' + str(len(actors))}: {kind}", f"\t\tLocation: {x},{y}", f"\t\tOwner: {owner}"]
        lines += [f"\t\t{k}: {v}" for k, v in extra.items()]
        actors.append("\n".join(lines))

    add("mpspawn", 140, 80)
    add("mpspawn", 60, 80)

    # Cells nothing may be built on: water, shores, roads, bridges and trees (layout coordinates)
    _, _, grid = terrain_view.terrain(OUT)
    taken = {(x - 1, y - 1) for x in range(W) for y in range(H) if grid[x][y] not in ("Clear", "Rough")}
    if os.path.exists(f"{OUT}/terrain-actors.yaml"):
        for m in re.finditer(r"Location: (\d+),(\d+)", open(f"{OUT}/terrain-actors.yaml").read()):
            tx, ty = int(m.group(1)) - 1, int(m.group(2)) - 1
            taken.update({(tx + dx, ty + dy) for dx in (0, 1) for dy in (0, 1)})

    def reserve(x, y, w, h, margin=1, must=False):
        cells = {(cx, cy) for cx in range(x - margin, x + w + margin) for cy in range(y - margin, y + h + margin)}
        if cells & taken:
            if must:
                print(f"warning: landmark at {x},{y} overlaps water, a road, a tree or another building")
            else:
                return False
        taken.update(cells)
        return True

    def bank(y):
        """The first shore or water cell of the Volga going east in a row (layout coordinates)."""
        for x in range(98, 160):
            if grid[x + 1][int(y) + 1] in ("Water", "Beach"):
                return x
        return 160

    # Landmarks: the script finds them by name. Those on the river are placed from the real bank, then moved west until they fit.
    for name, kind, y, gap, w, h, *fixed in LANDMARKS:
        x = fixed[0] if gap is None else bank(y + h / 2) - gap - w
        # The nearest free spot, preferring to stay in the same row
        spots = sorted(((dx, dy) for dx in range(-12, 13) for dy in range(-6, 7)), key=lambda o: abs(o[0]) + 2.5 * abs(o[1]))
        dx, dy = next(o for o in spots if reserve(x + o[0], y + o[1], w, h, 0))
        add(kind, x + dx + 1, y + dy + 1, name=name)

    # The city: blocks of buildings on a street grid behind the river bank from Rynok to Beketovka.
    # A block is 2 x 2 cells with a one-cell street on every side, so units can always get through.
    rng = random.Random(1942)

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
                add("rushouse", x + dx + 1, y + 1, name=f"C{len(actors)}")
            return 2
        if kind < 0.95:
            for dy in (0, 1):
                add(rng.choice(["v05", "v06", "v07"]), x + 1, y + dy + 1, name=f"C{len(actors)}")
            return 2
        for dx in (0, 1):
            for dy in (0, 1):
                add(rng.choice(["v08", "v09", "v10", "v11"]), x + dx + 1, y + dy + 1, name=f"C{len(actors)}")
        return 4

    # Rows of buildings two cells deep with a street between rows, and a cross street every seventh column
    houses = 0
    for y in range(44, 114, 3):
        depth = 30 if 52 <= y <= 92 else 18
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
        if outskirts >= 70:
            break
        y = round(rng.uniform(44, 113))
        x = round(bank(y) - 34 - abs(rng.gauss(0, 8)))
        if (x, y) not in taken and reserve(x, y, 3, 3, 0):
            add(rng.choice(HOUSES), x + 1, y + 1, name=f"C{len(actors)}")
            outskirts += 1

    print(f"city buildings: {houses}, outskirts: {outskirts}")

    # Villages elsewhere
    for vx, vy in VILLAGES:
        placed = 0
        for _ in range(60):
            x, y = vx + rng.randint(-6, 6), vy + rng.randint(-5, 5)
            if placed < 10 and reserve(x, y, 3, 3, 0):
                placed += 1
                add(rng.choice(HOUSES[:6]), x + 1, y + 1, name=f"C{len(actors)}")

    terrain = ""
    if os.path.exists(f"{OUT}/terrain-actors.yaml"):
        lines = open(f"{OUT}/terrain-actors.yaml").read().rstrip().split("\n")
        terrain = "\n".join("\t" + line for line in lines) + "\n"

    body = "Actors:\n" + "\n".join(actors) + "\n" + terrain
    with open(f"{OUT}/map.yaml", "w") as f:
        f.write(HEADER + body + FOOTER)

    # The same battlefield behind the menu: nobody plays, the script loops the city fight
    os.makedirs(SHELL, exist_ok=True)
    shutil.copyfile(f"{OUT}/map.bin", f"{SHELL}/map.bin")
    header = HEADER.replace("Title: Battle of Stalingrad", "Title: Historia menu").replace("Visibility: MissionSelector", "Visibility: Shellmap")
    for line in ("\t\tPlayable: True\n", "\t\tAllowBots: True\n", "\t\tBot: scripted\n", "\t\tLockSpawn: True\n", "\t\tSpawn: 1\n", "\t\tSpawn: 2\n"):
        header = header.replace(line, "")
    with open(f"{SHELL}/map.yaml", "w") as f:
        f.write(header + body.replace(actors[0] + "\n" + actors[1] + "\n", "") + SHELL_FOOTER)


main()
