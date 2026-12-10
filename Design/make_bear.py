"""Draws the SchenkiBär bear as SVG, in a flat style: organic shapes, flat shade planes, no outlines.
Prints one of: bear (the whole bear holding a present, for previewing), birthday (its head with a party hat),
icon (the app icon: the bear's face fills the square, ears in the top corners, paws coming up from below
holding a present) or icon-rounded (the icon cut to the shape iOS shows it in, for the README). "layers <asset catalog>" writes the bears' parts as separate images, which
the app stacks and animates (BearFigure.swift, BirthdayBear.swift).

Regenerate the assets from the repository root:
    python3 Design/make_bear.py layers SchenkiBaer/Assets.xcassets
    swiftc -O Design/svg2png.swift -o /tmp/svg2png
    python3 Design/make_bear.py icon > /tmp/icon.svg
    /tmp/svg2png /tmp/icon.svg SchenkiBaer/Assets.xcassets/AppIcon.appiconset/AppIcon.png 1024 opaque
    python3 Design/make_bear.py icon-rounded > /tmp/icon-rounded.svg
    /tmp/svg2png /tmp/icon-rounded.svg Design/AppIcon-rounded.png 256
"""
import sys

# Grizzly fur: a light tone where the forms bulge toward the viewer, a mid tone, shade and deep shade.
# The same in light and dark mode, and the same as on the privacy policy page (romka.uber.space/SchenkiBaer).
FUR = dict(light="#835939", fur="#69482E", shade="#533823", deep="#3C2717", volume="head")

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


def defs(c):
    """Soft gradients that round the forms. They use the drawing's own coordinates (userSpaceOnUse), so
    every shape filled with the same one blends seamlessly with the others, e.g. the cheeks with the head."""
    def ball(name, cx, cy, r):
        return f"""
    <radialGradient id="{name}" gradientUnits="userSpaceOnUse" cx="{cx}" cy="{cy}" r="{r}" fx="{cx - r * 0.12:.0f}" fy="{cy - r * 0.18:.0f}">
      <stop offset="0" stop-color="{c['light']}"/>
      <stop offset="0.55" stop-color="{c['fur']}"/>
      <stop offset="1" stop-color="{c['shade']}"/>
    </radialGradient>"""
    return f"""
  <defs>{ball("head", 490, 470, 560)}{ball("icon", 490, 470, 720)}{ball("body", 470, 730, 330)}{ball("pawLeft", 320, 840, 130)}{ball("pawRight", 690, 840, 130)}{ball("footLeft", 350, 1010, 150)}{ball("footRight", 640, 1010, 150)}{ball("paw", 250, 900, 260)}{ball("ear", 240, 170, 170)}{ball("earRight", 784, 170, 170)}{ball("iconEar", 112, 102, 150)}{ball("iconEarRight", 912, 102, 150)}
    <radialGradient id="muzzle" gradientUnits="userSpaceOnUse" cx="500" cy="540" r="240">
      <stop offset="0" stop-color="#ECCBA6"/>
      <stop offset="0.6" stop-color="{MUZZLE}"/>
      <stop offset="1" stop-color="{MUZZLE_SHADE}"/>
    </radialGradient>
  </defs>"""


def face(c):
    """Eyes, brows, muzzle, nose, mouth and chin tuft, centered on x = 512 in a 1024 box."""
    return "".join(face_parts(c).values())


