"""Draws the SchenkiBär bear as SVG, in a flat style: organic shapes, flat shade planes, no outlines.
Prints one of: bear (the whole bear holding a present, for previewing), birthday (its head with a party hat),
icon (the app icon: the bear's face fills the square, ears in the top corners, paws coming up from below
holding a present) or icon-dark (the same in darker tones). "layers <asset catalog>" writes the bears'
parts as separate images, which the app stacks and animates (BearFigure.swift, BirthdayBear.swift).

Regenerate the assets from the repository root:
    python3 Design/make_bear.py layers SchenkiBaer/Assets.xcassets
    swiftc -O Design/svg2png.swift -o /tmp/svg2png
    python3 Design/make_bear.py icon > /tmp/icon.svg
    python3 Design/make_bear.py icon-dark > /tmp/icon-dark.svg
    /tmp/svg2png /tmp/icon.svg SchenkiBaer/Assets.xcassets/AppIcon.appiconset/AppIcon.png 1024 opaque
    /tmp/svg2png /tmp/icon-dark.svg SchenkiBaer/Assets.xcassets/AppIcon.appiconset/AppIcon-Dark.png 1024 opaque
"""
import sys

out = sys.argv[1]

# Grizzly fur: a mid tone, shade and deep shade.
LIGHT = dict(fur="#76594A", shade="#5F4639", deep="#45322A")
DARK = dict(fur="#5E4639", shade="#4A362C", deep="#35251E")

MUZZLE = "#DDB58C"
MUZZLE_SHADE = "#C4976E"
NOSE = "#2A211D"
NOSE_SHINE = "#4F433E"
EYE = "#211A16"
CLAW = "#33251E"
VIOLET = "#6E3FA3"
VIOLET_LIGHT = "#8A5CC2"
VIOLET_DARK = "#56308A"
HONEY = "#E8A93C"
HONEY_DARK = "#C98A22"


def tufts(c, points, size=26):
    """Fur texture: little tufts of three hairs fanning upwards, in the shade tone. Each point is (x, y, lean),
    lean tilting the tuft left (negative) or right."""
    paths = []
    for x, y, lean in points:
        for spread in (-0.5, 0, 0.5):
            bx, by = x + spread * size, y + size * 0.45
            tx, ty = x + (spread * 1.5 + lean) * size, y - size * 0.55
            cx, cy = x + (spread * 1.1 + lean * 0.3) * size, y
            paths.append(f"M{bx:.0f} {by:.0f} Q{cx:.0f} {cy:.0f} {tx:.0f} {ty:.0f}")
    return f"""
    <!-- fur texture -->
    <path d="{' '.join(paths)}" fill="none" stroke="{c['shade']}" stroke-width="{size * 0.32:.0f}" stroke-linecap="round" opacity="0.8"/>"""


# Where the head's fur tufts go, in its 1024 box: forehead, temples and cheeks, around the face.
HEAD_TUFTS = [(512, 190, 0), (410, 225, -0.3), (614, 225, 0.3), (300, 270, -0.4), (724, 270, 0.4), (512, 300, 0),
              (200, 360, -0.5), (824, 360, 0.5), (190, 500, -0.4), (834, 500, 0.4), (240, 630, -0.3), (784, 630, 0.3),
              (320, 780, -0.2), (704, 780, 0.2)]


def face(c):
    """Eyes, brows, muzzle, nose, mouth and chin tuft, centered on x = 512 in a 1024 box."""
    return "".join(face_parts(c).values())


