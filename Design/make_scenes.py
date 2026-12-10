"""Draws the little scenes at the end of the gift and people lists, in the bear's flat style (make_bear.py):
organic shapes, flat shade planes, no outlines.

- wrap: the bear behind a big present, tying its bow (gift list).
- cafe: the bear and an alpaca at a café table, looking at a sketch of a present (people list).

Each scene is a stack of layers on one canvas, which the app puts together with the bear itself
(BearFigure.swift), so the bear can move as in its other animations (ListEndScenes.swift). The bear stands
behind the props; the canvases' bear frames are in ListEndScenes.swift.

    python3 Design/make_scenes.py layers SchenkiBaer/Assets.xcassets   # writes Wrap*, Cafe* and Alpaca* image sets
    python3 Design/make_scenes.py wrap > /tmp/wrap.svg                  # a preview with the bear at rest
    python3 Design/make_scenes.py cafe > /tmp/cafe.svg
"""
import json
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from make_bear import (BEAR_VIEWBOX, FUR, HONEY, HONEY_DARK, VIOLET, VIOLET_DARK, VIOLET_LIGHT, bear_parts,  # noqa: E402
                       defs)

WRAP_VIEWBOX = "0 0 1200 760"
CAFE_VIEWBOX = "0 0 1400 880"

# Where the bear stands in each scene: its canvas (724 × 1090) scaled to this height, top left at (x, y).
# ListEndScenes.swift places BearFigure the same way.
WRAP_BEAR = dict(x=600 - 724 * 0.64 / 2, y=24, scale=0.64)
CAFE_BEAR = dict(x=420 - 724 * 0.66 / 2, y=120, scale=0.66)

SHADOW = "#000000"
RIBBON_SHADE = "#B97A1C"

WOOD = "#B07A4C"
WOOD_TOP = "#C48D5C"
WOOD_EDGE = "#8A5A35"
WOOD_DARK = "#6E4528"
PAPER = "#FBF7EF"
PAPER_SHADE = "#E9E0D0"
PENCIL_LINE = "#7C6F66"
CUP_WHITE = "#F6F1EA"
CUP_SHADE = "#DCD3C6"
COFFEE = "#5A3A22"

# How far the alpaca is moved left from where alpaca_layers() draws it (see ListEndScenes.swift).
ALPACA_SHIFT = 60

# The alpaca: cream wool in three tones, a lighter face and muzzle, and a violet scarf to match the app.
WOOL = "#EDDCC1"
WOOL_SHADE = "#D6BC96"
# Shade on the neck: WOOL_SHADE at 60 % over WOOL, opaque so overlapping tufts don't double it.
NECK_SHADE = "#DFC9A7"
FACE = "#F8EEDF"
MUZZLE = "#FFF8EE"
ALPACA_DARK = "#4E3F36"
EAR_INNER = "#E7B8A0"
TONGUE = "#E87A8E"  # the bear's tongue's pink


