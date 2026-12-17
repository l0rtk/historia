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


def slate(r, g, b):
    """Red Alert's red panels and buttons become dark slate; greys stay as they are."""
    if r - max(g, b) < 18:
        return r, g, b
    lum = 0.5 * r + 0.3 * g + 0.2 * b
    return int(lum * 0.42 + 14), int(lum * 0.50 + 18), int(lum * 0.58 + 22)


def reskin():
    # dialog.png is a palette image: recolour the palette. Running this twice changes nothing.
    im = Image.open("mods/ra/uibits/dialog.png")
    pal = im.getpalette()
    for i in range(0, len(pal), 3):
        pal[i:i + 3] = slate(*pal[i:i + 3])
    im.putpalette(pal)
    im.save("mods/ra/uibits/dialog.png")

    # sidebar.png: the two "radar offline" faction emblems (Allied eagle, hammer and sickle) become the compass rose,
    # and the red and blue strips become slate
    im = Image.open("mods/ra/uibits/sidebar.png").convert("RGBA")
    px = im.load()
    for y in range(im.height):
        for x in range(290):
            r, g, b, a = px[x, y]
            px[x, y] = (*slate(r, g, b), a)
    d = ImageDraw.Draw(im)
    for top in (67, 290):
        d.rectangle([290, top, 511, top + 221], fill=(12, 15, 17, 255))
        for k in range(1, 6):
            d.line([290 + k * 37, top, 290 + k * 37, top + 221], fill=(30, 36, 40, 255))
            d.line([290, top + k * 37, 511, top + k * 37], fill=(30, 36, 40, 255))
        rose(d, 401, top + 111, 62)
    im.save("mods/ra/uibits/sidebar.png")


reskin()


def packaging():
    """Installer and desktop icons for the ra mod."""
    for size in (16, 24, 32, 48, 64, 128, 256, 512, 1024):
        icon(size).save(f"packaging/artwork/ra_{size}x{size}.png")
    points = []
    for k in range(8):
        a = -math.pi / 2 + k * math.pi / 4
        r = 46 if k % 2 == 0 else 24
        points.append((50 + math.cos(a) * r, 50 + math.sin(a) * r))
        b = a + math.pi / 8
        points.append((50 + math.cos(b) * 7, 50 + math.sin(b) * 7))
    path = " ".join(f"{x:.1f},{y:.1f}" for x, y in points)
    open("packaging/artwork/ra_scalable.svg", "w").write(
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100">'
        '<circle cx="50" cy="50" r="49" fill="#1c2226"/>'
        '<circle cx="50" cy="50" r="42" fill="none" stroke="#c9a45c" stroke-width="2.5"/>'
        f'<polygon points="{path}" fill="#c9a45c" stroke="#101315" stroke-width="1"/>'
        '<circle cx="50" cy="50" r="3" fill="#101315"/></svg>\n')


packaging()