def face_parts(c):
    """The face as separately movable parts, in drawing order: brows, eyes, cheeks (the fur that narrows
    the eyes from below) and muzzle (with nose, mouth and chin tuft)."""
    parts = {}
    parts["Brows"] = f"""
    <!-- brows, raised high in amazement -->
    <path d="M316 368 C334 318 396 300 434 330 C398 326 352 340 316 368 Z" fill="{c['shade']}"/>
    <path d="M708 368 C690 318 628 300 590 330 C626 326 672 340 708 368 Z" fill="{c['shade']}"/>"""
    parts["Eyes"] = f"""
    <!-- eyes, with their highlights -->
    <ellipse cx="372" cy="428" rx="39" ry="45" fill="{EYE}"/>
    <ellipse cx="652" cy="428" rx="39" ry="45" fill="{EYE}"/>
    <circle cx="358" cy="410" r="14" fill="#FFFFFF" opacity="0.9"/>
    <circle cx="638" cy="410" r="14" fill="#FFFFFF" opacity="0.9"/>
    <circle cx="386" cy="440" r="6" fill="#FFFFFF" opacity="0.6"/>
    <circle cx="666" cy="440" r="6" fill="#FFFFFF" opacity="0.6"/>"""
    parts["Cheeks"] = f"""
    <!-- cheeks narrowing the eyes from below, as in a happy smile -->
    <ellipse cx="372" cy="490" rx="60" ry="38" fill="{c['fur']}"/>
    <ellipse cx="652" cy="490" rx="60" ry="38" fill="{c['fur']}"/>"""
    parts["Muzzle"] = f"""
    <!-- muzzle and its shaded underside -->
    <path d="M512 440 C604 440 664 500 684 562 C704 630 684 702 602 728 C562 740 462 740 422 728
             C340 702 320 630 340 562 C360 500 420 440 512 440 Z" fill="{MUZZLE}"/>
    <path d="M346 640 C366 700 438 738 512 738 C586 738 658 700 678 640
             C646 692 584 708 512 708 C440 708 378 692 346 640 Z" fill="{MUZZLE_SHADE}"/>
    <!-- nose -->
    <path d="M436 522 C436 486 588 486 588 522 C588 562 548 594 512 598 C476 594 436 562 436 522 Z" fill="{NOSE}"/>
    <ellipse cx="488" cy="510" rx="30" ry="11" fill="{NOSE_SHINE}"/>
    <!-- mouth: one smiling curve below the nose -->
    <path d="M458 622 C476 668 548 668 566 622"
          fill="none" stroke="{NOSE}" stroke-width="12" stroke-linecap="round" stroke-linejoin="round"/>
    <!-- chin tuft -->
    <path d="M428 736 L448 774 L470 748 L490 790 L512 754 L534 790 L554 748 L576 774 L596 736
             C566 744 458 744 428 736 Z" fill="{c['shade']}"/>"""
    return parts


def present(x, y, width, height):
    """A violet present with a honey ribbon and bow; (x, y) is the top left of the box below the lid."""
    lid_x, lid_w, lid_h = x - width * 0.07, width * 1.14, height * 0.3
    lid_y = y - lid_h * 0.55
    mid = x + width / 2
    ribbon = width * 0.14
    bow = width * 0.32
    return f"""
    <rect x="{x}" y="{y}" width="{width}" height="{height}" rx="{width * 0.06}" fill="{VIOLET}"/>
    <rect x="{x + width * 0.68}" y="{y}" width="{width * 0.32}" height="{height}" rx="{width * 0.06}" fill="{VIOLET_DARK}"/>
    <rect x="{lid_x}" y="{lid_y}" width="{lid_w}" height="{lid_h}" rx="{width * 0.05}" fill="{VIOLET_LIGHT}"/>
    <rect x="{mid - ribbon / 2}" y="{lid_y}" width="{ribbon}" height="{y + height - lid_y}" fill="{HONEY}"/>
    <path d="M{mid} {lid_y + 4} C{mid - bow * 0.55} {lid_y - bow * 0.95} {mid - bow * 1.35} {lid_y - bow * 0.75}
             {mid - bow * 1.05} {lid_y - 2} C{mid - bow * 0.8} {lid_y + bow * 0.3} {mid - bow * 0.35} {lid_y + bow * 0.15} {mid} {lid_y + 4} Z" fill="{HONEY}"/>
    <path d="M{mid} {lid_y + 4} C{mid + bow * 0.55} {lid_y - bow * 0.95} {mid + bow * 1.35} {lid_y - bow * 0.75}
             {mid + bow * 1.05} {lid_y - 2} C{mid + bow * 0.8} {lid_y + bow * 0.3} {mid + bow * 0.35} {lid_y + bow * 0.15} {mid} {lid_y + 4} Z" fill="{HONEY}"/>
    <path d="M{mid} {lid_y + 4} C{mid - bow * 0.4} {lid_y - bow * 0.35} {mid - bow * 0.8} {lid_y - bow * 0.3} {mid - bow * 0.95} {lid_y - 2}
             C{mid - bow * 0.6} {lid_y + bow * 0.1} {mid - bow * 0.3} {lid_y + bow * 0.1} {mid} {lid_y + 4} Z" fill="{HONEY_DARK}"/>
    <path d="M{mid} {lid_y + 4} C{mid + bow * 0.4} {lid_y - bow * 0.35} {mid + bow * 0.8} {lid_y - bow * 0.3} {mid + bow * 0.95} {lid_y - 2}
             C{mid + bow * 0.6} {lid_y + bow * 0.1} {mid + bow * 0.3} {lid_y + bow * 0.1} {mid} {lid_y + 4} Z" fill="{HONEY_DARK}"/>
    <ellipse cx="{mid}" cy="{lid_y + 4}" rx="{bow * 0.2}" ry="{bow * 0.17}" fill="{HONEY_DARK}"/>"""