def wrap_layers():
    """The present being wrapped: box, bow loops (apart, so they can be pulled tight), a spool of ribbon."""
    x, y, w, h = 400, 470, 400, 262
    mid = x + w / 2
    lid_h = 74
    lid_y = y - 40
    ribbon = 52
    layers = {}
    layers["Shadow"] = f"""
  <ellipse cx="600" cy="738" rx="440" ry="24" fill="{SHADOW}" opacity="0.16"/>"""
    layers["Box"] = f"""
  <!-- box, its shaded right side, the lid -->
  <rect x="{x}" y="{y}" width="{w}" height="{h}" rx="22" fill="{VIOLET}"/>
  <rect x="{x + w * 0.7}" y="{y}" width="{w * 0.3}" height="{h}" rx="22" fill="{VIOLET_DARK}"/>
  <rect x="{x - 26}" y="{lid_y}" width="{w + 52}" height="{lid_h}" rx="18" fill="{VIOLET_LIGHT}"/>
  <rect x="{x - 26}" y="{lid_y + lid_h - 16}" width="{w + 52}" height="16" rx="8" fill="{VIOLET}" opacity="0.6"/>
  <!-- the ribbon down the front and across the lid -->
  <rect x="{mid - ribbon / 2}" y="{lid_y}" width="{ribbon}" height="{y + h - lid_y}" fill="{HONEY}"/>
  <rect x="{mid + ribbon / 2 - 12}" y="{lid_y}" width="12" height="{y + h - lid_y}" fill="{HONEY_DARK}"/>
  <!-- a few dots on the paper -->
  <circle cx="{x + 70}" cy="{y + 70}" r="9" fill="{VIOLET_LIGHT}"/>
  <circle cx="{x + 120}" cy="{y + 170}" r="9" fill="{VIOLET_LIGHT}"/>
  <circle cx="{x + 60}" cy="{y + 215}" r="7" fill="{VIOLET_LIGHT}"/>
  <circle cx="{x + 300}" cy="{y + 110}" r="9" fill="{VIOLET}"/>
  <circle cx="{x + 330}" cy="{y + 210}" r="7" fill="{VIOLET}"/>"""
    # The knot sits on the lid at (mid, lid_y + 6); the loops spread from it.
    kx, ky = mid, lid_y + 6
    layers["BowLoops"] = f"""
  <path d="M{kx} {ky} C{kx - 60} {ky - 120} {kx - 190} {ky - 110} {kx - 170} {ky - 20} C{kx - 150} {ky + 30} {kx - 70} {ky + 20} {kx} {ky} Z" fill="{HONEY}"/>
  <path d="M{kx} {ky} C{kx + 60} {ky - 120} {kx + 190} {ky - 110} {kx + 170} {ky - 20} C{kx + 150} {ky + 30} {kx + 70} {ky + 20} {kx} {ky} Z" fill="{HONEY}"/>
  <path d="M{kx} {ky} C{kx - 50} {ky - 60} {kx - 110} {ky - 64} {kx - 130} {ky - 24} C{kx - 90} {ky + 6} {kx - 40} {ky + 8} {kx} {ky} Z" fill="{HONEY_DARK}"/>
  <path d="M{kx} {ky} C{kx + 50} {ky - 60} {kx + 110} {ky - 64} {kx + 130} {ky - 24} C{kx + 90} {ky + 6} {kx + 40} {ky + 8} {kx} {ky} Z" fill="{HONEY_DARK}"/>
  <ellipse cx="{kx}" cy="{ky}" rx="30" ry="24" fill="{RIBBON_SHADE}"/>"""
    layers["Spool"] = f"""
  <!-- a spool of ribbon on the floor, its end curling toward the box -->
  <path d="M{x + w + 20} 722 C{x + w + 70} 700 {x + w + 110} 740 {x + w + 160} 712" fill="none" stroke="{HONEY}" stroke-width="18" stroke-linecap="round"/>
  <path d="M938 652 L938 700 A62 34 0 0 0 1062 700 L1062 652 Z" fill="{HONEY}"/>
  <path d="M1026 652 L1026 {700 + 34 * math.sqrt(1 - (26 / 62) ** 2):.1f} A62 34 0 0 0 1062 700 L1062 652 Z" fill="{HONEY_DARK}"/>
  <ellipse cx="1000" cy="652" rx="62" ry="34" fill="#F2C063"/>
  <ellipse cx="1000" cy="652" rx="22" ry="12" fill="{RIBBON_SHADE}"/>"""
    return layers


