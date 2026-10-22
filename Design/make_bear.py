"""Draws the SchenkiBär bear as SVG. Prints one of: bear (the whole bear, transparent, the empty screens'
"Bear" image), icon (the app icon: the bear's face fills the square, ears in the top corners, paws coming up
from below holding a present) or icon-dark (the same in darker tones).

Regenerate the assets from the repository root:
    python3 Design/make_bear.py bear > SchenkiBaer/Assets.xcassets/Bear.imageset/Bear.svg
    swiftc -O Design/svg2png.swift -o /tmp/svg2png
    python3 Design/make_bear.py icon > /tmp/icon.svg
    python3 Design/make_bear.py icon-dark > /tmp/icon-dark.svg
    /tmp/svg2png /tmp/icon.svg SchenkiBaer/Assets.xcassets/AppIcon.appiconset/AppIcon.png 1024 opaque
    /tmp/svg2png /tmp/icon-dark.svg SchenkiBaer/Assets.xcassets/AppIcon.appiconset/AppIcon-Dark.png 1024 opaque
"""
import sys

out = sys.argv[1]

FUR = "#8A5A3B"
FUR_DARK = "#6B4029"
FUR_LIGHT = "#D9B48E"
INK = "#3A2217"
VIOLET = "#6E3FA3"
VIOLET_LIGHT = "#8A5CC2"
HONEY = "#E8A93C"
HONEY_DARK = "#C98A22"
CHEEK = "#E9967F"

defs = f"""
  <defs>
    <radialGradient id="shimmer" cx="0.32" cy="0.25" r="0.75">
      <stop offset="0" stop-color="#C9B0FF" stop-opacity="0.55"/>
      <stop offset="0.45" stop-color="#B89CF2" stop-opacity="0.18"/>
      <stop offset="1" stop-color="#B89CF2" stop-opacity="0"/>
    </radialGradient>
    <linearGradient id="box" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0" stop-color="{VIOLET_LIGHT}"/>
      <stop offset="1" stop-color="{VIOLET}"/>
    </linearGradient>
    <linearGradient id="iconBackground" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0" stop-color="#FBF5EC"/>
      <stop offset="1" stop-color="#EBDCC8"/>
    </linearGradient>
  </defs>"""

# The bear, drawn in a 1024 x 1060 box: ears, head, body, feet, then the present held by both paws.
bear = f"""
  <g id="bear">
    <!-- feet -->
    <ellipse cx="365" cy="985" rx="88" ry="56" fill="{FUR_DARK}"/>
    <ellipse cx="659" cy="985" rx="88" ry="56" fill="{FUR_DARK}"/>
    <ellipse cx="365" cy="992" rx="46" ry="30" fill="{FUR_LIGHT}"/>
    <ellipse cx="659" cy="992" rx="46" ry="30" fill="{FUR_LIGHT}"/>
    <!-- body -->
    <ellipse cx="512" cy="790" rx="285" ry="230" fill="{FUR}"/>
    <ellipse cx="512" cy="815" rx="185" ry="165" fill="{FUR_LIGHT}" opacity="0.55"/>
    <!-- ears -->
    <circle cx="322" cy="225" r="88" fill="{FUR}"/>
    <circle cx="702" cy="225" r="88" fill="{FUR}"/>
    <circle cx="326" cy="231" r="48" fill="{FUR_LIGHT}"/>
    <circle cx="698" cy="231" r="48" fill="{FUR_LIGHT}"/>
    <!-- head -->
    <ellipse cx="512" cy="420" rx="245" ry="225" fill="{FUR}"/>
    <ellipse cx="512" cy="420" rx="245" ry="225" fill="url(#shimmer)"/>
    <!-- muzzle, nose, mouth -->
    <ellipse cx="512" cy="505" rx="112" ry="84" fill="{FUR_LIGHT}"/>
    <ellipse cx="512" cy="466" rx="40" ry="28" fill="{INK}"/>
    <ellipse cx="499" cy="457" rx="12" ry="7" fill="#FFFFFF" opacity="0.55"/>
    <path d="M512 494 V520 M512 520 q-26 26 -54 8 M512 520 q26 26 54 8"
          fill="none" stroke="{INK}" stroke-width="11" stroke-linecap="round" stroke-linejoin="round"/>
    <!-- eyes and cheeks -->
    <circle cx="425" cy="392" r="24" fill="{INK}"/>
    <circle cx="599" cy="392" r="24" fill="{INK}"/>
    <circle cx="417" cy="383" r="8" fill="#FFFFFF"/>
    <circle cx="591" cy="383" r="8" fill="#FFFFFF"/>
    <ellipse cx="380" cy="470" rx="34" ry="20" fill="{CHEEK}" opacity="0.45"/>
    <ellipse cx="644" cy="470" rx="34" ry="20" fill="{CHEEK}" opacity="0.45"/>
    <!-- present -->
    <rect x="377" y="668" width="270" height="215" rx="20" fill="url(#box)"/>
    <rect x="357" y="632" width="310" height="66" rx="16" fill="{VIOLET_LIGHT}"/>
    <rect x="357" y="684" width="310" height="14" fill="#000000" opacity="0.12"/>
    <rect x="492" y="632" width="40" height="251" fill="{HONEY}"/>
    <!-- bow -->
    <path d="M512 632 C455 545 368 560 400 628 C418 660 470 650 512 632 Z" fill="{HONEY}" stroke="{HONEY_DARK}" stroke-width="9" stroke-linejoin="round"/>
    <path d="M512 632 C569 545 656 560 624 628 C606 660 554 650 512 632 Z" fill="{HONEY}" stroke="{HONEY_DARK}" stroke-width="9" stroke-linejoin="round"/>
    <ellipse cx="512" cy="632" rx="26" ry="22" fill="{HONEY_DARK}"/>
    <!-- paws holding the present -->
    <ellipse cx="375" cy="760" rx="62" ry="70" fill="{FUR_DARK}"/>
    <ellipse cx="649" cy="760" rx="62" ry="70" fill="{FUR_DARK}"/>
    <ellipse cx="375" cy="760" rx="62" ry="70" fill="url(#shimmer)" opacity="0.6"/>
    <ellipse cx="649" cy="760" rx="62" ry="70" fill="url(#shimmer)" opacity="0.6"/>
    <path d="M352 806 v20 M375 810 v22 M398 806 v20 M626 806 v20 M649 810 v22 M672 806 v20"
          fill="none" stroke="{INK}" stroke-opacity="0.35" stroke-width="7" stroke-linecap="round"/>
  </g>"""