def macos_background(scale):
    """The disk image window on macOS: two light panels on a dark field of faint compass roses."""
    s = scale * 4
    im = Image.new("RGBA", (640 * s, 480 * s), (10, 12, 14, 255))
    faint = Image.new("RGBA", im.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(faint)
    for row in range(3):
        for col in range(4):
            rose(d, (95 + col * 152 + (row % 2) * 40) * s, (85 + row * 158) * s, 44 * s)
    faint.putalpha(faint.getchannel("A").point(lambda a: a // 9))
    im.alpha_composite(faint)
    d = ImageDraw.Draw(im)
    d.rounded_rectangle([73 * s, 58 * s, 567 * s, 188 * s], radius=20 * s, fill=(168, 170, 166, 255), outline=BRASS_DARK, width=2 * s)
    d.polygon([(297 * s, 197 * s), (343 * s, 197 * s), (320 * s, 236 * s)], fill=BRASS_DARK)
    d.rounded_rectangle([251 * s, 247 * s, 388 * s, 376 * s], radius=20 * s, fill=(168, 170, 166, 255), outline=BRASS_DARK, width=2 * s)
    return im.resize((640 * scale, 480 * scale), Image.LANCZOS)


macos_background(1).save("packaging/artwork/macos-background.png")
macos_background(2).save("packaging/artwork/macos-background-2x.png")


def battle_flags():
    """Owner markers shown in tooltips during a battle (30 x 15 in glyphs.png, also at 2x and 3x).
    Germany: the black-and-white cross painted on its vehicles in 1942, on field grey. Romania (in the slot of
    the unused "france" faction): its blue, yellow and red flag. The USSR keeps the game's Soviet flag.
    Britain is the game's "england" marker, the Union Flag, which was the same in the 1940s.
    Italy (in the slot once drawn for "spain", named "italy" in chrome.yaml): the green, white and red flag of
    the Kingdom of Italy with the arms of Savoy, a white cross on red in a blue border, as flown until 1946."""
    for name, s in (("glyphs.png", 1), ("glyphs-2x.png", 2), ("glyphs-3x.png", 3)):
        im = Image.open("mods/ra/uibits/" + name).convert("RGBA")
        d = ImageDraw.Draw(im)
        x, y, w, h = 226 * s, 65 * s, 30 * s, 15 * s
        d.rectangle([x, y, x + w - 1, y + h - 1], fill=(92, 98, 100, 255))
        cx, cy, arm, half = x + w // 2, y + h // 2, 6 * s, max(1, int(1.5 * s))
        for grow, colour in ((s, (255, 255, 255, 255)), (0, (0, 0, 0, 255))):
            d.rectangle([cx - arm - grow, cy - half - grow, cx + arm + grow - 1, cy + half + grow - 1], fill=colour)
            d.rectangle([cx - half - grow, cy - arm - grow, cx + half + grow - 1, cy + arm + grow - 1], fill=colour)
        x, y = 226 * s, 81 * s
        for i, colour in enumerate(((0, 43, 127, 255), (252, 209, 22, 255), (206, 17, 38, 255))):
            d.rectangle([x + i * w // 3, y, x + (i + 1) * w // 3 - 1, y + h - 1], fill=colour)
        x, y = 226 * s, 97 * s
        for i, colour in enumerate(((0, 140, 69, 255), (244, 245, 240, 255), (205, 33, 42, 255))):
            d.rectangle([x + i * w // 3, y, x + (i + 1) * w // 3 - 1, y + h - 1], fill=colour)
        # The shield of Savoy in the white stripe: 6 x 7 at the smallest size
        sx, sy = x + 12 * s, y + 4 * s
        d.rectangle([sx, sy, sx + 6 * s - 1, sy + 7 * s - 1], fill=(0, 82, 165, 255))
        d.rectangle([sx + s, sy + s, sx + 5 * s - 1, sy + 6 * s - 1], fill=(205, 33, 42, 255))
        d.rectangle([sx + 2 * s, sy + s, sx + 4 * s - 1, sy + 6 * s - 1], fill=(255, 255, 255, 255))
        d.rectangle([sx + s, sy + 3 * s, sx + 5 * s - 1, sy + 4 * s - 1], fill=(255, 255, 255, 255))
        im.save("mods/ra/uibits/" + name)


battle_flags()


def soviet_flag():
    """The "russia" slot showed the 1954 Russian republic flag (blue bar at the hoist). In 1942 the USSR flew
    a plain red flag with the gold emblem, so the bar becomes red. Running this twice changes nothing."""
    for name, s in (("glyphs.png", 1), ("glyphs-2x.png", 2), ("glyphs-3x.png", 3)):
        im = Image.open("mods/ra/uibits/" + name).convert("RGBA")
        px = im.load()
        for x in range(226 * s, 256 * s):
            for y in range(161 * s, 176 * s):
                r, g, b, a = px[x, y]
                if b > r:
                    px[x, y] = (204, 0, 0, a)
        im.save("mods/ra/uibits/" + name)


soviet_flag()


def modern_skin():
    """A flat skin over Red Alert's bevelled one: dark glass panels with a thin line, flat buttons that light up
    in brass. Every panel and button the layouts name is found in chrome.yaml and repainted where it sits."""
    import re

    glass, line, brass = (20, 27, 35, 232), (62, 75, 89, 255), (201, 164, 92, 255)
    states = {
        "normal": ((38, 48, 59, 255), line),
        "hover": ((48, 60, 73, 255), brass),
        "pressed": ((24, 31, 39, 255), (78, 90, 104, 255)),
        "disabled": ((28, 35, 43, 255), (40, 50, 60, 255)),
        "highlighted": ((54, 64, 70, 255), brass),
        "highlighted-pressed": ((34, 42, 48, 255), brass),
        "input-hover": ((24, 31, 39, 255), brass),
        "panel": (glass, line),
    }

    def state_of(name):
        if name in ("dialog4", "dialog5"):
            return "panel"
        if name.startswith("checkbox") or name.startswith("textfield"):
            return "disabled" if "disabled" in name else "input-hover"
        if "disabled" in name:
            return "disabled"
        if "highlighted" in name:
            return "highlighted-pressed" if "pressed" in name else "highlighted"
        if "pressed" in name:
            return "pressed"
        return "hover" if "hover" in name else "normal"

    images = {n: Image.open("mods/ra/uibits/" + n).convert("RGBA") for n in ("dialog.png", "sidebar.png")}
    parent = {"^Dialog": "dialog.png", "^Sidebar": "sidebar.png"}

    def box(im, x, y, w, h, fill, edge):
        d = ImageDraw.Draw(im)
        im.paste((0, 0, 0, 0), (x, y, x + w, y + h))
        d.rectangle([x, y, x + w - 1, y + h - 1], fill=fill, outline=edge)

    for block in re.split(r"\n(?=\S)", open("mods/ra/chrome.yaml").read()):
        name = block.split(":", 1)[0]
        inherits = re.search(r"Inherits: (\S+)", block)
        region = re.search(r"PanelRegion: (.*)", block)
        if not inherits or inherits.group(1) not in parent or not region or name == "loadscreen-stripe":
            continue
        im = images[parent[inherits.group(1)]]
        x, y, l, t, w, h, r, b = (int(v) for v in region.group(1).split(","))
        if name == "mainmenu-border":
            im.paste((0, 0, 0, 0), (x, y, x + l + w + r, y + t + h + b))
            continue
        fill, edge = states[state_of(name)]
        box(im, x, y, l + w + r, t + h + b, fill, edge)

    # Dialog windows: glass with a line round the outside
    im = images["dialog.png"]
    d = ImageDraw.Draw(im)
    for x, y, w, h in ((1, 1, 480, 480), (483, 1, 18, 190), (1, 483, 189, 18), (192, 483, 18, 18)):
        im.paste(glass, (x, y, x + w, y + h))
    d.line([483, 1, 483, 190], fill=line)                      # left border, outer edge
    d.line([500, 1, 500, 190], fill=line)                      # right
    d.line([1, 483, 189, 483], fill=line)                      # top
    d.line([1, 500, 189, 500], fill=line)                      # bottom
    d.line([192, 483, 209, 483], fill=line)                    # corners: top edges
    d.line([192, 500, 209, 500], fill=line)                    # bottom edges
    d.line([192, 483, 192, 500], fill=line)                    # left edges
    d.line([209, 483, 209, 500], fill=line)                    # right edges

    # In a battle: the minimap panel and the command bar lose their metal frames
    im = images["sidebar.png"]
    d = ImageDraw.Draw(im)
    for x, y, w, h in ((0, 185, 238, 287), (0, 472, 238, 40), (0, 176, 238, 8), (0, 0, 434, 44)):
        im.paste((0, 0, 0, 0), (x, y, x + w, y + h))
    d.rectangle([0, 185, 237, 471], fill=glass, outline=line)   # minimap panel
    d.rectangle([0, 472, 237, 511], fill=glass, outline=line)   # its lower part while watching a replay
    d.rectangle([0, 176, 237, 183], fill=glass)
    d.line([0, 183, 237, 183], fill=line)
    d.rectangle([0, 0, 433, 43], fill=glass, outline=line)      # command bar

    for n, im in images.items():
        im.save("mods/ra/uibits/" + n)


modern_skin()


def usa_marker():
    """The USA's owner marker: the white star painted on American vehicles in 1944, on olive drab.
    It takes the slot of the unused "turkey" flag (the "usa" faction in chrome.yaml)."""
    for name, s in (("glyphs.png", 1), ("glyphs-2x.png", 2), ("glyphs-3x.png", 3)):
        im = Image.open("mods/ra/uibits/" + name).convert("RGBA")
        x, y, w, h = 226 * s, 113 * s, 30 * s, 15 * s
        big = Image.new("RGBA", (w * 4, h * 4), (74, 83, 52, 255))
        d = ImageDraw.Draw(big)
        cx, cy, r = w * 2, h * 2 + s, h * 2 - 3 * s
        points = []
        for k in range(10):
            a = -math.pi / 2 + k * math.pi / 5
            rr = r if k % 2 == 0 else r * 0.4
            points.append((cx + math.cos(a) * rr, cy + math.sin(a) * rr))
        d.polygon(points, fill=(255, 255, 255, 255))
        im.paste(big.resize((w, h), Image.LANCZOS), (x, y))
        im.save("mods/ra/uibits/" + name)


usa_marker()
