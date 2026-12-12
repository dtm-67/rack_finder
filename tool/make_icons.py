"""Draws the app icon (a parts rack in the theme colours) at every size.

Run from the project root: python3 tool/make_icons.py
"""
import json
from pathlib import Path

from PIL import Image, ImageDraw

AMBER = (0xF2, 0xB2, 0x33, 255)  # lib/theme.dart: amber
INK = (0x1F, 0x1A, 0x0F, 255)  # lib/theme.dart: onAmber

# The rack on a 108 unit grid, the size of an Android adaptive icon.
# Everything stays inside the middle 66 units that no launcher mask cuts off.
RACK = [
    (32, 31, 36, 77), (72, 31, 76, 77),  # uprights
    (32, 43, 76, 46.5), (32, 58, 76, 61.5), (32, 73, 76, 76.5),  # shelves
    (39, 33, 53, 44.5), (56, 33, 69, 44.5),  # boxes, top row
    (39, 48, 49, 59.5), (52, 48, 62, 59.5),
    (39, 63, 56, 74.5), (59, 63, 69, 74.5),
]


def icon(size, background=None, scale=1.0, corner=0.0):
    """One icon. scale enlarges the rack; corner rounds the background."""
    big = size * 4
    image = Image.new('RGBA', (big, big), (0, 0, 0, 0))
    draw = ImageDraw.Draw(image)
    if background:
        draw.rounded_rectangle((0, 0, big - 1, big - 1), big * corner, background)
    unit = big / 108 * scale
    for x0, y0, x1, y1 in RACK:
        box = [big / 2 + (v - 54) * unit for v in (x0, y0, x1, y1)]
        draw.rounded_rectangle(box, unit, INK)
    return image.resize((size, size), Image.LANCZOS)


def save(image, path):
    Path(path).parent.mkdir(parents=True, exist_ok=True)
    image.save(path)


res = 'android/app/src/main/res'
for name, factor in [('mdpi', 1), ('hdpi', 1.5), ('xhdpi', 2),
                     ('xxhdpi', 3), ('xxxhdpi', 4)]:
    folder = f'{res}/mipmap-{name}'
    save(icon(int(108 * factor)), f'{folder}/ic_launcher_foreground.png')
    save(icon(int(48 * factor), AMBER, 1.6, 0.18), f'{folder}/ic_launcher.png')

# Web. Maskable icons get cropped, so their rack is smaller.
save(icon(32, AMBER, 1.8, 0.18), 'web/favicon.png')
for size in (192, 512):
    save(icon(size, AMBER, 1.6, 0.18), f'web/icons/Icon-{size}.png')
    save(icon(size, AMBER, 1.3), f'web/icons/Icon-maskable-{size}.png')

# iOS wants square icons with no transparency.
ios = Path('ios/Runner/Assets.xcassets/AppIcon.appiconset')
for entry in json.loads((ios / 'Contents.json').read_text())['images']:
    points = float(entry['size'].split('x')[0])
    size = round(points * int(entry['scale'][0]))
    save(icon(size, AMBER, 1.5).convert('RGB'), ios / entry['filename'])
