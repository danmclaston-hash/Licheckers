"""Makes the pictures of the 3D pieces and boards (app/assets/art).

One picture per piece set: 4 columns (light man, light king, dark man, dark
king) and 2 rows (from above, from the player's seat). One per board
material: the light squares, and the dark squares beside them.
Needs gcc and Pillow. Run: python3 tools/pieces3d/build.py [set ...]
"""
import os, subprocess, sys, tempfile
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, '..', '..', 'app', 'assets', 'art')
SETS = ['classic', 'wood', 'glass', 'ruby', 'marble', 'beads', 'caps']
BOARDS = ['timber', 'marble', 'barkcloth']
SIZE, BOARD = 224, 512

os.makedirs(OUT, exist_ok=True)
tmp = tempfile.mkdtemp()
exe, raw = os.path.join(tmp, 'render'), os.path.join(tmp, 'out.raw')
subprocess.check_call(['gcc', '-O3', '-ffast-math', '-fopenmp', os.path.join(HERE, 'render.c'), '-o', exe, '-lm'])

def render(size, *args):
    subprocess.check_call([exe, *map(str, args), str(size), raw])
    return Image.frombytes('RGBA', (size, size), open(raw, 'rb').read())

want = sys.argv[1:]
for i, name in enumerate(SETS):
    if want and name not in want: continue
    sheet = Image.new('RGBA', (SIZE * 4, SIZE * 2))
    for view in (0, 1):
        for col, (side, king) in enumerate([(0, 0), (0, 1), (1, 0), (1, 1)]):
            sheet.paste(render(SIZE, 'piece', i, view, side, king), (col * SIZE, view * SIZE))
    sheet.save(os.path.join(OUT, f'pieces_{name}.webp'), quality=88, method=6)
for i, name in enumerate(BOARDS):
    if want and f'board_{name}' not in want: continue
    sheet = Image.new('RGB', (BOARD * 2, BOARD))
    for dark in (0, 1):
        sheet.paste(render(BOARD, 'board', i, dark).convert('RGB'), (dark * BOARD, 0))
    sheet.save(os.path.join(OUT, f'board_{name}.webp'), quality=80, method=6)
