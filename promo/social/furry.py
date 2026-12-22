"""A real-looking ginger cat, painted hair by hair. No photo. cat(open) gives an RGBA picture, 900 x 1000."""
import math
from functools import lru_cache
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
CW, CH, MX, MY = 900, 1000, 450, 470                    # the nose
def ear(side): return [(MX + side * x, y) for x, y in ((70, 185), (250, 30), (300, 330))]
@lru_cache(2)
def cat(open_):
    r = np.random.default_rng(5); drop = 60 if open_ else 0
    mask = Image.new('L', (CW, CH)); d = ImageDraw.Draw(mask)
    d.ellipse((MX - 300, 560, MX + 300, 1500), fill=90); [d.polygon(ear(s), fill=160) for s in (-1, 1)]; d.ellipse((MX - 290, 150, MX + 290, 660 + drop), fill=255); m = np.asarray(mask)
    n = 95000; x, y = r.uniform(0, CW, n), r.uniform(0, CH, n); k = m[y.astype(int), x.astype(int)]; x, y, k = x[k > 0], y[k > 0], k[k > 0]
    dx, dy = x - MX, y - MY; far = np.hypot(dx, dy); order = np.argsort(-(far + (k == 90) * 5000 + (k == 160) * 2000)); im = Image.new('RGBA', (CW, CH)); im.paste((158, 104, 62, 255), (0, 0), mask.point(lambda v: 255 if v else 0).filter(ImageFilter.MinFilter(9))); d = ImageDraw.Draw(im)
    for i in order:
        X, Y, K, a, b = x[i], y[i], k[i], dx[i], dy[i]; ax = abs(a); wob = 14 * math.sin(Y / 33 + a / 50)
        base = np.array([222., 148, 82])
        if K == 90: ang = math.pi / 2 + a / 900; stripe = math.sin((Y + ax * .5) / 24) > .45; white = ax < 120 + wob
        elif K == 160: ang = -math.pi / 2 + a / 500; stripe = False; white = False
        else:
            ang = math.atan2(b * 1.05 - 18, a); up = b < -130
            stripe = (up and math.sin((a + wob * .4) / 15.5) > .35 and ax < 135 and b < -170) or (ax > 150 and math.sin((b + ax * .35 + wob) / 21) > .4)
            white = (b > -10 and (a / 150) ** 2 + ((b - 75) / (110 + drop)) ** 2 < 1) or (ax < 24 + wob * .3 and -230 < b < 0 and not up)
        if K == 160:
            s = 1 if a > 0 else -1; q = (X - (MX + s * 215)) / 62; e = (Y - 185) / 110; inner = q * q + e * e < 1
            base = np.array([226., 160, 146]) if inner else np.array([196., 122, 62])
        elif white: base = np.array([248., 240, 228])
        elif stripe: base = np.array([168., 92, 40])
        light = 1.08 - .30 * (ax / 300) ** 2 - .22 * max(0, min(1, b / 260)); light *= r.normal(1, .1); c = tuple(int(v) for v in (base * light).clip(0, 255))
        L = r.uniform(13, 27) * (1.5 if K == 90 else .75 if far[i] < 120 else 1); t = ang + r.normal(0, .16); d.line((X, Y, X + L * math.cos(t), Y + L * math.sin(t)), fill=c + (255,), width=2 if r.random() < .5 else 1)
    im = im.filter(ImageFilter.GaussianBlur(.7)); lay = Image.new('RGBA', (CW, CH)); d = ImageDraw.Draw(lay)
    for s in (-1, 1):                                   # eyes: dark rim, green iris, slit, two lights
        ex, ey = MX + s * 122, 372; h = 34 if open_ else 46
        d.ellipse((ex - 66, ey - h - 9, ex + 66, ey + h + 9), fill=(44, 26, 18, 255)); d.polygon([(ex - s * 58, ey + 8), (ex - s * 96, ey + 48), (ex - s * 44, ey + 32)], fill=(44, 26, 18, 255)); d.ellipse((ex - 57, ey - h, ex + 57, ey + h), fill=(120, 150, 58, 255))
        for q in range(150): t = r.uniform(0, 2 * math.pi); u = r.uniform(.35, .95); d.line((ex + 24 * math.cos(t), ey + .7 * h * math.sin(t), ex + 56 * u * math.cos(t), ey + (h - 2) * u * math.sin(t)), fill=(int(r.uniform(130, 205)), int(r.uniform(160, 205)), 70, 150), width=2)
        d.ellipse((ex - 19, ey - h + 3, ex + 19, ey + h - 3), fill=(8, 6, 8, 255)); d.ellipse((ex - 26, ey - 26, ex - 6, ey - 8), fill=(255, 255, 255, 240)); d.ellipse((ex + 14, ey + 12, ex + 22, ey + 19), fill=(255, 255, 255, 150))
        for q in range(7): wy = MY + 40 + q * 9; d.line([(MX + s * (62 + q % 3 * 12), wy), (MX + s * 230, wy - 34 + q * 13), (MX + s * (380 + q % 2 * 30), wy - 40 + q * 26)], fill=(255, 252, 246, 215), width=3)
    if open_:
        d.polygon([(MX - 66, MY + 52), (MX, MY + 36), (MX + 66, MY + 52), (MX + 52, MY + 150), (MX, MY + 176), (MX - 52, MY + 150)], fill=(70, 18, 26, 255)); d.ellipse((MX - 40, MY + 100, MX + 40, MY + 172), fill=(226, 112, 124, 255)); d.line((MX, MY + 112, MX, MY + 160), fill=(190, 80, 96, 255), width=4)
        for s in (-1, 1): d.polygon([(MX + s * 50, MY + 48), (MX + s * 30, MY + 46), (MX + s * 39, MY + 88)], fill=(255, 250, 238, 255)); d.polygon([(MX + s * 46, MY + 152), (MX + s * 32, MY + 158), (MX + s * 38, MY + 126)], fill=(255, 250, 238, 255))
    else: d.line([(MX - 62, MY + 66), (MX - 26, MY + 72), (MX, MY + 46), (MX + 26, MY + 72), (MX + 62, MY + 66)], fill=(104, 52, 40, 255), width=6, joint='curve'); 
    d.line((MX, MY + 12, MX, MY + 44), fill=(104, 52, 40, 255), width=5); d.polygon([(MX - 36, MY - 20), (MX + 36, MY - 20), (MX + 14, MY + 12), (MX, MY + 18), (MX - 14, MY + 12)], fill=(222, 124, 122, 255)); d.line((MX - 22, MY - 13, MX + 20, MY - 13), fill=(246, 178, 172, 255), width=5)
    lay = lay.filter(ImageFilter.GaussianBlur(1.1)); im.alpha_composite(lay); return im
if __name__ == '__main__':
    import sys; g = Image.new('RGB', (1800, 1000), (250, 205, 214))
    for i in (0, 1): q = cat(bool(i)); g.paste(q, (i * 900, 0), q)
    g.resize((1080, 600)).save(sys.argv[1])
