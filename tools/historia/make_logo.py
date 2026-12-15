#!/usr/bin/env python3
"""Draws the Historia logo, load screen and icons. Run from the repo root: python3 tools/historia/make_logo.py"""
import math
from PIL import Image, ImageDraw, ImageFont

BRASS = (201, 164, 92, 255)
BRASS_DARK = (128, 98, 44, 255)
PAPER = (232, 234, 228, 255)
INK = (16, 19, 21, 255)
BAND = (28, 34, 38, 255)
FONT = "mods/common/FreeSansBold.ttf"


def rose(d, cx, cy, r):
    """An eight-point compass rose inside a double ring."""
    d.ellipse([cx - r, cy - r, cx + r, cy + r], outline=INK, width=max(2, r // 9))
    d.ellipse([cx - r, cy - r, cx + r, cy + r], outline=BRASS, width=max(1, r // 22))
    d.ellipse([cx - r * .8, cy - r * .8, cx + r * .8, cy + r * .8], outline=BRASS_DARK, width=max(1, r // 40))
    for k in range(4):  # short diagonal points
        a = math.pi / 4 + k * math.pi / 2
        tip = (cx + math.cos(a) * r * .62, cy + math.sin(a) * r * .62)
        for s, col in ((1, PAPER), (-1, (150, 154, 150, 255))):
            b = a + s * math.pi / 2
            side = (cx + math.cos(b) * r * .11, cy + math.sin(b) * r * .11)
            d.polygon([(cx, cy), side, tip], fill=col, outline=INK)
    for k in range(4):  # long cardinal points
        a = -math.pi / 2 + k * math.pi / 2
        tip = (cx + math.cos(a) * r * 1.08, cy + math.sin(a) * r * 1.08)
        for s, col in ((1, BRASS), (-1, BRASS_DARK)):
            b = a + s * math.pi / 2
            side = (cx + math.cos(b) * r * .16, cy + math.sin(b) * r * .16)
            d.polygon([(cx, cy), side, tip], fill=col, outline=INK)
    d.ellipse([cx - r * .07, cy - r * .07, cx + r * .07, cy + r * .07], fill=INK)


def spaced(d, text, cx, y, font, gap, fill):
    widths = [d.textlength(c, font=font) for c in text]
    x = cx - (sum(widths) + gap * (len(text) - 1)) / 2
    for c, w in zip(text, widths):
        d.text((x, y), c, font=font, fill=fill, stroke_width=max(2, font.size // 12), stroke_fill=INK)
        x += w + gap


def loadscreen(scale):
    """Left 256x256: the logo. Right: the stripe the engine stretches across the screen."""
    s = scale
    im = Image.new("RGBA", (512 * s, 256 * s), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    rose(d, 128 * s, 100 * s, 78 * s)
    spaced(d, "HISTORIA", 128 * s, 200 * s, ImageFont.truetype(FONT, 34 * s), 5 * s, PAPER)
    d.rectangle([258 * s, 65 * s, 512 * s, 192 * s], fill=BAND)
    for y in (65, 190):
        d.rectangle([258 * s, y * s, 512 * s, (y + 2) * s], fill=BRASS_DARK)
    return im


def icon(size):
    big = Image.new("RGBA", (size * 4, size * 4), (0, 0, 0, 0))
    d = ImageDraw.Draw(big)
    d.ellipse([2, 2, size * 4 - 3, size * 4 - 3], fill=BAND)
    rose(d, size * 2, size * 2, int(size * 1.62))
    return big.resize((size, size), Image.LANCZOS)


big = loadscreen(8)
for name, size in (("loadscreen.png", (512, 256)), ("loadscreen-2x.png", (1024, 512)), ("loadscreen-3x.png", (2048, 1024))):
    big.resize(size, Image.LANCZOS).save("mods/ra/uibits/" + name)
for name, size in (("mods/ra/icon.png", 32), ("mods/ra/icon-2x.png", 64), ("mods/ra/icon-3x.png", 96), ("OpenRA.Web/wwwroot/icon.png", 96)):
    icon(size).save(name)
