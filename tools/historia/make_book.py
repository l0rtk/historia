#!/usr/bin/env python3
"""Builds the reading book of each battle for the web page: OpenRA.Web/wwwroot/book/<battle>.json and .png.

Everything the book shares with the game comes from the game's own files, so the two cannot disagree:
the calendar, the armies' positions by day and the dated events from <battle>.lua, chapter titles, summaries,
events and place names from map.ftl / map.ka.ftl, places from rules.yaml and map.yaml, the map from map.bin.
The longer text is written in tools/historia/book/<battle>.json. In it, [words](place:key) points at a place on
the map and [words](day:12.5) at a day of the calendar.
Run from the repository root after changing any of these:  python3 tools/historia/make_book.py"""
import json
import os
import re
import sys

from PIL import Image, ImageChops, ImageFilter

sys.path.insert(0, "tools/historia")
import terrain_view  # noqa: E402

OUT = "OpenRA.Web/wwwroot/book"
SCALE = 7  # picture pixels for one map cell
NAMES = {"stalingrad": {"en": ["USSR", "Axis"], "ka": ["სსრკ", "ღერძი"]}, "kursk": {"en": ["USSR", "Germany"], "ka": ["სსრკ", "გერმანია"]},
         "alamein": {"en": ["Britain", "Axis"], "ka": ["ბრიტანეთი", "ღერძი"]},
         "bulge": {"en": ["Allies", "Germany"], "ka": ["მოკავშირეები", "გერმანია"]}}


def lua_table(source, name):
    """Reads one top-level table of constants out of a battle script."""
    start = re.search(r"^%s\s*=\s*" % name, source, re.M).end()
    tokens = re.compile(r'\s+|--[^\n]*|(?P<s>"[^"]*")|(?P<n>-?\d+(?:\.\d+)?)|(?P<w>[A-Za-z_]\w*)|(?P<p>[{}\[\]=,;*/+()-])')
    position = start

    def take():
        nonlocal position
        while True:
            m = tokens.match(source, position)
            if not m:
                raise ValueError("%s: cannot read %r" % (name, source[position:position + 40]))
            position = m.end()
            if m.lastgroup:
                return m.lastgroup, m.group(m.lastgroup)

    def value(kind, text):
        if kind == "s":
            return text[1:-1]
        if kind == "n":
            return float(text)
        if kind == "w":
            return {"true": True, "false": False}.get(text, text)
        items, named = [], {}
        while True:
            kind, text = take()
            if text == "}":
                return dict(named, _=items) if named and items else named or items
            if text in ",;":
                continue
            if text == "[":
                key = value(*take())
                take()
                take()
                named[key] = value(*take())
                continue
            first = value(kind, text)
            back = position
            if kind == "w" and take()[1] == "=":
                named[first] = value(*take())
            else:
                globals_back(back)
                items.append(first)

    def globals_back(to):
        nonlocal position
        position = to

    return value(*take())


def ftl(path):
    return dict(re.findall(r"^([\w-]+) = (.*)$", open(path, encoding="utf-8").read(), re.M))


def picture(battle):
    """The map sheet: smooth water with the rings old maps draw along a coast, woods, and roads."""
    width, height, grid = terrain_view.terrain(f"mods/ra/maps/{battle}")
    size = (width * SCALE, height * SCALE)

    def mask(kinds, blur, level=128, grow=0):
        im = Image.new("L", (width, height))
        im.putdata([255 if grid[x][y] in kinds else 0 for y in range(height) for x in range(width)])
        im = im.resize(size, Image.BICUBIC).filter(ImageFilter.GaussianBlur(blur))
        if grow:
            im = im.filter(ImageFilter.GaussianBlur(grow))
        return im.point(lambda v: max(0, min(255, (v - level) * 6 + 128)))

    water = ("Water", "River", "Bridge")
    sheet = Image.new("RGB", size, (233, 237, 227))
    rock = mask(("Rock", "Rough"), 7, 90)
    sheet.paste((219, 221, 206), mask=rock)
    sheet.paste((201, 189, 160), mask=mask(("Road", "Bridge"), 4, 100))
    sea = mask(water, 6, 118)
    sheet.paste((176, 203, 210), mask=sea)
    for grow, tone in ((10, (160, 191, 200)), (22, (166, 196, 204))):
        inner, inner2 = mask(water, 6, 215, grow), mask(water, 6, 222, grow)
        sheet.paste(tone, mask=ImageChops.subtract(inner, inner2))
    shore = ImageChops.subtract(mask(water, 6, 108), sea)
    sheet.paste((92, 128, 140), mask=shore)
    sheet.quantize(48, dither=Image.Dither.NONE).save(f"{OUT}/{battle}.png", optimize=True)
    return width, height


