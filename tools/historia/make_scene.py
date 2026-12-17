#!/usr/bin/env python3
"""Builds the landing page's 3D battlefields: OpenRA.Web/wwwroot/scene/<battle>.bin and .json.

Rivers, roads, houses and trees stand where they stand on the battle's map; the hills are drawn by this script
(the game's maps are flat). The .bin holds N x N samples of a square around the sword: height (16 bit), then
water and road (8 bit each). The .json lists houses and trees as [x, y, size, kind], measured from the sword.
Run from the repository root after changing a map:  python3 tools/historia/make_scene.py   (needs numpy)"""
import json
import os
import random
import re
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

sys.path.insert(0, "tools/historia")
import terrain_view  # noqa: E402

chance = random.Random(5)
OUT, N, HALF = "OpenRA.Web/wwwroot/scene", 256, 90  # samples across, and cells from the sword to the edge
TOP = 24.0  # the height, in cells, that 65535 stands for; 0 is TOP / 4 below the ground
# Where the sword stands, how high the hills are, how wide, and how sharp their tops are
BATTLES = {"normandy": (None, 3.0, 30, 0), "alamein": (("aqqaqir", 4, 0), 3.2, 22, .8), "bulge": (("bastogne", 3, -3), 8.0, 26, .25)}


def noise(x, y, size, seed):
    """Smooth hills between -1 and 1."""
    rng = np.random.default_rng(seed)
    g = rng.uniform(-1, 1, (64, 64))
    u, v = x / size + 20.3, y / size + 20.7
    i, j = np.floor(u).astype(int), np.floor(v).astype(int)
    f, h = u - i, v - j
    f, h = f * f * f * (f * (f * 6 - 15) + 10), h * h * h * (h * (h * 6 - 15) + 10)
    at = lambda a, b: g[(j + b) % 64, (i + a) % 64]
    return (at(0, 0) * (1 - f) + at(1, 0) * f) * (1 - h) + (at(0, 1) * (1 - f) + at(1, 1) * f) * h


# Normandy has no game map yet, so its land is drawn here. Places are kilometres east and north of Caen, from
# reports/Normandy battle game accuracy.md; coast and rivers between them are drawn by eye, and the armies' lines are
# estimates from the dated places in that report: scenery, not a map to learn from.
KM, HERE = 1.25, (-30, 3)  # kilometres in a cell, and where the sword stands: inland of Omaha, south of Bayeux
COAST = [(-101, 22), (-108, 38), (-114, 56), (-104, 57), (-91, 52), (-78, 56), (-65, 55), (-64, 46), (-67, 38), (-61, 30), (-59, 25), (-60, 19), (-57, 15),
         (-53, 16), (-51, 23), (-45, 25), (-37, 21.500), (-28, 19), (-19, 18.500), (-12, 18), (-4, 17), (3, 14), (8, 12), (18, 13), (32, 20), (43, 27), (60, 27),
         (140, 10), (140, -140), (-84, -140), (-76, -57), (-88, -50), (-90, -36), (-92, -15), (-95, 6)]
RIVERS = [[(8, 13), (6, 7), (0, 0), (-3, -8), (-8, -22), (0, -36), (16, -46)], [(-55, 18), (-56, 5), (-56, -2), (-53, -7), (-51, -23), (-40, -38)], [(-59, 17), (-66, 16), (-78, 21), (-84, 30)]]
ROADS = [[(-91, 49), (-80, 38), (-69, 25), (-64, 14), (-54, 15), (-25, 11), (0, 0), (12, -32), (25, -48)], [(-25, 11), (-42, -4), (-53, -7), (-78, -15), (-73, -55)], [(0, 0), (-21, -11), (-38, -38)], [(0, 0), (8, 11)], [(-25, 11), (-15, 17)]]
TOWNS = [(0, 0, 46, 9), (-25, 11, 16, 5), (-53, -7, 18, 5), (-64, 14, 14, 3), (-91, 48, 30, 5), (12, -32, 18, 4), (-21, -11, 9, 3), (-69, 25, 8, 3), (-37, 19, 6, 3), (-28, 17.500, 7, 2), (-15, 16, 7, 3), (-6, 16, 7, 3), (6, 10, 8, 3),
         (-78, -15, 14, 4), (-32, -10, 6, 3), (-46, 8, 5, 3), (-12, 4, 5, 3), (-38, -38, 12, 4)]
