#!/usr/bin/env python3
"""Turns a real position into a map cell for a battle whose map file has a "frame".
   python3 tools/historia/place.py kursk <km east of the centre> <km north of the centre>
The frame stretches some bands of the map (the battlefields that need room), so use this, not a ruler."""
import json
import sys


def stretch(value, bands):
    """bands: [[end, scale], ...] over the unstretched cell axis"""
    out, start = 0.0, 0.0
    for end, scale in bands:
        out += (min(value, end) - start) * scale if value > start else 0
        start = end
    return out


def cell(frame, east, north):
    bx = (frame["west_km"] + east) / frame["km_per_cell"]
    by = (frame["north_km"] - north) / frame["km_per_cell"]
    return stretch(bx, frame["x_bands"]), stretch(by, frame["y_bands"])


def load(battle):
    return json.load(open(f"tools/historia/{battle}-map.json"))["frame"]


if __name__ == "__main__":
    x, y = cell(load(sys.argv[1]), float(sys.argv[2]), float(sys.argv[3]))
    print(round(x), round(y))
