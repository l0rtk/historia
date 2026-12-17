#!/usr/bin/env python3
"""Makes the landing page's small font files from the Noto fonts installed on this computer (needs fonttools, brotli):
   /usr/bin/python3 tools/historia/make_fonts.py"""
from fontTools import subset
from fontTools.ttLib import TTFont
from fontTools.ttLib.tables._g_l_y_f import GlyphCoordinates
from array import array

NOTO, OUT = "/usr/share/fonts/truetype/noto/", "OpenRA.Web/wwwroot/fonts/"
GEORGIAN, LATIN = [0x20, 0x2D, *range(0x10D0, 0x1100), *range(0x1C90, 0x1CC0)], [*range(0x20, 0x7F), *range(0x2010, 0x2016), 0x2026]


def mend(font):
    """The heavy weights have two stray spikes on the capital letter "ani": drop the points that draw them."""
    glyph = font["glyf"][font.getBestCmap()[0x1C90]]
    points, ends, flags = glyph.getCoordinates(font["glyf"])
    assert len(points) == 42 and list(ends) == [37, 41], "the font has changed: look at the letter again"
    keep = [i for i in range(38) if not 7 <= i <= 11]
    glyph.coordinates, glyph.flags = GlyphCoordinates([points[i] for i in keep]), array("B", [flags[i] for i in keep])
    glyph.endPtsOfContours, glyph.numberOfContours = [len(keep) - 1], 1


def make(source, characters, name, repair=None):
    font = TTFont(NOTO + source)
    if repair:
        repair(font)
    options = subset.Options(flavor="woff2", hinting=False)
    cut = subset.Subsetter(options)
    cut.populate(unicodes=characters)
    cut.subset(font)
    subset.save_font(font, OUT + name, options)


make("NotoSansGeorgian-ExtraCondensedBlack.ttf", GEORGIAN, "poster-ka.woff2", mend)
make("NotoSans-ExtraCondensedBlack.ttf", LATIN, "poster-en.woff2")
make("NotoSansGeorgian-SemiBold.ttf", GEORGIAN, "sans-ka-600.woff2")
make("NotoSans-SemiBold.ttf", LATIN, "sans-en-600.woff2")