LINES = [  # side, how many units, and (day, strength, from east, north, to east, north)
    (0, 14, [(0, .4, -62, 26, -61, 22), (6, .8, -69, 28, -65, 15), (12, 1, -94, 20, -68, 14), (25, 1, -95, 11, -66, 11), (48, 1, -88, 6, -62, -2), (53, 1, -80, -14, -60, -14), (56, 1, -74, -46, -56, -30), (63, 1, -52, -62, -40, -54), (70, 1, 4, -60, 18, -58), (76, 1, 18, -54, 34, -48)]),
    (0, 8, [(3, .3, -72, 32, -68, 32), (12, 1, -86, 32, -70, 38), (17, 1, -92, 43, -78, 46), (20, 1, -92, 47, -87, 47), (27, .3, -90, 46, -86, 46)]),
    (0, 14, [(0, .5, -39, 20.500, -34, 19), (2, .7, -44, 17, -32, 14), (6, 1, -47, 7, -32, 1), (25, 1, -47, 0, -33, -6), (43, 1, -57, -4, -36, -8), (56, 1, -50, -26, -34, -22), (63, 1, -40, -42, -26, -36), (70, 1, -20, -48, -6, -44), (76, 1, 0, -50, 12, -50)]),
    (0, 12, [(0, .6, -19, 16, -12, 14), (2, .8, -27, 12, -12, 8), (6, 1, -29, 1, -14, 3), (25, 1, -29, -6, -13, -3), (48, 1, -29, -10, -11, -6), (63, 1, -26, -28, -10, -18), (70, 1, -14, -38, 0, -32), (76, 1, -2, -46, 10, -42)]),
    (0, 10, [(0, .6, -10, 13, -3, 11), (6, 1, -12, 6, -4, 7), (25, 1, -11, 3, -4, 4), (33, 1, -6, -1, 0, 2), (48, 1, -6, -6, 3, -7), (63, 1, -4, -14, 6, -15), (70, 1, 4, -30, 14, -31), (76, 1, 16, -36, 30, -37)]),
    (0, 10, [(0, .6, 2, 9, 8, 7), (6, 1, 0, 7, 11, 6), (33, 1, 2, 4, 11, 4), (45, 1, 5, -6, 12, -3), (63, 1, 8, -9, 16, -5), (70, 1, 16, -22, 24, -14), (76, 1, 28, -30, 38, -20)]),
    (0, 30, [(0, 1, -62, 34, 14, 26), (76, 1, -62, 34, 14, 26)]),
    (1, 9, [(0, .8, -76, 31, -66, 35), (6, 1, -82, 36, -72, 40), (12, 1, -92, 42, -76, 47), (19, 1, -94, 52, -84, 52), (21, .01, -94, 53, -84, 53)]),
    (1, 14, [(0, .7, -80, 20, -69, 9), (6, 1, -86, 13, -66, 8), (25, 1, -93, 4, -66, 4), (48, 1, -88, -1, -62, -10), (53, .7, -78, -28, -60, -26), (56, .6, -64, -48, -52, -42), (63, .7, -46, -52, -36, -48), (70, .7, -2, -54, 14, -52), (76, .2, 22, -46, 28, -44)]),
    (1, 14, [(0, .8, -46, 13, -30, 11), (2, .8, -46, 8, -30, 6), (6, 1, -49, -2, -33, -7), (25, 1, -49, -8, -33, -14), (43, 1, -57, -12, -37, -16), (56, .8, -46, -36, -32, -32), (63, .8, -32, -50, -20, -44), (70, .6, -6, -52, 6, -46), (76, .2, 24, -43, 30, -41)]),
    (1, 22, [(0, .5, -18, 7, 8, 1), (6, 1, -27, -7, 9, 0), (25, 1, -27, -14, 7, -2), (33, 1, -23, -14, 9, -5), (48, 1, -27, -18, 11, -14), (63, .8, -22, -36, 10, -23), (70, .6, 4, -40, 20, -38), (76, .2, 29, -40, 35, -39)]),
    (1, 8, [(0, .8, 15, 8, 18, 0), (33, 1, 17, 7, 18, -2), (63, 1, 21, 5, 23, -8), (70, 1, 32, -4, 34, -14), (76, 1, 46, -4, 48, -20)])]


def cell(east, north):
    """Cells from the sword, to the right and down."""
    return (east - HERE[0]) / KM, (HERE[1] - north) / KM