def paw(c, mirrored):
    """A paw reaching up from below the bottom edge of a 1024 box, gripping from the left (or the right)."""
    outline = "M50 1060 C40 940 110 840 220 815 C310 796 392 830 408 892 C420 940 410 1000 396 1060 Z"
    shape = f"""
      <path d="{outline}" transform="translate(10 -16)" fill="{c['deep']}" opacity="0.55"/>
      <path d="{outline}" fill="{c['fur']}"/>
      <path d="M50 1060 C40 940 110 840 220 815 C170 870 140 960 150 1060 Z" fill="{c['shade']}"/>
      <path d="M250 846 C282 858 300 882 304 908 M302 866 C330 882 344 906 346 932 M342 904 C362 920 370 944 368 968"
            fill="none" stroke="{CLAW}" stroke-width="13" stroke-linecap="round"/>"""
    return f'<g transform="translate(1024 0) scale(-1 1)">{shape}</g>' if mirrored else shape


def icon(c):
    """The app icon, 1024 x 1024: the whole square is the bear's face."""
    return f"""<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024" width="1024" height="1024">
  <rect width="1024" height="1024" fill="{c['fur']}"/>
  <!-- the shaded lower cheeks -->
  <path d="M1024 470 C930 560 880 690 770 790 L1024 820 Z" fill="{c['shade']}"/>
  <path d="M0 640 C80 700 150 760 200 810 L0 830 Z" fill="{c['shade']}"/>
  <!-- ears in the top corners, each casting a shadow on the head -->
  <circle cx="134" cy="124" r="130" fill="{c['deep']}" opacity="0.55"/>
  <circle cx="890" cy="124" r="130" fill="{c['deep']}" opacity="0.55"/>
  <circle cx="112" cy="102" r="130" fill="{c['fur']}"/>
  <circle cx="912" cy="102" r="130" fill="{c['fur']}"/>
  <ellipse cx="134" cy="126" rx="70" ry="64" fill="{c['deep']}"/>
  <ellipse cx="890" cy="126" rx="70" ry="64" fill="{c['deep']}"/>
  {tufts(c, HEAD_TUFTS + [(512, 90, 0), (330, 140, -0.2), (694, 140, 0.2), (80, 560, -0.5), (944, 560, 0.5), (110, 700, -0.4), (914, 700, 0.4)], 30)}
  {face(c)}
  {present(362, 846, 300, 220)}
  {paw(c, False)}
  {paw(c, True)}
</svg>"""


# The whole bear's canvas, and the transform that places its head (drawn in a 1024 box) on it.
BEAR_VIEWBOX = "150 40 724 1090"
BEAR_HEAD = "translate(512 40) scale(0.62) translate(-512 0)"


def head(c):
    """Ears and head with fur tufts at the cheeks, in a 1024 box."""
    return f"""
    <!-- ears behind the head -->
    <circle cx="220" cy="180" r="140" fill="{c['fur']}"/>
    <circle cx="804" cy="180" r="140" fill="{c['fur']}"/>
    <ellipse cx="240" cy="200" rx="78" ry="72" fill="{c['deep']}"/>
    <ellipse cx="784" cy="200" rx="78" ry="72" fill="{c['deep']}"/>
    <!-- head with fur tufts at the cheeks -->
    <path d="M512 90 C760 90 930 200 960 420 C985 600 940 760 860 840 L905 880 L830 878 L852 935 L770 905
             C700 960 600 985 512 985 C424 985 324 960 254 905 L172 935 L194 878 L119 880 L164 840
             C84 760 39 600 64 420 C94 200 264 90 512 90 Z" fill="{c['fur']}"/>
    <path d="M960 420 C985 600 940 760 860 840 L905 880 L830 878 L852 935 L770 905 C850 800 920 640 948 360 C955 380 958 400 960 420 Z" fill="{c['shade']}"/>{tufts(c, HEAD_TUFTS, 34)}"""


