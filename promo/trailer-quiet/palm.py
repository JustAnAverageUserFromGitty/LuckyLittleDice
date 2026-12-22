"""Pip's palm for the wave. The game's paw art shows the back of the hand (nails, knuckles), so this repaints the same hand from the front."""
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
S = 438; OUT = 'promo/trailer-quiet/takes/palm_base.png'
x = np.asarray(Image.open('game/art/real/pip_gestures.png').convert('RGBA').crop((22, 4, 460, 442))).astype(float)[:, ::-1].copy()   # thumb towards his face
lum = x[..., :3].mean(-1); hand = x[..., 3] > 236
flesh = hand & (lum > 92)
skin, shade, lite = np.array([246, 158, 170.]), np.array([224, 120, 142.]), np.array([255, 188, 196.])
rim = flesh & (np.asarray(Image.fromarray((flesh * 255).astype('uint8')).filter(ImageFilter.MinFilter(17))) == 0)
x[flesh, :3] = skin
low = rim & (np.arange(S)[None, :] > S * .5) & (np.arange(S)[:, None] > S * .5); x[low, :3] = shade     # the same shadow side as the original
im = Image.fromarray(x.astype('uint8'), 'RGBA'); over = im.copy(); d = ImageDraw.Draw(over)
def soft(c): return tuple(int(v) for v in c) + (255,)
def line(p, n=9): d.line([(u * S, v * S) for u, v in p], soft(shade), n, 'curve')
def pad(u, v, r, s): d.ellipse(((u - r) * S, (v - s) * S, (u + r) * S, (v + s) * S), fill=soft(lite))
pad(.375, .67, .07, .115); pad(.63, .70, .065, .10)
for u, v in ((.38, .16), (.505, .095), (.635, .15), (.765, .275), (.255, .44)): pad(u, v, .028, .034)      # fingertips
for u, v in ((.385, .25), (.505, .19), (.64, .245), (.76, .345)): line([(u - .035, v), (u + .035, v)], 8)
for u, v in ((.395, .35), (.51, .31), (.64, .35), (.75, .425)): line([(u - .035, v), (u + .035, v)], 8)
line([(.36, .555), (.43, .59), (.475, .67), (.465, .79)], 10)                 # round the thumb
line([(.36, .55), (.48, .585), (.60, .64)], 8)
line([(.72, .575), (.62, .565), (.52, .53), (.47, .48)], 8)
im = Image.composite(over, im, Image.fromarray((flesh * 255).astype('uint8')))
im.save(OUT)