def normandy():
    """What the game's files give for the other battles: a land mask, rivers, roads, houses, hedges and the armies."""
    size = N * 4

    def drawn(lines, width, fill=None):
        im = Image.new("L", (size, size))
        d = ImageDraw.Draw(im)
        at = lambda p: tuple((v + HALF) / (2 * HALF) * size for v in cell(*p))
        if fill:
            d.polygon([at(p) for p in fill], fill=255)
        for line in lines:
            d.line([at(p) for p in line], fill=255, width=round(width / (2 * HALF) * size), joint="curve")
        return im

    blur = lambda im, cells: np.asarray(im.filter(ImageFilter.GaussianBlur(cells / (2 * HALF) * size)).resize((N, N), Image.BOX)).astype(float) / 255
    land, river = drawn([], 1, COAST), drawn(RIVERS, 1.500)
    wet = Image.fromarray(np.maximum(255 - np.asarray(land), np.asarray(river)))
    rng, things = random.Random(11), []
    for east, north, houses, across in TOWNS:
        x, y = cell(east, north)
        spots = []
        for _ in range(4000):
            px, py = x + rng.gauss(0, across / 2.2), y + rng.gauss(0, across / 2.2)
            if len(spots) < houses and all(abs(px - a) > 1.65 or abs(py - b) > 1.65 for a, b in spots):
                spots.append((px, py))
        for px, py in spots:
            tall = houses > 15 and rng.random() < .35
            things.append((px, py, rng.uniform(1.3, 2.2) if tall else rng.uniform(.8, 1), 0 if tall else 1))
    # The bocage: small fields with hedges and trees along every edge
    for a in range(-13, 14):
        for b in range(-90, 91, 2):
            for px, py in ((a * 8 + noise_at(a, b) * 1.2, b), (b, a * 8 + noise_at(b, a) * 1.2)):
                x, y = px * .94 - py * .34, px * .34 + py * .94
                if rng.random() < .62:
                    things.append((x, y, rng.uniform(.75, 1.1), 2))
    for row, north in enumerate((27, 33, 40)):
        for i in range(13 - row * 2):
            x, y = cell(-60 + row * 6 + i * 6.200, north + (i % 2) * 1.500)
            things.append((x, y, 1.15 - row * .05, 3))
    groups = [{"side": side, "count": count, "ships": side == 0 and count == 30,
               "keys": [[day, *(round(v - 1, 2) for v in cell(a, b)), strength, *(round(v - 1, 2) for v in cell(c, d))] for day, strength, a, b, c, d in keys]} for side, count, keys in LINES]
    book = {"start": [1944, 6, 6], "last": 76, "reach": 5, "sharpness": 2, "chapters": [{"from": 0}], "groups": groups}
    return blur(wet, .5), blur(wet, 4), blur(drawn(ROADS, 1.300), .4), things, book


def noise_at(a, b):
    return float(noise(np.array([[a * 3.1]]), np.array([[b * .23]]), 1, 4)[0, 0])


def build(battle):
    place, tall, wide, ridge = BATTLES[battle]
    if battle == "normandy":
        return finish(battle, 0, 0, *normandy()[:3], None, *normandy()[3:])
    spot, dx, dy = place
    place = next(p for k, p in json.load(open(f"OpenRA.Web/wwwroot/book/{battle}.json"))["places"].items() if spot in k)
    cx, cy = place["x"] + dx, place["y"] + dy
    w, h, grid = terrain_view.terrain(f"mods/ra/maps/{battle}")

    def mask(kinds, blur):
        im = Image.new("L", (w, h))
        im.putdata([255 if grid[x][y] in kinds else 0 for y in range(h) for x in range(w)])
        a = np.pad(np.asarray(im), HALF, mode="edge")  # past the map's edge, what was at the edge goes on
        im = Image.fromarray(a[cy:cy + 2 * HALF, cx:cx + 2 * HALF]).resize((N * 2, N * 2), Image.BICUBIC).filter(ImageFilter.GaussianBlur(blur * 2))
        return np.asarray(im.resize((N, N), Image.BOX)).astype(float) / 255

    water, banks = mask(("Water", "River", "Bridge"), 1.2), mask(("Water", "River", "Bridge"), 5)
    things = []
    for name in ("map.yaml", "terrain-actors.yaml"):
        for kind, px, py in re.findall(r"^\t?\w+: ([\w.]+)\n(?:\t+Owner: \w+\n)?\t+Location: (\d+),(\d+)", open(f"mods/ra/maps/{battle}/{name}").read(), re.M):
            px, py = int(px) - cx + .5, int(py) - cy + .5
            if re.fullmatch(r"t\d\d|tc\d\d", kind):
                for _ in range(3 if kind.startswith("tc") else 2):
                    things.append((px + chance.gauss(.5, 1.5), py + chance.gauss(.5, 1.5), chance.uniform(.7, 1.35), 2))
            elif kind.startswith("lm."):
                things.append((px, py, 4.2, 0))
            elif re.fullmatch(r"v\d\d", kind):
                things.append((px, py, chance.uniform(.85, 1.2), 1))
    finish(battle, cx, cy, water, banks, mask(("Road", "Bridge"), .8), mask(("Rock",), 2), things, None)