def bear_parts():
    """The whole bear sitting and holding a present, as separately movable parts in drawing order.
    The app stacks them (BearFigure.swift) to animate the bear; the parts share one canvas."""
    c = LIGHT
    parts = {}
    parts["Body"] = f"""
  <!-- feet -->
  <path d="M250 1040 C250 990 300 965 370 965 C440 965 480 995 480 1040 C480 1080 440 1100 365 1100 C290 1100 250 1080 250 1040 Z" fill="{c['shade']}"/>
  <path d="M774 1040 C774 990 724 965 654 965 C584 965 544 995 544 1040 C544 1080 584 1100 659 1100 C734 1100 774 1080 774 1040 Z" fill="{c['shade']}"/>
  <path d="M290 1000 v26 M330 990 v28 M370 996 v26 M734 1000 v26 M694 990 v28 M654 996 v26"
        fill="none" stroke="{CLAW}" stroke-width="12" stroke-linecap="round"/>
  <!-- body -->
  <path d="M512 560 C700 560 822 700 832 870 C842 1000 760 1060 512 1060 C264 1060 182 1000 192 870 C202 700 324 560 512 560 Z" fill="{c['fur']}"/>
  <path d="M832 870 C842 1000 760 1060 512 1060 C640 1030 760 960 790 700 C818 750 828 810 832 870 Z" fill="{c['shade']}"/>{tufts(c, [(512, 640, 0), (400, 670, -0.3), (624, 670, 0.3), (290, 720, -0.4), (250, 1000, -0.3), (470, 1035, -0.1), (560, 1035, 0.1)], 24)}"""
    parts["Head"] = f'<g transform="{BEAR_HEAD}">{head(c)}\n  </g>'
    for name, fragment in face_parts(c).items():
        parts[name] = f'<g transform="{BEAR_HEAD}">{fragment}\n  </g>'
    parts["Present"] = present(372, 790, 280, 210)
    parts["Paws"] = f"""
  <!-- paws gripping the present's sides -->
  <path d="M250 880 C240 820 280 770 340 770 C392 770 420 810 418 860 C416 910 390 950 340 955 C290 958 258 930 250 880 Z" transform="translate(0 14)" fill="{c['deep']}" opacity="0.55"/>
  <path d="M774 880 C784 820 744 770 684 770 C632 770 604 810 606 860 C608 910 634 950 684 955 C734 958 766 930 774 880 Z" transform="translate(0 14)" fill="{c['deep']}" opacity="0.55"/>
  <path d="M250 880 C240 820 280 770 340 770 C392 770 420 810 418 860 C416 910 390 950 340 955 C290 958 258 930 250 880 Z" fill="{c['fur']}"/>
  <path d="M774 880 C784 820 744 770 684 770 C632 770 604 810 606 860 C608 910 634 950 684 955 C734 958 766 930 774 880 Z" fill="{c['fur']}"/>
  <path d="M376 800 C400 812 412 832 414 852 M384 846 C404 858 414 878 412 898 M376 890 C394 902 400 922 396 940
           M648 800 C624 812 612 832 610 852 M640 846 C620 858 610 878 612 898 M648 890 C630 902 624 922 628 940"
        fill="none" stroke="{CLAW}" stroke-width="11" stroke-linecap="round"/>"""
    return parts


# The birthday bear: the head alone with a party hat, on a canvas with room above the ears for the hat.
BIRTHDAY_VIEWBOX = "40 -220 944 1210"


def birthday_parts():
    c = LIGHT
    return {
        "Head": head(c) + face(c),
        "Hat": f"""
  <!-- party hat, tilted a little, its base resting between the ears -->
  <path d="M392 168 L560 -150 L652 128 C580 150 470 162 392 168 Z" fill="{VIOLET}"/>
  <path d="M560 -150 L652 128 C620 138 590 144 560 148 Z" fill="{VIOLET_DARK}"/>
  <circle cx="500" cy="60" r="20" fill="{HONEY}"/>
  <circle cx="574" cy="20" r="17" fill="{HONEY}"/>
  <circle cx="540" cy="-60" r="15" fill="{HONEY}"/>
  <circle cx="460" cy="130" r="16" fill="{HONEY}"/>
  <circle cx="600" cy="110" r="16" fill="{HONEY}"/>
  <path d="M384 172 C470 166 580 150 660 126 L664 146 C584 172 470 188 388 192 Z" fill="{HONEY}"/>
  <circle cx="560" cy="-160" r="36" fill="{HONEY}"/>
  <circle cx="548" cy="-172" r="12" fill="#FFFFFF" opacity="0.5"/>""",
    }


def svg(viewbox, body):
    width, height = viewbox.split()[2:]
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{viewbox}" width="{width}" height="{height}">{body}\n</svg>'


def write_layers(catalog):
    """Writes each part as its own vector image set, named Bear<Part> and BirthdayBear<Part>."""
    import json, os
    layers = [("Bear" + name, svg(BEAR_VIEWBOX, part)) for name, part in bear_parts().items()]
    layers += [("BirthdayBear" + name, svg(BIRTHDAY_VIEWBOX, part)) for name, part in birthday_parts().items()]
    for name, content in layers:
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


if out == "bear":
    print(svg(BEAR_VIEWBOX, "".join(bear_parts().values())))
elif out == "birthday":
    print(svg(BIRTHDAY_VIEWBOX, "".join(birthday_parts().values())))
elif out == "layers":
    write_layers(sys.argv[2])
elif out == "icon":
    print(icon(LIGHT))
elif out == "icon-dark":
    print(icon(DARK))
