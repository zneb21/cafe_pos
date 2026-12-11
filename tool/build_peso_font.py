"""Builds the Nahum Peso companion font: only the peso sign (U+20B1, ₱).

Poppins has no peso sign, so this draws one from Poppins' own "P" plus the
two crossbars of the peso sign, once per weight, and writes
packages/nahum_ui/fonts/NahumPeso-<Weight>.ttf. The app lists it first in
its font fallback, so every ₱ matches the Poppins digits next to it.

The result is a modified version of Poppins and stays under the SIL Open
Font License 1.1 (see packages/nahum_ui/fonts/OFL.txt).

Usage:  python tool/build_peso_font.py
Needs:  fonttools, skia-pathops
"""

from __future__ import annotations

import pathlib

import pathops
from fontTools.fontBuilder import FontBuilder
from fontTools.pens.boundsPen import BoundsPen
from fontTools.pens.cu2quPen import Cu2QuPen
from fontTools.pens.recordingPen import RecordingPen
from fontTools.pens.transformPen import TransformPen
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.ttLib import TTFont

ROOT = pathlib.Path(__file__).resolve().parents[1]
FONTS = ROOT / "packages" / "nahum_ui" / "fonts"
WEIGHTS = {"Light": 300, "Regular": 400, "Medium": 500, "SemiBold": 600, "Bold": 700}
PESO = 0x20B1


def _bounds(recording: RecordingPen) -> tuple[float, float, float, float]:
    pen = BoundsPen(None)
    recording.replay(pen)
    return pen.bounds


def _contours(font: TTFont, char: str) -> list[RecordingPen]:
    """Each closed contour of a glyph, recorded separately."""
    glyph_set = font.getGlyphSet()
    whole = RecordingPen()
    glyph_set[font.getBestCmap()[ord(char)]].draw(whole)
    contours, current = [], RecordingPen()
    for op, args in whole.value:
        current.value.append((op, args))
        if op in ("closePath", "endPath"):
            contours.append(current)
            current = RecordingPen()
    return contours


def _rect(path: pathops.Path, x0: float, y0: float, x1: float, y1: float) -> None:
    pen = path.getPen()
    pen.moveTo((x0, y0))
    pen.lineTo((x0, y1))
    pen.lineTo((x1, y1))
    pen.lineTo((x1, y0))
    pen.closePath()


def draw_peso(font: TTFont) -> tuple[RecordingPen, int]:
    """Returns the peso outline and its advance width."""
    p_contours = _contours(font, "P")
    if len(p_contours) != 2:
        raise SystemExit(f"Expected P to have 2 contours, found {len(p_contours)}")
    boxes = [_bounds(c) for c in p_contours]
    outer, counter = sorted(boxes, key=lambda b: (b[2] - b[0]) * (b[3] - b[1]), reverse=True)

    i_box = _bounds(_contours(font, "I")[0])
    stem = i_box[2] - i_box[0]
    top_stroke = outer[3] - counter[3]

    # Two bars spaced evenly through the bowl's opening. Heavy weights have a
    # small opening, so the bar is capped to always leave a clear gap
    # (at least 0.85 of a bar) above, between and below the bars.
    opening = counter[3] - counter[1]
    bar = round(min(top_stroke * 0.72, opening / 4.55))
    gap = (opening - 2 * bar) / 3
    bar1 = counter[1] + gap
    bar2 = bar1 + bar + gap

    # Bars reach past the stem on the left and just past the bowl on the right.
    left_reach = round(stem * 0.7)
    right_reach = round(stem * 0.3)

    shape = pathops.Path()
    for contour in p_contours:
        contour.replay(shape.getPen())
    bars = pathops.Path()
    _rect(bars, outer[0] - left_reach, bar1, outer[2] + right_reach, bar1 + bar)
    _rect(bars, outer[0] - left_reach, bar2, outer[2] + right_reach, bar2 + bar)
    merged = pathops.op(shape, bars, pathops.PathOp.UNION, clockwise=True)

    # Shift right so the left bar starts where the P used to.
    result = RecordingPen()
    merged.draw(TransformPen(result, (1, 0, 0, 1, left_reach, 0)))

    p_name = font.getBestCmap()[ord("P")]
    advance = font["hmtx"][p_name][0] + left_reach + right_reach
    return result, advance


def build(weight_name: str, weight: int) -> pathlib.Path:
    source = TTFont(FONTS / f"Poppins-{weight_name}.ttf")
    outline, advance = draw_peso(source)

    tt_pen = TTGlyphPen(None)
    outline.replay(Cu2QuPen(tt_pen, max_err=1.0, reverse_direction=False))
    peso = tt_pen.glyph()
    notdef = TTGlyphPen(None).glyph()

    upm = source["head"].unitsPerEm
    builder = FontBuilder(upm, isTTF=True)
    builder.setupGlyphOrder([".notdef", "peso"])
    builder.setupCharacterMap({PESO: "peso"})
    builder.setupGlyf({".notdef": notdef, "peso": peso})
    peso.recalcBounds(builder.font["glyf"])
    builder.setupHorizontalMetrics({".notdef": (upm // 2, 0), "peso": (advance, peso.xMin)})

    hhea, os2 = source["hhea"], source["OS/2"]
    builder.setupHorizontalHeader(ascent=hhea.ascent, descent=hhea.descent, lineGap=hhea.lineGap)
    family = "Nahum Peso"
    builder.setupNameTable(
        {
            "copyright": "Copyright 2020 The Poppins Project Authors "
            "(https://github.com/itfoundry/Poppins). Peso sign drawn for Café Nahum POS.",
            "familyName": family,
            "styleName": weight_name,
            "uniqueFontIdentifier": f"NahumPeso-{weight_name}",
            "fullName": f"{family} {weight_name}",
            "psName": f"NahumPeso-{weight_name}",
            "version": "Version 1.000",
            "licenseDescription": "This Font Software is licensed under the SIL Open Font "
            "License, Version 1.1.",
            "licenseInfoURL": "https://openfontlicense.org",
        }
    )
    builder.setupOS2(
        usWeightClass=weight,
        sTypoAscender=os2.sTypoAscender,
        sTypoDescender=os2.sTypoDescender,
        sTypoLineGap=os2.sTypoLineGap,
        usWinAscent=os2.usWinAscent,
        usWinDescent=os2.usWinDescent,
        sxHeight=os2.sxHeight,
        sCapHeight=os2.sCapHeight,
        achVendID="NAHM",
        fsType=0,
    )
    builder.setupPost()
    out = FONTS / f"NahumPeso-{weight_name}.ttf"
    builder.save(out)
    return out


if __name__ == "__main__":
    for name, value in WEIGHTS.items():
        print(build(name, value).relative_to(ROOT))
