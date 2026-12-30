#!/usr/bin/env python3
"""Makes every app icon from the 3D logo (tools/logo3d/logo.png).

Run from the repository root:  python3 tools/make_icons.py
The logo itself is rendered by tools/logo3d/render.c.
"""
import glob
import os
from PIL import Image, ImageDraw

SRC = Image.open('tools/logo3d/logo.png').convert('RGBA')
SRC = SRC.crop(SRC.getbbox())
TOP, BOTTOM = (38, 70, 44), (13, 20, 17)  # green to near black


def background(n):
    col = Image.new('RGB', (1, n))
    for y in range(n):
        k = y / max(1, n - 1)
        col.putpixel((0, y), tuple(round(a + (b - a) * k) for a, b in zip(TOP, BOTTOM)))
    return col.resize((n, n)).convert('RGBA')


def logo(n, part):
    """The logo centred on an n x n clear square, filling `part` of it."""
    k = n * part / max(SRC.size)
    im = SRC.resize((max(1, round(SRC.width * k)), max(1, round(SRC.height * k))), Image.LANCZOS)
    out = Image.new('RGBA', (n, n))
    out.alpha_composite(im, ((n - im.width) // 2, (n - im.height) // 2))
    return out


def icon(n, part=.86, radius=0.0):
    big = max(n, 256)
    out = background(big)
    out.alpha_composite(logo(big, part))
    if radius:
        m = Image.new('L', (big * 2, big * 2))
        ImageDraw.Draw(m).rounded_rectangle((0, 0, big * 2 - 1, big * 2 - 1), big * 2 * radius, 255)
        out.putalpha(m.resize((big, big), Image.LANCZOS))
    return out.resize((n, n), Image.LANCZOS)


def replace(path, make):
    n = Image.open(path).width
    make(n).save(path)


# Android: plain icon for old phones, layered icon for Android 8+, and the
# picture on the opening screen.
res = 'app/android/app/src/main/res'
for d, k in {'mdpi': 1, 'hdpi': 1.5, 'xhdpi': 2, 'xxhdpi': 3, 'xxxhdpi': 4}.items():
    icon(round(48 * k), radius=.2).save(f'{res}/mipmap-{d}/ic_launcher.png')
    logo(round(108 * k), .60).save(f'{res}/mipmap-{d}/ic_launcher_foreground.png')
    os.makedirs(f'{res}/drawable-{d}', exist_ok=True)
    logo(round(288 * k), .62).save(f'{res}/drawable-{d}/splash_logo.png')

# Web and the installed web app.
for f in glob.glob('app/web/icons/*.png'):
    maskable = 'maskable' in f.lower()
    replace(f, lambda n: icon(n, .66) if maskable else icon(n, radius=.2))
replace('app/web/favicon.png', lambda n: icon(n, .94, .2))

# iPhone, Mac, Windows.
for f in glob.glob('app/ios/Runner/Assets.xcassets/AppIcon.appiconset/*.png'):
    replace(f, lambda n: icon(n).convert('RGB'))
for f in glob.glob('app/macos/Runner/Assets.xcassets/AppIcon.appiconset/*.png'):
    replace(f, lambda n: icon(n, .8, .22))
if os.path.exists('app/windows/runner/resources/app_icon.ico'):
    icon(256, radius=.2).save('app/windows/runner/resources/app_icon.ico',
                              sizes=[(s, s) for s in (16, 32, 48, 64, 128, 256)])

# Inside the app: the small mark, and the parts of the opening animation.
icon(128, .9, .22).save('app/assets/icon-64.png')
for name in ('logo', 'tile', 'piece'):
    Image.open(f'tools/logo3d/{name}.png').resize((640, 640), Image.LANCZOS) \
        .save(f'app/assets/logo/{name}.webp', quality=88, method=6)
print('icons done')