def alpaca_layers():
    """The alpaca, standing behind the table on the right: head on its long neck (apart from the body, to nod) and
    eyes (apart, to blink). Its body, on four legs, is drawn by hand in the asset AlpacaBody.svg, already moved
    ALPACA_SHIFT to the left; the previews take it from there. The neck grows from (1000, 470); the head is
    centered near (1000, 220), before both are moved ALPACA_SHIFT to the left."""
    layers = {}
    left_tufts = [(948, 300, 26), (944, 360, 26), (946, 420, 28)]
    right_tufts = [(1052, 310, 26), (1056, 370, 26), (1054, 430, 28)]
    def circles(tufts, fill, dx=0):
        return "".join(f'<circle cx="{cx + dx}" cy="{cy}" r="{r}" fill="{fill}"/>' for cx, cy, r in tufts)
    # The right side of the neck lies in shade. The shade follows the tufts' bulges: the whole neck is drawn
    # in shade, then again in light wool with its right tufts moved left, which leaves a wavy band of shade.
    shade = 18
    neck = (f'<rect x="946" y="250" width="108" height="250" rx="54" fill="{NECK_SHADE}"/>'
            + circles(right_tufts, NECK_SHADE)
            + f'<rect x="946" y="250" width="{108 - shade}" height="250" rx="{(108 - shade) / 2}" fill="{WOOL}"/>'
            + circles(right_tufts, WOOL, -shade) + circles(left_tufts, WOOL))
    topknot = "".join(f'<circle cx="{cx}" cy="{cy}" r="{r}" fill="{WOOL}"/>' for cx, cy, r in [
        (960, 150, 34), (1000, 132, 38), (1040, 150, 34), (980, 172, 30), (1022, 172, 30),
    ])
    layers["AlpacaHead"] = f"""
  <!-- long woolly neck, from the body up to the head -->
  {neck}
  <!-- violet scarf where the neck meets the body, one end hanging down -->
  <path d="M930 452 C960 476 1040 476 1070 452 L1076 492 C1040 514 960 514 924 492 Z" fill="{VIOLET}"/>
  <path d="M1030 496 L1062 496 L1074 586 L1040 590 Z" fill="{VIOLET_DARK}"/>
  <path d="M1040 590 L1046 606 M1056 588 L1062 604 M1070 586 L1076 600" stroke="{VIOLET_DARK}" stroke-width="7" stroke-linecap="round"/>
  <!-- banana ears, tipped outward -->
  <path d="M930 160 C900 120 896 60 914 40 C936 52 950 110 952 150 Z" fill="{WOOL_SHADE}"/>
  <path d="M928 140 C914 110 912 76 920 62 C932 76 938 110 938 136 Z" fill="{EAR_INNER}"/>
  <path d="M1070 160 C1100 120 1104 60 1086 40 C1064 52 1050 110 1048 150 Z" fill="{WOOL_SHADE}"/>
  <path d="M1072 140 C1086 110 1088 76 1080 62 C1068 76 1062 110 1062 136 Z" fill="{EAR_INNER}"/>
  <!-- head, a slightly long oval, and the muzzle -->
  <ellipse cx="1000" cy="226" rx="92" ry="88" fill="{FACE}"/>
  <ellipse cx="1000" cy="286" rx="62" ry="48" fill="{MUZZLE}"/>
  <!-- the fluffy topknot over the forehead -->
  {topknot}
  <!-- nose, the split lip below it, and an open, laughing mouth with the tongue showing -->
  <path d="M984 270 C990 262 1010 262 1016 270 C1010 278 990 278 984 270 Z" fill="{ALPACA_DARK}"/>
  <path d="M1000 276 L1000 294" fill="none" stroke="{ALPACA_DARK}" stroke-width="6" stroke-linecap="round"/>
  <path d="M979 292 C989 298 1011 298 1021 292 C1021 308 1012 318 1000 318 C988 318 979 308 979 292 Z"
        fill="{ALPACA_DARK}" stroke="{ALPACA_DARK}" stroke-width="4" stroke-linejoin="round"/>
  <path d="M989 312 C992 305 1008 305 1011 312 C1007 316 993 316 989 312 Z" fill="{TONGUE}"/>
  <!-- rosy cheeks -->
  <ellipse cx="934" cy="262" rx="20" ry="12" fill="{EAR_INNER}" opacity="0.7"/>
  <ellipse cx="1066" cy="262" rx="20" ry="12" fill="{EAR_INNER}" opacity="0.7"/>"""
    # Laugh lines at each eye's outer corner: two short lines meeting near the eye, like a "<" pointing at it,
    # each sagging a little so its outer end turns up. Given for the left eye; the right one is mirrored.
    # They touch the eye at its widest point.
    laugh_lines = [((946, 226), (941, 223), (932, 216)), ((946, 226), (940, 234), (931, 231))]
    def laugh_path(mirror):
        x = (lambda v: 2000 - v) if mirror else (lambda v: v)
        return " ".join(f"M{x(a[0])} {a[1]} Q{x(c[0])} {c[1]} {x(b[0])} {b[1]}" for a, c, b in laugh_lines)
    eye = dict(cut=17, cheek_rx=17, cheek_ry=18)
    layers["AlpacaEyes"] = f"""
  <!-- round eyes, curved up from below like the bear's, for a happy smile -->
  <path d="{smiling_eye(962, 226, **eye)}" fill="{ALPACA_DARK}"/>
  <path d="{smiling_eye(1038, 226, **eye)}" fill="{ALPACA_DARK}"/>
  <circle cx="957" cy="218" r="5" fill="#FFFFFF" opacity="0.9"/>
  <circle cx="1033" cy="218" r="5" fill="#FFFFFF" opacity="0.9"/>
  <!-- laugh lines at the outer corners -->
  <path d="{laugh_path(False)} {laugh_path(True)}"
        fill="none" stroke="{ALPACA_DARK}" stroke-width="4" stroke-linecap="round"/>"""
    # The whole alpaca stands a little to the left of where it's drawn, close to the bear.
    return {name: f'<g transform="translate({-ALPACA_SHIFT} 0)">{layer}\n  </g>' for name, layer in layers.items()}