def finish(battle, cx, cy, water, banks, road, rock, things, book):
    _, tall, wide, ridge = BATTLES[battle]
    rock = np.zeros((N, N)) if rock is None else rock
    step = np.linspace(-HALF, HALF, N)
    x, y = np.meshgrid(step, step)
    hill = sum(noise(x + cx, y + cy, wide / 2 ** o, 7 + o) / 2 ** o for o in range(4))
    crest = 1 - 2 * np.abs(noise(x + cx, (y + cy) * 1.6, wide, 3))
    hill = hill * (1 - ridge) + crest * ridge
    far = np.clip((np.hypot(x, y) - 20) / 70, 0, 1)
    land = 1.2 + tall * (.55 + .9 * far) * (hill * .5 + .5) + rock * 1.5
    wet = np.clip((water - .35) / .3, 0, 1)
    land = land * (1 - np.clip(banks * 1.9, 0, 1)) + .5 * np.clip(banks * 1.9, 0, 1)
    land = land * (1 - wet) - .55 * wet
    land = np.clip((land + TOP / 4) / TOP, 0, 1)
    with open(f"{OUT}/{battle}.bin", "wb") as f:
        f.write((land * 65535).astype("<u2").tobytes())
        f.write((np.clip(wet, 0, 1) * 255).astype("u1").tobytes())
        f.write((np.clip(road * 1.5, 0, 1) * 255).astype("u1").tobytes())

    sample = lambda a, px, py: a[min(N - 1, max(0, int((py + HALF) / (2 * HALF) * N)))][min(N - 1, max(0, int((px + HALF) / (2 * HALF) * N)))]
    kept, homes = [], []
    for px, py, size, kind in sorted(things, key=lambda t: t[3]):
        if abs(px) > HALF - 4 or abs(py) > HALF - 4 or np.hypot(px, py) < 3.500 or (sample(wet, px, py) < .2) == (kind == 3):
            continue
        if kind == 2 and (sample(road, px, py) > .3 or any(abs(px - a) < 1.500 and abs(py - b) < 1.500 for a, b in homes)):
            continue  # no tree on a road or inside a house
        if kind < 2:
            homes.append((px, py))
        kept.append([round(px, 1), round(py, 1), round(size, 2), kind])
    things = kept
    json.dump({"focus": [cx, cy], "half": HALF, "size": N, "top": TOP, "things": things, **({"book": book} if book else {})}, open(f"{OUT}/{battle}.json", "w"), separators=(",", ":"))
    print(f"{battle}: {len(things)} houses and trees, sword at {cx},{cy}")


def whole(battle, per=3):
    """The whole map for the trial 3D view of a battle (wwwroot/look3d.js): `per` samples in a cell, in the same order."""
    _, tall, wide, ridge = BATTLES[battle]
    w, h, grid = terrain_view.terrain(f"mods/ra/maps/{battle}")

    def mask(kinds, blur):
        im = Image.new("L", (w, h))
        im.putdata([255 if grid[x][y] in kinds else 0 for y in range(h) for x in range(w)])
        return np.asarray(im.resize((w * per, h * per), Image.BICUBIC).filter(ImageFilter.GaussianBlur(blur * per))).astype(float) / 255

    water, road, rock = mask(("Water", "River"), .7), mask(("Road", "Bridge"), .45), mask(("Rock",), .5)
    x, y = np.meshgrid((np.arange(w * per) + .5) / per, (np.arange(h * per) + .5) / per)
    hill = sum(noise(x, y, wide / 2 ** o, 7 + o) / 2 ** o for o in range(4))
    land = 1.2 + tall * .8 * ((hill * (1 - ridge) + (1 - 2 * np.sqrt(noise(x, y * 1.6, wide, 3) ** 2 + .03)) * ridge) * .5 + .5) + rock * 1.2
    with open(f"{OUT}/{battle}-map.bin", "wb") as f:
        f.write(np.array([w * per, h * per, per], "<u2").tobytes())
        f.write((np.clip((land * (1 - water) + TOP / 4) / TOP, 0, 1) * 65535).astype("<u2").tobytes())
        f.write((np.clip(water, 0, 1) * 255).astype("u1").tobytes())
        f.write((np.clip(road * 1.4, 0, 1) * 255).astype("u1").tobytes())


os.makedirs(OUT, exist_ok=True)
for name in sys.argv[1:] or BATTLES:
    build(name)
if "alamein" in (sys.argv[1:] or BATTLES):
    whole("alamein")