def face(fur, fur_dark, shimmer_opacity):
    """The app icon, 1024 x 1024: the whole square is the bear's face."""
    return f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024" width="1024" height="1024">{defs}
  <!-- face, with the violet shimmer of the fur -->
  <rect width="1024" height="1024" fill="{fur}"/>
  <rect width="1024" height="1024" fill="url(#shimmer)" opacity="{shimmer_opacity}"/>
  <!-- ears in the top corners -->
  <circle cx="150" cy="150" r="185" fill="{fur_dark}"/>
  <circle cx="874" cy="150" r="185" fill="{fur_dark}"/>
  <circle cx="170" cy="170" r="105" fill="{FUR_LIGHT}"/>
  <circle cx="854" cy="170" r="105" fill="{FUR_LIGHT}"/>
  <!-- eyes and cheeks -->
  <circle cx="352" cy="430" r="44" fill="{INK}"/>
  <circle cx="672" cy="430" r="44" fill="{INK}"/>
  <circle cx="337" cy="414" r="15" fill="#FFFFFF"/>
  <circle cx="657" cy="414" r="15" fill="#FFFFFF"/>
  <ellipse cx="262" cy="575" rx="62" ry="36" fill="{CHEEK}" opacity="0.5"/>
  <ellipse cx="762" cy="575" rx="62" ry="36" fill="{CHEEK}" opacity="0.5"/>
  <!-- muzzle, nose, mouth -->
  <ellipse cx="512" cy="580" rx="185" ry="135" fill="{FUR_LIGHT}"/>
  <ellipse cx="512" cy="515" rx="68" ry="46" fill="{INK}"/>
  <ellipse cx="490" cy="500" rx="20" ry="11" fill="#FFFFFF" opacity="0.55"/>
  <path d="M512 560 V600 M512 600 q-40 42 -86 12 M512 600 q40 42 86 12"
        fill="none" stroke="{INK}" stroke-width="16" stroke-linecap="round" stroke-linejoin="round"/>
  <!-- present, coming up from below -->
  <rect x="362" y="822" width="300" height="240" rx="24" fill="url(#box)"/>
  <rect x="340" y="782" width="344" height="74" rx="18" fill="{VIOLET_LIGHT}"/>
  <rect x="340" y="842" width="344" height="14" fill="#000000" opacity="0.12"/>
  <rect x="490" y="782" width="44" height="260" fill="{HONEY}"/>
  <path d="M512 784 C452 690 360 708 394 780 C414 816 470 804 512 784 Z" fill="{HONEY}" stroke="{HONEY_DARK}" stroke-width="10" stroke-linejoin="round"/>
  <path d="M512 784 C572 690 664 708 630 780 C610 816 554 804 512 784 Z" fill="{HONEY}" stroke="{HONEY_DARK}" stroke-width="10" stroke-linejoin="round"/>
  <ellipse cx="512" cy="784" rx="30" ry="25" fill="{HONEY_DARK}"/>
  <!-- paws in the bottom corners, reaching up from below the edge to hold the present -->
  <ellipse cx="250" cy="985" rx="150" ry="165" fill="{fur_dark}"/>
  <ellipse cx="774" cy="985" rx="150" ry="165" fill="{fur_dark}"/>
  <path d="M300 866 v28 M340 888 v28 M372 924 v24 M724 866 v28 M684 888 v28 M652 924 v24"
        fill="none" stroke="{INK}" stroke-opacity="0.35" stroke-width="12" stroke-linecap="round"/>
</svg>'''

if out == "bear":
    print(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="220 120 584 940" width="584" height="940">{defs}{bear}\n</svg>')
elif out == "icon":
    print(face(FUR, FUR_DARK, 1))
elif out == "icon-dark":
    print(face("#6A4430", "#4E2F1F", 0.6))