def smiling_eye(cx, cy, rx=15, ry=18, cheek_rx=26, cheek_ry=14, cut=10):
    """An oval eye whose bottom is curved upward by a cheek below it, as the bear's cheeks narrow its eyes:
    the eye's arc over the top, then the cheek's arc back. `cut` is how far the cheek reaches into the eye."""
    cheek_cy = cy + ry - cut + cheek_ry
    # Where the two ovals meet, found by bisection on the right half (they're symmetric).
    low, high = 0.0, rx
    for _ in range(60):
        dx = (low + high) / 2
        eye_y = cy + ry * math.sqrt(1 - (dx / rx) ** 2)
        cheek_y = cheek_cy - cheek_ry * math.sqrt(1 - (dx / cheek_rx) ** 2)
        low, high = (dx, high) if eye_y > cheek_y else (low, dx)
    dx = (low + high) / 2
    y = cy + ry * math.sqrt(1 - (dx / rx) ** 2)
    return (f"M{cx - dx:.1f} {y:.1f} A{rx} {ry} 0 1 1 {cx + dx:.1f} {y:.1f} "
            f"A{cheek_rx} {cheek_ry} 0 0 0 {cx - dx:.1f} {y:.1f} Z")


def cafe_layers():
    """The café: a lamp above, the table in front of bear and alpaca, a sketch of a present between their
    cups. The steam rising from the cups is drawn by the app (CafeSteam in ListEndScenes.swift), so it can
    sway."""
    layers = {}
    # A warm wall behind the two, see-through so it suits light and dark mode: it sets the cream alpaca apart
    # from the light background.
    # It ends halfway down the table's pedestal, so the feet stand below it, as on a floor.
    layers["CafeWall"] = f"""
  <rect x="150" y="40" width="1100" height="714" rx="120" fill="{FUR['light']}" opacity="0.13"/>
  <rect x="150" y="40" width="1100" height="714" rx="120" fill="none" stroke="{FUR['light']}" stroke-opacity="0.12" stroke-width="10"/>"""
    layers["CafeLamp"] = f"""
  <!-- a pendant lamp: cord, honey shade, and its warm light -->
  <!-- the glow stays inside the canvas, or its top would be cut off straight -->
  <radialGradient id="glow" cx="700" cy="236" r="230" gradientUnits="userSpaceOnUse">
    <stop offset="0" stop-color="#FFE3A3" stop-opacity="0.45"/>
    <stop offset="1" stop-color="#FFE3A3" stop-opacity="0"/>
  </radialGradient>
  <circle cx="700" cy="236" r="230" fill="url(#glow)"/>
  <rect x="696" y="-10" width="8" height="100" fill="{FUR['deep']}"/>
  <path d="M620 160 C620 110 656 86 700 86 C744 86 780 110 780 160 Z" fill="{HONEY}"/>
  <path d="M740 92 C766 104 780 128 780 160 L748 160 C748 132 744 108 740 92 Z" fill="{HONEY_DARK}"/>
  <ellipse cx="700" cy="160" rx="80" ry="12" fill="{HONEY_DARK}"/>
  <ellipse cx="700" cy="166" rx="26" ry="12" fill="#FFF3D6"/>"""
    layers["CafeTable"] = f"""
  <!-- pedestal and foot -->
  <!-- the foot stands in front of the bear's and the alpaca's feet (whose soles are at y 820), so it's lowest -->
  <rect x="680" y="610" width="40" height="236" fill="{WOOD_DARK}"/>
  <ellipse cx="700" cy="850" rx="150" ry="20" fill="{WOOD_DARK}"/>
  <ellipse cx="700" cy="845" rx="132" ry="13" fill="{WOOD_EDGE}"/>
  <!-- the round top, seen a little from above, with its edge -->
  <ellipse cx="700" cy="600" rx="470" ry="78" fill="{WOOD_EDGE}"/>
  <ellipse cx="700" cy="584" rx="470" ry="74" fill="{WOOD}"/>
  <ellipse cx="660" cy="572" rx="360" ry="48" fill="{WOOD_TOP}" opacity="0.6"/>"""
    layers["CafeSketch"] = f"""
  <!-- the sketch lies between the cups, turned a little -->
  <path d="M574 566 L792 548 L840 600 L600 622 Z" fill="{SHADOW}" opacity="0.12"/>
  <path d="M568 556 L786 538 L832 590 L594 612 Z" fill="{PAPER}"/>
  <path d="M594 612 L832 590 L830 598 L598 620 Z" fill="{PAPER_SHADE}"/>
  <!-- a present in pencil: box, lid, ribbon and a bow, with a question of size scribbled next to it -->
  <g fill="none" stroke="{PENCIL_LINE}" stroke-width="4" stroke-linecap="round" stroke-linejoin="round">
    <path d="M640 586 L728 578 L732 600 L646 608 Z"/>
    <path d="M634 574 L736 565 L738 578 L638 588 Z"/>
    <path d="M684 570 L690 604"/>
    <path d="M686 568 C670 548 650 552 660 566 C668 574 680 570 686 568 C700 548 724 548 712 563 C704 570 694 570 686 568"/>
    <path d="M760 566 L800 562 M760 578 L790 575 M762 590 L782 588"/>
  </g>
  <!-- a pencil lying across the corner -->
  <g transform="rotate(-8 806 606)">
    <rect x="740" y="600" width="120" height="14" rx="3" fill="{HONEY}"/>
    <rect x="740" y="600" width="120" height="5" fill="#F2C063"/>
    <rect x="860" y="600" width="18" height="14" rx="3" fill="#E8A0B0"/>
    <path d="M740 600 L718 607 L740 614 Z" fill="#E8C9A0"/>
    <path d="M724 605 L718 607 L724 609 Z" fill="{PENCIL_LINE}"/>
  </g>"""
    layers["CafeCups"] = f"""
  <!-- the bear's honey mug, left -->
  <ellipse cx="420" cy="582" rx="62" ry="12" fill="{SHADOW}" opacity="0.15"/>
  <path d="M476 520 C520 516 524 568 474 566" fill="none" stroke="{HONEY_DARK}" stroke-width="14"/>
  <path d="M366 500 L474 500 L466 570 C464 580 376 580 374 570 Z" fill="{HONEY}"/>
  <path d="M440 500 L474 500 L466 570 C464 576 450 578 436 578 Z" fill="{HONEY_DARK}"/>
  <ellipse cx="420" cy="500" rx="54" ry="12" fill="{COFFEE}"/>
  <!-- the alpaca's cup on its saucer, right -->
  <ellipse cx="980" cy="584" rx="76" ry="16" fill="{CUP_SHADE}"/>
  <ellipse cx="980" cy="580" rx="70" ry="13" fill="{CUP_WHITE}"/>
  <path d="M1030 536 C1066 532 1066 572 1026 570" fill="none" stroke="{CUP_SHADE}" stroke-width="12"/>
  <path d="M930 526 L1030 526 C1030 560 1010 580 980 580 C950 580 930 560 930 526 Z" fill="{VIOLET_LIGHT}"/>
  <path d="M996 526 L1030 526 C1030 556 1016 576 996 579 Z" fill="{VIOLET}"/>
  <ellipse cx="980" cy="526" rx="50" ry="11" fill="{COFFEE}"/>"""
    return layers


