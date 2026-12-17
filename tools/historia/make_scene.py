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
from PIL import Image, ImageFilter

sys.path.insert(0, "tools/historia")
import terrain_view  # noqa: E402

OUT, N, HALF = "OpenRA.Web/wwwroot/scene", 256, 90  # samples across, and cells from the sword to the edge
TOP = 24.0  # the height, in cells, that 65535 stands for; 0 is TOP / 4 below the ground
# Where the sword stands, how high the hills are, how wide, and how sharp their tops are
BATTLES = {"stalingrad": (("mamayev", 0, 0), 3.0, 34, 0), "kursk": (("prokhorovka", 0, 3), 3.4, 30, 0),
           "alamein": (("aqqaqir", 4, 0), 3.2, 22, .8), "bulge": (("bastogne", 3, -3), 8.0, 26, .25)}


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


def build(battle):
    (spot, dx, dy), tall, wide, ridge = BATTLES[battle]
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
    road, rock = mask(("Road", "Bridge"), .8), mask(("Rock",), 2)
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

    rng, things = random.Random(5), []
    sample = lambda a, px, py: a[min(N - 1, max(0, int((py + HALF) / (2 * HALF) * N)))][min(N - 1, max(0, int((px + HALF) / (2 * HALF) * N)))]

    def add(px, py, size, kind):
        if abs(px) < HALF - 4 and abs(py) < HALF - 4 and sample(wet, px, py) < .2 and (kind != 2 or sample(road, px, py) < .3) and np.hypot(px, py) > 2.5:
            things.append([round(px, 1), round(py, 1), round(size, 2), kind])

    for name in ("map.yaml", "terrain-actors.yaml"):
        for kind, px, py in re.findall(r"^\t?\w+: ([\w.]+)\n(?:\t+Owner: \w+\n)?\t+Location: (\d+),(\d+)", open(f"mods/ra/maps/{battle}/{name}").read(), re.M):
            px, py = int(px) - cx + .5, int(py) - cy + .5
            if re.fullmatch(r"t\d\d|tc\d\d", kind):
                for _ in range(3 if kind.startswith("tc") else 2 if battle == "bulge" else 4):
                    add(px + rng.gauss(.5, 1.5), py + rng.gauss(.5, 1.5), rng.uniform(.7, 1.35), 2)
            elif kind == "rushouse":
                add(px, py, rng.uniform(1.5, 3.4), 0)
            elif kind.startswith("lm."):
                add(px, py, 4.2, 0)
            elif re.fullmatch(r"v\d\d", kind):
                add(px, py, rng.uniform(.85, 1.2), 1)
    json.dump({"focus": [cx, cy], "half": HALF, "size": N, "top": TOP, "things": things}, open(f"{OUT}/{battle}.json", "w"), separators=(",", ":"))
    print(f"{battle}: {len(things)} houses and trees, sword at {cx},{cy}")


os.makedirs(OUT, exist_ok=True)
for name in sys.argv[1:] or BATTLES:
    build(name)