def places(battle, texts):
    """Every named place with its cell: towns and waters from the rules, landmarks from the map."""
    found = {}
    rules = open(f"mods/ra/maps/{battle}/rules.yaml").read()
    for key, x, y in re.findall(r"^\t+((?:place|water)-[\w-]+): (\d+),(\d+)", rules, re.M):
        found[key.split("-", 1)[1]] = (key.split("-")[0], key, int(x), int(y))
    for kind, x, y in re.findall(r"^\t\w+: lm\.(\w+)\n\t\tLocation: (\d+),(\d+)", open(f"mods/ra/maps/{battle}/map.yaml").read(), re.M):
        found[kind] = ("landmark", f"actor-lm-{kind}-name", int(x) + 1, int(y) + 1)
    return {k: {"kind": kind, "x": x, "y": y, "name": {lang: texts[lang].get(key, k) for lang in texts}}
            for k, (kind, key, x, y) in found.items()}


def build(battle):
    script = open(f"mods/ra/maps/{battle}/{battle}.lua", encoding="utf-8").read()
    texts = {"en": ftl(f"mods/ra/maps/{battle}/map.ftl"), "ka": ftl(f"mods/ra/maps/{battle}/map.ka.ftl")}
    both = lambda key: {lang: texts[lang][key] for lang in texts}
    sides, names = lua_table(script, "Sides"), lua_table(script, "SideNames")
    start = [int(v) for v in lua_table(script, "Start")]
    rules = open(f"mods/ra/maps/{battle}/rules.yaml").read()
    number = lambda field, default: float((re.search(r"^\t\t%s: ([\d.]+)" % field, rules, re.M) or [0, default])[1])

    groups = []
    for group in lua_table(script, "Groups"):
        owner, keys = group["Owner"], group["Keys"]
        groups.append({"side": names.index(sides[owner]), "count": int(sum(group["Units"].values())), "keys": keys})

    written = json.load(open(f"tools/historia/book/{battle}.json", encoding="utf-8"))
    spots = places(battle, texts)
    for ref in re.findall(r"\]\(place:([\w-]+)\)", json.dumps(written)):
        if ref not in spots:
            sys.exit(f"{battle}: the text points at '{ref}', which is not on the map")

    chapters = []
    spans = lua_table(script, "Chapters")
    if len(spans) != len(written["chapters"]):
        sys.exit(f"{battle}: the script has {len(spans)} chapters, the book {len(written['chapters'])}")
    for i, (span, body) in enumerate(zip(spans, written["chapters"]), 1):
        chapters.append({"from": span["From"], "to": span["To"], "title": both(f"chapter-{i}-title"),
                         "lead": both(f"chapter-{i}-text"), "body": body})

    width, height = picture(battle)
    last = float(re.search(r"^LastDay = ([\d.]+)", script, re.M).group(1))
    book = {"start": [start[2], start[1], start[0]], "last": last, "size": [width, height], "sides": NAMES[battle],
            "reach": number("Reach", 5), "sharpness": number("Sharpness", 1), "groups": groups, "places": spots,
            "events": [{"day": e[0], "text": both(e[1])} for e in lua_table(script, "Events")],
            "opening": written["opening"], "chapters": chapters, "people": written["people"], "numbers": written["numbers"],
            "myths": written["myths"], "ending": both("ending-history")}
    json.dump(book, open(f"{OUT}/{battle}.json", "w", encoding="utf-8"), ensure_ascii=False, separators=(",", ":"))
    print(f"{battle}: {len(groups)} groups, {len(book['events'])} events, {len(spots)} places, "
          f"{os.path.getsize(f'{OUT}/{battle}.png') // 1024} KB map")


def story():
    """The whole war for the landing page: every chapter with its dates, from the menu's own list and texts."""
    texts = {"en": ftl("mods/ra/historia/story.ftl"), "ka": ftl("mods/ra/historia/story.ka.ftl")}
    months = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]
    chapters = []
    for block in re.split(r"\n(?=\w)", open("mods/ra/historia/battles.yaml").read()):
        key = re.match(r"(\w+):", block)
        if not key:
            continue
        key, span = key.group(1), texts["en"][f"{key.group(1)}-dates"]
        first, last = (part.split() for part in span.split(" – "))
        first += last[len(first):]  # "17 – 25 September 1944" names the month and year once
        day = lambda d: f"{d[2]}-{months.index(d[1]) + 1:02}-{int(d[0]):02}"
        chapters.append({"key": key, "open": "\tMap: " in block, "from": day(first), "to": day(last),
                         **{part: {lang: texts[lang][f"{key}-{part}"] for lang in texts} for part in ("title", "dates", "text")}})
    json.dump(chapters, open(f"{OUT}/story.json", "w", encoding="utf-8"), ensure_ascii=False, separators=(",", ":"))


os.makedirs(OUT, exist_ok=True)
story()
for name in sys.argv[1:] or sorted(f[:-5] for f in os.listdir("tools/historia/book") if f.endswith(".json")):
    build(name)