def bear_at(frame):
    """The bear at rest, without its present, placed as in the app: for the previews only."""
    parts = "".join(part for name, part in bear_parts().items() if name not in ("Present",))
    return f'<g transform="translate({frame["x"]} {frame["y"]}) scale({frame["scale"]}) translate(-150 -40)">{parts}</g>'


def svg(viewbox, body):
    width, height = viewbox.split()[2:]
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{viewbox}" width="{width}" height="{height}">{defs(FUR)}{body}\n</svg>'


def scene_layers():
    """Every layer as (asset name, SVG), in drawing order within its scene."""
    wrap = wrap_layers()
    cafe = cafe_layers()
    alpaca = alpaca_layers()
    return [("Wrap" + name, svg(WRAP_VIEWBOX, part)) for name, part in wrap.items()] + \
        [(name, svg(CAFE_VIEWBOX, part)) for name, part in cafe.items()] + \
        [(name, svg(CAFE_VIEWBOX, part)) for name, part in alpaca.items()]


def hand_edited(name):
    """A hand-edited layer's asset file as an SVG nested in a preview: its shapes, styles and viewBox."""
    catalog = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "SchenkiBaer", "Assets.xcassets")
    with open(os.path.join(catalog, name + ".imageset", name + ".svg")) as f:
        content = f.read()
    return "\n" + content[content.index("<svg"):]


