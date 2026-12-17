#!/usr/bin/env python3
"""Builds mods/ra/uibits/story.png: one picture per chapter of the story, as a banner (430 x 270) for the
chapter page and a thumbnail (80 x 46) for its card. A chapter with a picture in tools/historia/story-art/<key>.png
(a 430 x 270 scene from its battle) uses it; the others get a quiet placeholder.
Run from the repository root after adding a picture: python3 tools/historia/make_story_art.py"""
import math
import os
import re

from PIL import Image, ImageDraw

BANNER, THUMB = (430, 270), (80, 46)
keys = re.findall(r"^(\w+):", open("mods/ra/historia/battles.yaml").read(), flags=re.M)
sheet = Image.new("RGBA", (2048, 1024), (0, 0, 0, 0))
regions = []


def placeholder():
    im = Image.new("RGB", BANNER, (24, 31, 39))
    d = ImageDraw.Draw(im)
    for x in range(0, BANNER[0], 43):
        d.line([x, 0, x, BANNER[1]], fill=(29, 37, 46))
    for y in range(0, BANNER[1], 45):
        d.line([0, y, BANNER[0], y], fill=(29, 37, 46))
    cx, cy, r = BANNER[0] // 2, BANNER[1] // 2, 78
    d.ellipse([cx - r, cy - r, cx + r, cy + r], outline=(52, 63, 75), width=2)
    for i in range(8):
        a = math.pi / 4 * i
        long = r * (1.05 if i % 2 == 0 else 0.55)
        tip = (cx + long * math.sin(a), cy - long * math.cos(a))
        left = (cx + 9 * math.sin(a - math.pi / 2), cy - 9 * math.cos(a - math.pi / 2))
        right = (cx + 9 * math.sin(a + math.pi / 2), cy - 9 * math.cos(a + math.pi / 2))
        d.polygon([tip, left, right], fill=(44, 54, 65))
    return im


for i, key in enumerate(keys):
    path = f"tools/historia/story-art/{key}.png"
    banner = Image.open(path).convert("RGB").resize(BANNER, Image.LANCZOS) if os.path.exists(path) else placeholder()
    ImageDraw.Draw(banner).rectangle([0, 0, BANNER[0] - 1, BANNER[1] - 1], outline=(62, 75, 89))
    thumb = banner.resize(THUMB, Image.LANCZOS)
    bx, by = (i % 4) * (BANNER[0] + 2), (i // 4) * (BANNER[1] + 2)
    tx, ty = i * (THUMB[0] + 2), 3 * (BANNER[1] + 2)
    sheet.paste(banner, (bx, by))
    sheet.paste(thumb, (tx, ty))
    regions.append(f"\t\tbanner-{key}: {bx}, {by}, {BANNER[0]}, {BANNER[1]}")
    regions.append(f"\t\tthumb-{key}: {tx}, {ty}, {THUMB[0]}, {THUMB[1]}")

sheet.save("mods/ra/uibits/story.png")

# The regions live in chrome.yaml between two marker lines
chrome = open("mods/ra/chrome.yaml").read()
block = "# story-art: written by tools/historia/make_story_art.py\nstory-art:\n\tImage: story.png\n\tRegions:\n" + "\n".join(regions) + "\n# story-art end\n"
if "# story-art:" in chrome:
    chrome = re.sub(r"# story-art:.*?# story-art end\n", lambda m: block, chrome, flags=re.S)
else:
    chrome = chrome.rstrip("\n") + "\n\n" + block
open("mods/ra/chrome.yaml", "w").write(chrome)
print(f"{len(keys)} chapters, {sum(os.path.exists(f'tools/historia/story-art/{k}.png') for k in keys)} with a picture")
