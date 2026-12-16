#!/usr/bin/env python3
"""Writes mods/ra/maps/stalingrad/map.yaml (and a blank map.bin if the terrain has not been generated).

Run from the repo root:  python3 tools/historia/build_map.py
Terrain comes from the --historia-terrain utility command (map.bin, terrain-actors.yaml).
"""
import os
import random
import shutil
import struct

OUT = "mods/ra/maps/stalingrad"
SHELL = "mods/ra/maps/historia-shellmap"
W, H = 162, 178  # one-cell border around the 160 x 176 playable area

# name the script uses, actor, top-left cell (layout coordinates), footprint size
LANDMARKS = [
    ("Rynok", "lm.rynok", 141, 45, 2, 2),
    ("TractorFactory", "lm.tractor", 134, 53, 3, 3),
    ("Barrikady", "lm.barrikady", 129, 58, 3, 4),
    ("RedOctober", "lm.redoctober", 126, 63, 3, 4),
    ("MamayevKurgan", "lm.mamayev", 122, 69, 2, 3),
    ("PavlovsHouse", "lm.pavlov", 121, 76, 1, 2),
    ("CityCentre", "lm.centre", 117, 79, 2, 2),
    ("GrainElevator", "lm.elevator", 112, 84, 3, 3),
    ("Beketovka", "lm.beketovka", 103, 110, 2, 2),
    ("Pitomnik", "lm.pitomnik", 97, 77, 3, 2),
    ("Gumrak", "lm.gumrak", 103, 67, 3, 2),
    ("Kalach", "lm.kalach", 65, 80, 2, 2),
    ("Sovetsky", "lm.sovetsky", 69, 87, 2, 2),
]

# The west bank of the Volga from Rynok to Beketovka (layout cells), which the city follows
BANK = [(147, 46), (140, 56), (135, 61), (133, 66), (129, 71), (126, 78), (123, 83), (119, 86), (109, 95), (110, 111)]

HOUSES = ["v02", "v03", "v04", "v05", "v06", "v07", "v08", "v09", "v10", "v11", "rushouse", "rushouse", "rushouse", "rushouse"]

# Serafimovich, Kletskaya, Kotelnikovo, Abganerovo, Verkhne-Kumsky, Kotluban, Vertyachy, Krasnaya Sloboda, Karpovka, Surovikino
VILLAGES = [(18, 9), (37, 30), (38, 170), (96, 131), (56, 136), (102, 57), (83, 64), (136, 82), (88, 82), (20, 86)]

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
		Faction: germany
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

    taken = set()

    def reserve(x, y, w, h, margin=1):
        cells = {(cx, cy) for cx in range(x - margin, x + w + margin) for cy in range(y - margin, y + h + margin)}
        if cells & taken:
            return False
        taken.update(cells)
        return True

    # Landmarks: the script finds them by name. x, y is the top-left cell in layout coordinates.
    for name, kind, x, y, w, h in LANDMARKS:
        reserve(x, y, w, h, 2)
        add(kind, x + 1, y + 1, name=name)

    # The city: houses in a strip behind the river bank, thinning out to the west
    rng = random.Random(1942)
    for _ in range(4000):
        if sum(1 for a in actors if "\tC" in a.split("\n")[0]) >= 70:
            break
        f = rng.random() * (len(BANK) - 1)
        i = int(f)
        bx = BANK[i][0] + (BANK[i + 1][0] - BANK[i][0]) * (f - i)
        by = BANK[i][1] + (BANK[i + 1][1] - BANK[i][1]) * (f - i)
        x, y = round(bx - 3 - abs(rng.gauss(0, 4))), round(by + rng.uniform(-1, 1))
        if reserve(x, y, 2, 2):
            add(rng.choice(HOUSES), x + 1, y + 1, name=f"C{len(actors)}")

    # Villages elsewhere
    for vx, vy in VILLAGES:
        for _ in range(3):
            x, y = vx + rng.randint(-3, 3), vy + rng.randint(-3, 3)
            if reserve(x, y, 2, 2):
                add(rng.choice(HOUSES[:6]), x + 1, y + 1, name=f"C{len(actors)}")

    terrain = ""
    if os.path.exists(f"{OUT}/terrain-actors.yaml"):
        terrain = open(f"{OUT}/terrain-actors.yaml").read().rstrip() + "\n"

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
