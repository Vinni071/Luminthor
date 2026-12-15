"""Builds assets/fonts/LuminthorIcons.ttf and lib/app/theme/app_icons.dart.

The app uses a few dozen Lucide icons (https://lucide.dev, ISC license).
Shipping a subset keeps the APK small, and the filled variants the design
system asks for (bolt, play, star) come from dropping the inner contours.

Usage: python3 tool/build_icon_font.py <lucide.ttf> <codepoints.json>
Both files are in the `assets/` folder of the `lucide_icons_flutter` package.
Requires fonttools.
"""

import copy
import json
import re
import sys

from fontTools import subset
from fontTools.ttLib import TTFont
from fontTools.ttLib.tables._g_l_y_f import Glyph, GlyphCoordinates
from fontTools.ttLib.tables import ttProgram

FONT = "assets/fonts/LuminthorIcons.ttf"
DART = "lib/app/theme/app_icons.dart"

ICONS = """
house folder folder-open layout-grid route sliders-horizontal plus
chevron-right chevron-left chevron-down arrow-right arrow-left zap trophy
award search upload download file-code-2 book-open lock check x play
ellipsis-vertical terminal triangle-alert circle-alert circle-check lightbulb
moon sun monitor type cpu info keyboard-off send braces list-tree activity
code-xml bug clock brain flask-conical rotate-ccw layers memory-stick
corner-down-right circle circle-dot sparkles hourglass save graduation-cap
""".split()
FILLED = ["zap", "play", "star"]

# Lucide shifts these on purpose: their visual weight is not at the middle of
# their bounds. Every other icon is centred in its box.
OPTICALLY_PLACED = {"play", "star"}
FIRST_CODEPOINT = 0xE000


def signed_area(points):
    return sum(
        x1 * y2 - x2 * y1
        for (x1, y1), (x2, y2) in zip(points, points[1:] + points[:1])
    ) / 2


def filled(font, name):
    """Copy of the glyph that keeps only its largest (outer) contour."""
    source = font["glyf"][name]
    contours, start = [], 0
    for end in source.endPtsOfContours:
        contours.append((start, end + 1))
        start = end + 1
    points = list(source.coordinates)
    begin, end = max(contours, key=lambda c: abs(signed_area(points[c[0]:c[1]])))
    glyph = Glyph()
    glyph.numberOfContours = 1
    glyph.coordinates = GlyphCoordinates(points[begin:end])
    glyph.flags = copy.copy(source.flags[begin:end])
    glyph.endPtsOfContours = [end - begin - 1]
    glyph.program = ttProgram.Program()
    glyph.program.fromBytecode(b"")
    glyph.recalcBounds(font["glyf"])
    return glyph


def center(font, name):
    """Puts the middle of the drawing at the middle of the icon's box."""
    glyph = font["glyf"][name]
    advance, _ = font["hmtx"][name]
    metrics = font["hhea"]
    glyph.coordinates.translate((
        round((advance - glyph.xMin - glyph.xMax) / 2),
        round((metrics.ascent + metrics.descent - glyph.yMin - glyph.yMax) / 2),
    ))
    glyph.recalcBounds(font["glyf"])


def camel(name):
    head, *tail = name.split("-")
    return head + "".join(part.capitalize() for part in tail)


def main(ttf, codepoints_file):
    with open(codepoints_file) as file:
        codepoints = json.load(file)
    wanted = {name: int(codepoints[name]) for name in {*ICONS, *FILLED}}

    font = TTFont(ttf)
    # Icons are addressed by codepoint; Lucide's name ligatures are not needed.
    for tag in ("GSUB", "GPOS", "GDEF"):
        if tag in font:
            del font[tag]
    options = subset.Options(layout_features=[], notdef_outline=True,
                             name_IDs=["*"], glyph_names=True)
    subsetter = subset.Subsetter(options)
    subsetter.populate(unicodes=wanted.values())
    subsetter.subset(font)

    old = font.getBestCmap()
    cmap, entries = {}, []
    code = FIRST_CODEPOINT
    for name in sorted(ICONS):
        cmap[code] = old[wanted[name]]
        entries.append((camel(name), code))
        code += 1
    order = font.getGlyphOrder()
    for name in FILLED:
        glyph_name = f"{camel(name)}Filled"
        source = old[wanted[name]]
        font["glyf"].glyphs[glyph_name] = filled(font, source)
        font["hmtx"][glyph_name] = font["hmtx"][source]
        order = [*order, glyph_name]
        cmap[code] = glyph_name
        entries.append((glyph_name, code))
        code += 1
    for name, code in entries:
        glyph_name = cmap[code]
        # Lucide ships bounds and left bearings that start at 0 for every glyph.
        # Renderers move the drawing to match its bearing, which pushes each icon
        # to the left edge of its box.
        font["glyf"][glyph_name].recalcBounds(font["glyf"])
        if name.removesuffix("Filled") not in OPTICALLY_PLACED:
            center(font, glyph_name)
        advance, _ = font["hmtx"][glyph_name]
        font["hmtx"][glyph_name] = (advance, font["glyf"][glyph_name].xMin)
    # The same line height whichever table the platform reads.
    font["OS/2"].sTypoLineGap = 0
    font["OS/2"].usWinAscent = font["hhea"].ascent
    font.setGlyphOrder(order)
    font["glyf"].glyphOrder = order
    font["maxp"].numGlyphs = len(order)
    for table in font["cmap"].tables:
        table.cmap = dict(cmap) if table.isUnicode() else {}
    for record in font["name"].names:
        if record.nameID in (1, 4, 6, 16):
            record.string = "LuminthorIcons"
    font.save(FONT)

    lines = "\n".join(
        f"  static const IconData {re.sub('[^a-zA-Z0-9]', '', name)} = "
        f"IconData(0x{value:x}, fontFamily: _family);"
        for name, value in entries)
    with open(DART, "w") as file:
        file.write(f"""// GENERATED by tool/build_icon_font.py — do not edit by hand.
import 'package:flutter/widgets.dart';

/// Line icons of the design system: a subset of Lucide (ISC license).
///
/// The `Filled` variants are reserved for XP/current lesson (bolt), Run
/// (play) and highlights (star).
abstract final class AppIcons {{
  static const _family = 'LuminthorIcons';

{lines}
}}
""")


if __name__ == "__main__":
    main(*sys.argv[1:])
