"""June's drawing for "Next in the Mirror": two chairs, on the back of her father's test log.
She wrote it backwards, so it only reads in a mirror. Words from her own tapes (006 and 014).
Run: python tools/june_chair.py   Makes game/assets/dressing/june_chair.png and test_log.png."""
import random, math
from PIL import Image, ImageDraw, ImageFilter
import numpy as np
random.seed(614); np.random.seed(614); W, H = 1024, 724; OUT = 'game/assets/dressing/'
def sheet():
    n = np.random.normal(0, 1, (H, W)); f = np.asarray(Image.fromarray((n*30+128).clip(0, 255).astype('uint8')).filter(ImageFilter.GaussianBlur(1.1)), float)-128
    a = np.stack([np.full((H, W), c, float) for c in (238, 231, 212)], 2)+f[..., None]*.35
    for x in (W//2,): a[:, x-2:x+2] -= 13; a[:, x+2:x+4] += 7        # folded once
    for y in (H//2,): a[y-2:y+2] -= 13; a[y+2:y+4] += 7
    return a
tooth = np.asarray(Image.fromarray((np.random.random((H, W))*255).astype('uint8')).filter(ImageFilter.GaussianBlur(.8)), float); tooth = (tooth-tooth.min())/(tooth.max()-tooth.min())
def crayon(a, pts, col, w=9, p=.75, wob=2.6):
    m = Image.new('L', (W, H), 0); d = ImageDraw.Draw(m); q = []; ph = random.random()*9
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        n = max(2, int(math.hypot(x1-x0, y1-y0)/7))
        for i in range(n): u = i/n; q.append((x0+(x1-x0)*u+wob*math.sin(ph+len(q)*.43)+random.uniform(-.8, .8), y0+(y1-y0)*u+wob*math.cos(ph*2+len(q)*.37)+random.uniform(-.8, .8)))
    q.append(pts[-1])
    for i, (x, y) in enumerate(q):
        r = w*.5*(.78+.3*math.sin(i*.21+ph))
        d.ellipse((x-r, y-r, x+r, y+r), fill=255)
        if i: d.line((q[i-1], (x, y)), fill=255, width=max(1, int(r*1.7)))
    k = np.asarray(m.filter(ImageFilter.GaussianBlur(.7)), float)/255; k = k*np.clip((p-tooth*.82)*4.2, 0, 1)*.93; a[:] = a*(1-k[..., None])+np.array(col)*k[..., None]
def scribble(a, x0, y0, x1, y1, col, gap=11, p=.5):
    pts = []; x = x0; s = 0
    while x < x1: pts += [(x+random.uniform(-3, 5), (y0 if s else y1)+random.uniform(-6, 6))]; s ^= 1; x += gap*random.uniform(.6, 1.25)
    crayon(a, pts, col, 7, p, 1.2)
L = {'S': [[(1, .1), (.5, 0), (.05, .22), (.5, .5), (.95, .75), (.5, 1), (0, .88)]], 'I': [[(.5, 0), (.5, 1)]], 'T': [[(0, .03), (1, 0)], [(.5, 0), (.48, 1)]], 'D': [[(.1, 0), (.1, 1)], [(.05, 0), (.8, .2), (.95, .55), (.6, .92), (.05, 1)]], 'O': [[(.5, 0), (.05, .4), (.3, 1), (.85, .85), (.95, .3), (.45, -.03)]], 'W': [[(0, 0), (.25, 1), (.5, .35), (.75, 1), (1, 0)]], 'N': [[(.05, 1), (.08, 0), (.9, 1), (.95, 0)]], 'A': [[(0, 1), (.5, 0), (1, 1)], [(.2, .64), (.82, .6)]], 'P': [[(.1, 1), (.1, 0), (.85, .12), (.8, .48), (.1, .55)]], 'L': [[(.1, 0), (.08, 1), (.9, .97)]], 'Y': [[(0, 0), (.5, .5)], [(1, 0), (.35, 1)]], 'H': [[(.05, 0), (.07, 1)], [(.93, 0), (.95, 1)], [(.07, .5), (.93, .47)]], 'M': [[(0, 1), (.12, 0), (.5, .6), (.88, 0), (1, 1)]], 'E': [[(.9, .02), (.1, 0), (.1, 1), (.92, .98)], [(.1, .5), (.7, .48)]]}
def write(a, s, x, y, h, col):
    for c in s:
        if c == ' ': x += h*.50; continue
        w = h*(.2 if c == 'I' else .58)*random.uniform(.9, 1.1); dy = random.uniform(-5, 5); hh = h*random.uniform(.92, 1.08)
        for st in L[c]: crayon(a, [(x+px*w, y+dy+py*hh) for px, py in st], col, 10, .86, 1.4)
        x += w+h*.20
def chair(a, x, y, s, col, flip=1):
    q = lambda *p: [(x+flip*u*s, y+v*s) for u, v in p]
    for st in (q((0, 0), (0, 1), (0, 2.05)), q((0, 1.05), (.95, 1.0)), q((.95, 1.0), (.98, 2.02)), q((-.04, .03), (.06, -.06)), q((0, .5), (.12, .52))): crayon(a, st, col, 12, .9)
a = sheet(); PINK, BROWN, BLUE, YEL, INK, GREEN = (214, 88, 128), (108, 66, 38), (54, 92, 168), (232, 178, 48), (52, 44, 58), (84, 142, 74)
chair(a, 250, 250, 120, BROWN); chair(a, 640, 340, 82, PINK); scribble(a, 262, 378, 360, 392, BROWN, 9, .5); scribble(a, 648, 424, 716, 436, PINK, 9, .55)
def person(x, y, s, col, hair):
    crayon(a, [(x+s*.42*math.cos(t/16*6.5-1), y+s*.46*math.sin(t/16*6.5-1)) for t in range(17)], INK, 7, .85)
    for e in (-1, 1): crayon(a, [(x+e*s*.15, y-s*.08), (x+e*s*.15+1, y-s*.02)], INK, 8, .95, .4)
    crayon(a, [(x-s*.2, y+s*.12), (x, y+s*.25), (x+s*.21, y+s*.1)], INK, 6, .9, .8); crayon(a, [(x, y+s*.47), (x+2, y+s*1.35)], col, 15, .85); crayon(a, [(x, y+s*1.33), (x+s*.62, y+s*1.36), (x+s*.62, y+s*2.1)], col, 9, .85)
    for q in hair: crayon(a, [(x+u*s, y+v*s) for u, v in q], BROWN, 8, .8)
person(292, 246, 88, BLUE, [[(-.4, -.2), (-.2, -.5), (.1, -.52), (.38, -.25)]]); person(668, 352, 60, PINK, [[(-.42, -.1), (-.5, .5)], [(.42, -.1), (.52, .5)], [(-.4, -.2), (0, -.5), (.4, -.2)]])
crayon(a, [(372, 330), (470, 352), (560, 350), (640, 392)], INK, 6, .8)                 # holding hands
scribble(a, 455, 452, 575, 500, YEL, 12, .6); crayon(a, [(452, 448), (580, 446), (582, 504), (450, 506), (452, 446)], INK, 7, .85)      # the game between them
for x, y in ((488, 476), (516, 468), (544, 482)): crayon(a, [(x, y), (x+3, y+1)], INK, 11, 1, .2)
crayon(a, [(90+i*42, 560+5*math.sin(i)) for i in range(21)], GREEN, 11, .6)
write(a, 'SIT DOWN', 250, 36, 70, INK); write(a, 'AND PLAY WITH ME', 92, 606, 66, INK)
img = Image.fromarray(a.clip(0, 255).astype('uint8')).transpose(Image.FLIP_LEFT_RIGHT); img.save(OUT+'june_chair.png')
b = sheet(); im = Image.fromarray(b.clip(0, 255).astype('uint8')); d = ImageDraw.Draw(im)
from PIL import ImageFont
try: F = ImageFont.truetype('consola.ttf', 21); G = ImageFont.truetype('consola.ttf', 27)
except OSError: F = G = ImageFont.load_default()
d.text((70, 46), 'PLAYTEST LOG', (62, 58, 64), font=G); y = 108
for i in range(19):
    d.text((70, y), f'{2019}-0{3+i//7}-{(i*4) % 27+1:02d}   run {i*13+8:<5} round {random.randint(2, 9)}    {random.randint(3, 58):>2} min', (84, 80, 86), font=F); y += 30
d.line((60, 92, 940, 92), fill=(120, 114, 116), width=2); im.save(OUT+'test_log.png')
Image.open(OUT+'june_chair.png').transpose(Image.FLIP_LEFT_RIGHT).resize((640, 452)).save('C:/Users/macbu/AppData/Local/Temp/claude/s/375073262413/scratchpad/pv/june.png')
