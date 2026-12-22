"""Pictures for Instagram, 4:5. Run from the project root: python promo/social/posts.py   (needs the same takes as social.py)"""
import sys; sys.path.insert(0, 'promo/social')
import social as s
import numpy as np
from PIL import Image, ImageDraw
p, N = s.p, s.N; O = s.OUT / 'posts'; O.mkdir(exist_ok=True); s.REEL = p.Reel()
w, h, Z = 216, 270, 5
p.W, p.H, p.w, p.h = 1080, 1350, w, h; p.YY, p.XX = np.mgrid[0:h, 0:w].astype(float)
def up(im): return im.resize((1080, 1350), N)
def save(n, im): im.convert('RGB').save(O / f'{n}.png'); print(n, im.size)
def group(who, txt, small=None):
    im = p.rays((250, 205, 214), 0, w / 2, 150); d = ImageDraw.Draw(im); s.lines(im, txt, 9, 16, hop=False)
    for j, (x, y) in enumerate([(44, 160), (108, 160), (172, 160), (76, 232), (140, 232)]):
        s.shade(d, x, y, 28)
        if j in who: p.pal(im, j, .11 * j, x, y, 56, 6)
    if small: s.lines(im, small, 9, 242, 16, hop=False)
    return up(im)
def table(k, i, txt):
    im = up(p.rays((250, 205, 214), 0, w / 2, 135)); f = p.jpg(k, i).crop((0, 0, 1310, 1080)).resize((1080, 890), Image.Resampling.LANCZOS)
    ImageDraw.Draw(im).rectangle((0, 428, 1080, 1350), fill=p.PLUM); im.paste(f, (0, 444)); lay = Image.new('RGBA', (w, h)); s.lines(lay, txt, 9, 3, gap=33, hop=False); lay = up(lay); im.paste(lay, (0, 0), lay); return im
def film(k, t, at=.5, top=0.):
    im = s.REEL.get(k, t); ww = 1080 * .8; x = at * 1920 - ww / 2; return im.resize((1080, 1350), Image.Resampling.BICUBIC, box=(x, 0, x + ww, 1080))
def face(k, i, say=None):
    b = np.zeros((h, w, 3), 'uint8'); b[:] = (251, 238, 221); b[:, (np.arange(w) // 9) % 2 == 1] = (247, 228, 205); im = up(Image.fromarray(b))
    s.put_pip(im, k, i, 135, 125 if say else 170, .98)
    if say:
        lay = Image.new('RGBA', (w, h)); d = ImageDraw.Draw(lay); d.rounded_rectangle((12, 208, 204, 256), 5, fill=(255, 248, 238, 255), outline=p.PLUM + (255,), width=2); d.text((22, 216), say, p.PLUM + (255,), p.font(16)); lay = up(lay); im.paste(lay, (0, 0), lay)
    return im
save('swipe-1', group((0, 1, 2, 3, 4), 'MEET|MY FRIENDS', 'SWIPE >'))
save('swipe-2', table('roll', 90, 'ROLL|TOGETHER')); save('swipe-3', table('shop', 30, 'BUY SILLY|CHARMS'))
save('swipe-4', group((0, 1, 2, 4), 'EVERYBODY|IS HERE!')); save('swipe-5', face('odd', 320, 'I counted.')); save('swipe-6', film('closer', 41))
im = Image.new('RGB', (1080, 1350)); g = p.lettering(Image.new('RGBA', (1080, 1350)), p.painted(('LUCKY', 'LITTLE', 'DICE'), 112, 270, 22, 60), lambda far: 1); im.paste(g, (0, -40), g)
lay = Image.new('RGBA', (w, h)); s.lines(lay, 'COMING TO ITCH.IO', 9, 242, 16, (190, 180, 172), hop=False); lay = up(lay); im.paste(lay, (0, 0), lay); save('swipe-7', im)
save('post-pip-real', film('happier', 33.2)); save('post-door', film('bye', 19.4, .70)); save('post-waving', film('shaft', 49, .53))
save('profile-picture', face('odd', 100).crop((0, 135, 1080, 1215)))
g = Image.new('RGB', (2200, 280)); [g.paste(Image.open(q).convert('RGB').resize((200, 250)), (i * 200, 0)) for i, q in enumerate(sorted(O.glob('*.png')))]; g.save(sys.argv[1] + '/posts.png') if len(sys.argv) > 1 else None