def face_parts(c):
    """The face as separately movable parts, in drawing order: each brow, each eye, each eye's highlights,
    cheeks (the fur that narrows the eyes from below), muzzle (with chin tuft), nose and mouth."""
    parts = {}
    # Each brow on its own, so one can be raised.
    parts["BrowLeft"] = f"""
    <path d="M302 352 C320 302 382 284 420 314 C384 310 338 324 302 352 Z" fill="{c['shade']}"/>"""
    parts["BrowRight"] = f"""
    <path d="M722 352 C704 302 642 284 604 314 C640 310 686 324 722 352 Z" fill="{c['shade']}"/>"""
    # Each eye with its highlights, so one can wink. The highlights move less than the eyes when the bear
    # looks around, as reflections do.
    parts["EyeLeft"] = f"""
    <ellipse cx="366" cy="424" rx="48" ry="56" fill="{EYE}"/>"""
    parts["EyeRight"] = f"""
    <ellipse cx="658" cy="424" rx="48" ry="56" fill="{EYE}"/>"""
    parts["GlintsLeft"] = f"""
    <circle cx="349" cy="402" r="17" fill="#FFFFFF" opacity="0.9"/>
    <circle cx="383" cy="439" r="7" fill="#FFFFFF" opacity="0.6"/>"""
    parts["GlintsRight"] = f"""
    <circle cx="641" cy="402" r="17" fill="#FFFFFF" opacity="0.9"/>
    <circle cx="675" cy="439" r="7" fill="#FFFFFF" opacity="0.6"/>"""
    parts["Cheeks"] = f"""
    <!-- cheeks narrowing the eyes from below, as in a happy smile -->
    <ellipse cx="366" cy="500" rx="72" ry="44" fill="url(#{c['volume']})"/>
    <ellipse cx="658" cy="500" rx="72" ry="44" fill="url(#{c['volume']})"/>"""
    parts["Muzzle"] = f"""
    <!-- muzzle and its shaded underside -->
    <path d="M512 440 C604 440 664 500 684 562 C704 630 684 702 602 728 C562 740 462 740 422 728
             C340 702 320 630 340 562 C360 500 420 440 512 440 Z" fill="url(#muzzle)"/>
    <path d="M346 640 C366 700 438 738 512 738 C586 738 658 700 678 640
             C646 692 584 708 512 708 C440 708 378 692 346 640 Z" fill="{MUZZLE_SHADE}"/>
    <!-- chin tuft -->
    <path d="M428 736 L448 774 L470 748 L490 790 L512 754 L534 790 L554 748 L576 774 L596 736
             C566 744 458 744 428 736 Z" fill="{c['shade']}"/>"""
    # The nose on its own, so it can give way to a profile nose when the head turns sideways.
    parts["Nose"] = f"""
    <path d="M436 522 C436 486 588 486 588 522 C588 562 548 594 512 598 C476 594 436 562 436 522 Z" fill="{NOSE}"/>
    <ellipse cx="488" cy="510" rx="30" ry="11" fill="{NOSE_SHINE}"/>"""
    # The mouth on its own, so it can twist while the bear ponders.
    parts["Mouth"] = f"""
    <!-- one smiling curve below the nose -->
    <path d="M458 622 C476 668 548 668 566 622"
          fill="none" stroke="{NOSE}" stroke-width="12" stroke-linecap="round" stroke-linejoin="round"/>"""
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
      <path d="{outline}" fill="url(#paw)"/>
      <path d="M250 846 C282 858 300 882 304 908 M302 866 C330 882 344 906 346 932 M342 904 C362 920 370 944 368 968"
            fill="none" stroke="{CLAW}" stroke-width="13" stroke-linecap="round"/>"""
    return f'<g transform="translate(1024 0) scale(-1 1)">{shape}</g>' if mirrored else shape


def icon(c):
    """The app icon, 1024 x 1024: the whole square is the bear's face."""
    c = dict(c, volume="icon")
    return f"""<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024" width="1024" height="1024">
{defs(c)}
  <rect width="1024" height="1024" fill="url(#icon)"/>
  <!-- ears in the top corners, each casting a shadow on the head -->
  <circle cx="134" cy="124" r="130" fill="{c['deep']}" opacity="0.55"/>
  <circle cx="890" cy="124" r="130" fill="{c['deep']}" opacity="0.55"/>
  <circle cx="112" cy="102" r="130" fill="url(#iconEar)"/>
  <circle cx="912" cy="102" r="130" fill="url(#iconEarRight)"/>
  <ellipse cx="134" cy="126" rx="70" ry="64" fill="{c['deep']}"/>
  <ellipse cx="890" cy="126" rx="70" ry="64" fill="{c['deep']}"/>
  <!-- the tuft on top of the head, a shade darker so it shows against the face -->
  <path d="M424 168 L456 104 L484 146 L512 62 L540 146 L568 104 L600 168 C560 152 464 152 424 168 Z" fill="{c['shade']}"/>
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
    return ears(c) + head_shape(c)


def ears(c):
    """The ears, behind the head, in a 1024 box."""
    return f"""
    <circle cx="220" cy="180" r="140" fill="url(#ear)"/>
    <circle cx="804" cy="180" r="140" fill="url(#earRight)"/>
    <ellipse cx="240" cy="200" rx="78" ry="72" fill="{c['deep']}"/>
    <ellipse cx="784" cy="200" rx="78" ry="72" fill="{c['deep']}"/>"""


def head_shape(c):
    """The head itself, without the ears, in a 1024 box."""
    return f"""
    <!-- head with fur tufts at the cheeks, rounded by its gradient -->
    <path d="M512 90 C760 90 930 200 960 420 C985 600 940 760 860 840 L905 880 L830 878 L852 935 L770 905
             C700 960 600 985 512 985 C424 985 324 960 254 905 L172 935 L194 878 L119 880 L164 840
             C84 760 39 600 64 420 C94 200 264 90 512 90 Z" fill="url(#head)"/>
    <!-- a tuft on top, like the ones at the neck -->
    <path d="M436 106 L462 60 L486 94 L512 34 L538 94 L562 60 L588 106 Z" fill="url(#head)"/>"""


def bear_parts():
    """The whole bear sitting and holding a present, as separately movable parts in drawing order.
    The app stacks them (BearFigure.swift) to animate the bear; the parts share one canvas."""
    c = FUR
    parts = {}
    parts["Body"] = f"""
  <!-- feet -->
  <path d="M250 1040 C250 990 300 965 370 965 C440 965 480 995 480 1040 C480 1080 440 1100 365 1100 C290 1100 250 1080 250 1040 Z" fill="url(#footLeft)"/>
  <path d="M774 1040 C774 990 724 965 654 965 C584 965 544 995 544 1040 C544 1080 584 1100 659 1100 C734 1100 774 1080 774 1040 Z" fill="url(#footRight)"/>
  <path d="M290 1000 v26 M330 990 v28 M370 996 v26 M734 1000 v26 M694 990 v28 M654 996 v26"
        fill="none" stroke="{CLAW}" stroke-width="12" stroke-linecap="round"/>
  <!-- body -->
  <path d="M512 560 C700 560 822 700 832 870 C842 1000 760 1060 512 1060 C264 1060 182 1000 192 870 C202 700 324 560 512 560 Z" fill="url(#body)"/>
  <!-- the head's shadow on the chest -->
  <ellipse cx="512" cy="614" rx="175" ry="50" fill="{c['deep']}" opacity="0.35"/>"""
    # Ears apart from the head, so they can shift as the head turns to profile.
    parts["Ears"] = f'<g transform="{BEAR_HEAD}">{ears(c)}\n  </g>'
    parts["Head"] = f'<g transform="{BEAR_HEAD}">{head_shape(c)}\n  </g>'
    for name, fragment in face_parts(c).items():
        parts[name] = f'<g transform="{BEAR_HEAD}">{fragment}\n  </g>'
    parts["Present"] = present(372, 790, 280, 210)
    # The paws are separate, so each can move on its own: resting on the belly or gripping the present's
    # sides, they are drawn there (centres at about 330 864 and 694 864 on the canvas).
    parts["PawLeft"] = f"""
  <path d="M250 880 C240 820 280 770 340 770 C392 770 420 810 418 860 C416 910 390 950 340 955 C290 958 258 930 250 880 Z" transform="translate(0 14)" fill="{c['deep']}" opacity="0.55"/>
  <path d="M250 880 C240 820 280 770 340 770 C392 770 420 810 418 860 C416 910 390 950 340 955 C290 958 258 930 250 880 Z" fill="url(#pawLeft)"/>
  <path d="M376 800 C400 812 412 832 414 852 M384 846 C404 858 414 878 412 898 M376 890 C394 902 400 922 396 940"
        fill="none" stroke="{CLAW}" stroke-width="11" stroke-linecap="round"/>"""
    parts["PawRight"] = f"""
  <path d="M774 880 C784 820 744 770 684 770 C632 770 604 810 606 860 C608 910 634 950 684 955 C734 958 766 930 774 880 Z" transform="translate(0 14)" fill="{c['deep']}" opacity="0.55"/>
  <path d="M774 880 C784 820 744 770 684 770 C632 770 604 810 606 860 C608 910 634 950 684 955 C734 958 766 930 774 880 Z" fill="url(#pawRight)"/>
  <path d="M648 800 C624 812 612 832 610 852 M640 846 C620 858 610 878 612 898 M648 890 C630 902 624 922 628 940"
        fill="none" stroke="{CLAW}" stroke-width="11" stroke-linecap="round"/>"""
    # The paws turned round, palms to the viewer: the same outline, a big pad and four toe beans instead of the
    # claws. The app lays them over the paws when the bear shows its palms (BearPose.palms).
    for name, mirrored in (("PalmLeft", False), ("PalmRight", True)):
        parts[name] = palm(mirrored)
    return parts


def palm(mirrored):
    """The left paw's palm, or the right one's, mirrored around the bear's middle (x 512)."""
    def x(value):
        return 1024 - value if mirrored else value

    def path(points):
        """Absolute "M x y C x y x y x y … Z" with the x coordinates mirrored if need be."""
        out, numbers = [], []
        for token in points.split():
            if token[0].isalpha():
                out.append(token[0])
                token = token[1:]
                if not token:
                    continue
            numbers.append(float(token))
            if len(numbers) == 2:
                out.append(f"{x(numbers[0]):g} {numbers[1]:g}")
                numbers = []
        return " ".join(out)

    outline = path("M250 880 C240 820 280 770 340 770 C392 770 420 810 418 860 C416 910 390 950 340 955 C290 958 258 930 250 880 Z")
    pad = path("M298 900 C294 870 316 852 334 852 C352 852 374 870 370 900 C368 922 350 930 334 922 C318 930 300 922 298 900 Z")
    toes = [(288, 836, -28), (318, 810, -10), (352, 810, 10), (382, 836, 28)]
    beans = "".join(f'<ellipse cx="{x(cx)}" cy="{cy}" rx="15" ry="19" transform="rotate({-angle if mirrored else angle} {x(cx)} {cy})" fill="{MUZZLE}"/>'
                    for cx, cy, angle in toes)
    return f"""
  <path d="{outline}" transform="translate(0 14)" fill="{FUR['deep']}" opacity="0.55"/>
  <path d="{outline}" fill="url(#{'pawRight' if mirrored else 'pawLeft'})"/>
  <path d="{pad}" fill="{MUZZLE}"/>
  {beans}"""


# The birthday bear: the head alone with a party hat, on a canvas with room above the ears for the hat.
BIRTHDAY_VIEWBOX = "40 -220 944 1210"


def birthday_parts():
    c = FUR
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


def squircle(size=1024, exponent=5, steps=360):
    """The outline of an iOS app icon: a superellipse, whose corners curve more gently than a rounded rectangle."""
    import math
    half = size / 2
    points = []
    for step in range(steps):
        angle = 2 * math.pi * step / steps
        c, s_ = math.cos(angle), math.sin(angle)
        x = half + half * math.copysign(abs(c) ** (2 / exponent), c)
        y = half + half * math.copysign(abs(s_) ** (2 / exponent), s_)
        points.append(f"{x:.1f} {y:.1f}")
    return "M" + " L".join(points) + " Z"


def rounded(icon_svg):
    """The app icon cut to the shape iOS shows it in, with transparent corners, e.g. for the README."""
    opening, _, rest = icon_svg.partition(">")
    body = rest.rsplit("</svg>", 1)[0]
    return f"""{opening}>
  <clipPath id="squircle"><path d="{squircle()}"/></clipPath>
  <g clip-path="url(#squircle)">{body}  </g>
</svg>"""


def svg(viewbox, body):
    width, height = viewbox.split()[2:]
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{viewbox}" width="{width}" height="{height}">{defs(FUR)}{body}\n</svg>'


def write_layers(catalog):
    """Writes each part as its own vector image set, named Bear<Part> and BirthdayBear<Part>."""
    import json, os
    # Nose and mouth are drawn by the app itself (BearFigure.swift), with the same shapes, so they can change
    # into their profile shapes as the head turns.
    layers = [("Bear" + name, svg(BEAR_VIEWBOX, part)) for name, part in bear_parts().items() if name not in ("Nose", "Mouth")]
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


# Only when run as a script: Design/make_scenes.py imports the colors and shapes.
if __name__ == "__main__":
    out = sys.argv[1]
    if out == "bear":
        print(svg(BEAR_VIEWBOX, "".join(bear_parts().values())))
    elif out == "birthday":
        print(svg(BIRTHDAY_VIEWBOX, "".join(birthday_parts().values())))
    elif out == "layers":
        write_layers(sys.argv[2])
    elif out == "icon":
        print(icon(FUR))
    elif out == "icon-rounded":
        print(rounded(icon(FUR)))
