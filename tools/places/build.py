"""Makes the pictures of the places (app/assets/art). See scene.py.

Needs Python 3.13 with Blender as a module:  pip install bpy==5.2.6 pillow
Run:  python tools/places/build.py [place ...] [--draft]
Every picture is rendered once into tools/places/out and used again until you
delete it there, so a small change does not take an hour.
"""
import math, os, subprocess, sys
from PIL import Image, ImageDraw, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, '..', '..', 'app', 'assets', 'art')
PLACES = ['bench', 'stage', 'veranda', 'desk']
PIECES = ['piece00', 'piece01', 'piece10', 'piece11']
draft = '--draft' in sys.argv
RAW = os.path.join(HERE, 'out', 'draft' if draft else 'full')
os.makedirs(OUT, exist_ok=True); os.makedirs(RAW, exist_ok=True)

def render(place, what, samples):
    name = os.path.join(RAW, f'{place}_{what}.png')
    if not os.path.exists(name):
        subprocess.check_call([sys.executable, os.path.join(HERE, 'scene.py'), place, what, name,
                               *(['12', '35'] if draft else [str(samples)])], stdout=subprocess.DEVNULL)
    return Image.open(name)

def shade(place, scene):
    """What the leaves take away from the light, as a see-through picture."""
    size = (scene.width // 3, scene.height // 3)
    a = scene.convert('L').resize(size, Image.LANCZOS)
    b = render(place, 'shaded', 24).convert('L').resize(size, Image.LANCZOS)
    dark = bytes(max(0, min(255, round(255 * .42 * (1 - (y + 6) / (x + 6))))) for x, y in zip(a.tobytes(), b.tobytes()))
    alpha = Image.frombytes('L', size, dark).filter(ImageFilter.MedianFilter(5)).filter(ImageFilter.GaussianBlur(2.5))
    return Image.merge('RGBA', [*(Image.new('L', size, c) for c in (24, 14, 8)), alpha])

def small(scene, halves, pieces):
    """The little picture to choose a place by: the table, with a game on it."""
    # BoardCamera.project in app/lib/src/art.dart.
    sin, cos = math.sin(math.radians(52)), math.cos(math.radians(52))
    zoom, side = .985 * (3.2 - .53 * cos) / 1.06, scene.width / 3
    def at(x, y):
        k = zoom / (3.2 - (y - .5) * cos)
        return (1.5 + (x - .5) * k) * side, (.95 + .335 + (y - .5) * sin * k) * side, k
    out = scene.copy()
    for row in range(8):
        for col in range(8):
            corners = [at((col + a) / 8, (row + b) / 8)[:2] for a, b in ((0, 0), (1, 0), (1, 1), (0, 1))]
            half = halves[(row + col) % 2]
            colour = half.getpixel((round((col + .5) / 8 * half.width), round((row + .5) / 8 * half.height)))
            ImageDraw.Draw(out).polygon(corners, fill=colour)
    for row, col, piece in [(0, 1, 2), (0, 5, 2), (1, 2, 2), (1, 6, 2), (2, 3, 2), (2, 7, 2), (3, 0, 2), (4, 3, 0), (5, 2, 0), (5, 6, 0), (6, 1, 0), (6, 5, 1), (7, 4, 0)]:
        x, y, k = at((col + .5) / 8, (row + .5) / 8)
        size = round(side / 8 * .39 * 3 * k); cell = pieces.height
        one = pieces.crop((piece * cell, 0, (piece + 1) * cell, cell)).resize((size, size), Image.LANCZOS)
        out.paste(one, (round(x - size / 2), round(y - size * .68)), one)
    return out.crop([round(v * side) for v in (.9, .68, 2.1, 1.8)]).resize((300, 280), Image.LANCZOS)

for place in [a for a in sys.argv[1:] if a[0] != '-'] or PLACES:
    save = lambda image, name, quality: image.save(os.path.join(OUT, f'{name}.webp'), quality=quality, method=6)
    cells = [render(place, p, 96) for p in PIECES]
    size = cells[0].width
    sheet = Image.new('RGBA', (size * 4, size))
    for i, p in enumerate(cells): sheet.paste(p, (i * size, 0))
    pieces = sheet
    save(pieces, f'pieces_{place}', 88)
    halves = [render(place, h, 48).convert('RGB') for h in ('light', 'dark')]
    size = halves[0].width
    sheet = Image.new('RGB', (size * 2, size))
    for i, h in enumerate(halves): sheet.paste(h, (i * size, 0))
    save(sheet, f'board_{place}', 80)
    scene = render(place, 'scene', 48).convert('RGB')
    save(scene, f'place_{place}', 78)
    if place == 'bench': save(shade(place, scene), f'place_{place}_shade', 70)
    save(small(scene, halves, pieces), f'small_{place}', 82)
    print(place, 'done', flush=True)
