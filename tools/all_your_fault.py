"""Art for the moment after the third tear (game/scripts/all_your_fault.gd), painted by the trailer's own code
(promo/trailer-quiet/party.py), so the game and the trailer show the same scene.
Run from the project root: python tools/all_your_fault.py
Writes fault_1..4.png (IT'S / ALL / YOUR / FAULT on a 1920x1080 frame, cropped; places are printed),
fault_noise.png (r: splashes, g: fine grain, b: broad patches) and fault_runs.png (one pixel column for each run of blood)."""
import sys
sys.path.insert(0, 'promo/trailer-quiet')
import numpy as np
from PIL import Image, ImageDraw
import party as p
OUT = 'game/art/real/fault_'
face, runs, spots, fine, broad = p.gore()
m = Image.new('L', (p.w * 2, p.h * 2)); d = ImageDraw.Draw(m)
for x, y, r in spots: d.ellipse(((x - r) * 2, (y - r) * 2, (x + r) * 2, (y + r * 1.15) * 2), fill=255)
m = np.asarray(m.resize((p.w, p.h), Image.Resampling.BOX))
Image.fromarray(np.dstack([m, (fine * 255).astype('uint8'), (broad * 255).astype('uint8')])).save(OUT + 'noise.png')
# Two rows of 8-bit values. x and start need more than 8 bits: high byte, low byte.
px = np.zeros((2, len(runs), 4), 'uint8')
for i, (x, wide, start, speed, phase) in enumerate(runs):
    a, b = int((x + 8) * 128), int((start + 64) * 128)
    px[0, i] = a >> 8, a & 255, b >> 8, max(b & 255, 32)      # the importer repaints pixels that are nearly transparent
    px[1, i] = round(wide * 20), round(speed * 5), round(phase * 28), 255
Image.fromarray(px, 'RGBA').save(OUT + 'runs.png')
print('runs', len(runs))
parts = p.painted(("IT'S ALL YOUR FAULT",), 82, 285, 15, 0, True); n = 0
for k, word in enumerate(("IT'S", 'ALL', 'YOUR', 'FAULT')):
    lay = p.lettering(Image.new('RGBA', (p.W, p.H)), [(g, a, b + 262, f) for g, a, b, f in parts[n:n + len(word)]], lambda far: 1); n += len(word)
    box = lay.getbbox(); lay.crop(box).save(f'{OUT}{k + 1}.png'); print(word, box)