def write_layers(catalog):
    for name, content in scene_layers():
        folder = os.path.join(catalog, name + ".imageset")
        os.makedirs(folder, exist_ok=True)
        with open(os.path.join(folder, name + ".svg"), "w") as f:
            f.write(content + "\n")
        contents = {"images": [{"filename": name + ".svg", "idiom": "universal"}],
                    "info": {"author": "xcode", "version": 1},
                    "properties": {"preserves-vector-representation": True}}
        with open(os.path.join(folder, "Contents.json"), "w") as f:
            json.dump(contents, f, indent=2)
            f.write("\n")


if __name__ == "__main__":
    out = sys.argv[1]
    if out == "layers":
        write_layers(sys.argv[2])
    elif out == "wrap":
        w = wrap_layers()
        print(svg(WRAP_VIEWBOX, w["Shadow"] + bear_at(WRAP_BEAR) + w["Box"] + w["BowLoops"] + w["Spool"]))
    elif out == "cafe":
        c, a = cafe_layers(), alpaca_layers()
        print(svg(CAFE_VIEWBOX, c["CafeWall"] + c["CafeLamp"] + hand_edited("AlpacaBody") + a["AlpacaHead"] + a["AlpacaEyes"] + bear_at(CAFE_BEAR)
                  + c["CafeTable"] + c["CafeCups"] + c["CafeSketch"]))
