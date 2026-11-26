# TF2's Linux font renderer crops each glyph's right edge by its left side
# bearing and clips glyphs wider than about 0.44 em at the smallest HUD sizes,
# so move every outline flush against the origin, shrink oversized glyphs to
# fit, and fit each advance to its outline so the HUD still centers icons.
import math
import sys
from typing import Any, cast

from fontTools.pens.boundsPen import ControlBoundsPen
from fontTools.pens.t2CharStringPen import T2CharStringPen
from fontTools.pens.transformPen import TransformPen
from fontTools.ttLib import TTFont


def flush(path: str) -> None:
    font = TTFont(path)
    glyph_set = font.getGlyphSet()
    hmtx = font["hmtx"]
    max_width = cast(Any, font["head"]).unitsPerEm * 0.42

    for name in font.getGlyphOrder():
        pen = ControlBoundsPen(glyph_set)
        glyph_set[name].draw(pen)
        if pen.bounds is None:
            continue
        x_min, y_min, x_max, y_max = pen.bounds
        scale = min(1, max_width / (x_max - x_min))
        dx = -x_min * scale
        dy = (y_min + y_max) / 2 * (1 - scale)
        transform = (scale, 0, 0, scale, dx, dy)
        advance = math.ceil((x_max - x_min) * scale)

        if "glyf" in font:
            glyph = font["glyf"][name]
            if glyph.isComposite():
                raise ValueError(f"{path}: composite glyph {name} is unsupported")
            glyph.coordinates.transform(((scale, 0), (0, scale)))
            glyph.coordinates.translate((dx, dy))
            glyph.recalcBounds(font["glyf"])
        else:
            top = font["CFF "].cff.topDictIndex[0]
            char_strings = top.CharStrings
            private = char_strings[name].private
            width = (
                None
                if advance == private.defaultWidthX
                else advance - private.nominalWidthX
            )
            t2 = T2CharStringPen(width, None)
            glyph_set[name].draw(TransformPen(t2, transform))
            char_strings[name] = t2.getCharString(
                private=private, globalSubrs=top.GlobalSubrs
            )

        hmtx[name] = (advance, 0)

    font.save(path)


for path in sys.argv[1:]:
    flush(path)
