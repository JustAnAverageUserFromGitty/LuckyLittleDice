"""Fronts of Pip's five hands, from the backs in pip_gestures.png: no nails, knuckles or veins, creases and pads instead.
The thumb is mirrored: on Pip's right-hand side of the picture a palm faces you with the thumb towards Pip.
Run from the project root: python tools/pip_palms.py"""
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
S = 438
atlas = Image.open('game/art/real/pip_gestures.png').convert('RGBA'); out = Image.new('RGBA', (S * 5, S))
def blur(a, r): return np.asarray(Image.fromarray(a.clip(0, 255).astype('uint8')).filter(ImageFilter.GaussianBlur(r)), float)
PADS = [(.375, .67, .07, .115), (.63, .70, .065, .10)]
TIPS = [(.38, .165, .028, .034), (.505, .10, .028, .034), (.635, .155, .028, .034), (.765, .28, .026, .034), (.255, .44, .026, .032)]
JOINTS = [[(u - .034, v), (u, v + .006), (u + .034, v)] for u, v in ((.385, .25), (.505, .19), (.64, .245), (.76, .345), (.395, .35), (.51, .31), (.64, .35), (.75, .425))]
LINES = [[(.36, .555), (.43, .59), (.475, .67), (.465, .79)], [(.36, .55), (.48, .585), (.60, .64)], [(.72, .575), (.62, .565), (.52, .53), (.47, .48)]]
def smooth(p, n=24):
    p = np.array([2 * np.array(p[0]) - p[1], *p, 2 * np.array(p[-1]) - p[-2]], float); r = []
    for i in range(1, len(p) - 2):
        t = np.linspace(0, 1, n)[:, None]; a, b, c, d = p[i - 1:i + 3]
        r += list(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t ** 2 + (3 * b - a - 3 * c + d) * t ** 3))
    return [(u * S, v * S) for u, v in r]
for k in range(5):
    x = np.asarray(atlas.crop((22 + 386 * k, 4, 460 + 386 * k, 442))).astype(float)[:, ::-1].copy()
    if k: x[:, :max(0, 52 - 0), 3] *= (np.arange(52) > 40)                        # the neighbour's glow
    lum = x[..., :3].mean(-1); hand = x[..., 3] > 236; flesh = hand & (lum > [92, 95, 60, 45, 45][k])
    m = flesh.astype(float) * 255
    if k == 0:
        x[flesh, :3] = (246, 158, 170)
        rim = flesh & (np.asarray(Image.fromarray(m.astype('uint8')).filter(ImageFilter.MinFilter(17))) == 0)
        low = rim & (np.arange(S)[None] > S * .5) & (np.arange(S)[:, None] > S * .5); x[low, :3] = (224, 120, 142)
        shade, lite, soft, amount = (224, 120, 142), (255, 188, 196), 0, 1.
    else:
        # What light does to the shape stays; what is drawn on the back goes.
        inner = np.asarray(Image.fromarray(m.astype('uint8')).filter(ImageFilter.MinFilter(11)), float); r = [0, 13, 15, 15, 15][k]
        den = blur(inner, r) + 1e-3; low = np.stack([blur(x[..., c] * (inner > 0), r) / den * 255 for c in range(3)], -1); low = np.where(den[..., None] > 6, low, x[..., :3])
        med = np.median(low[flesh], 0); keep = .72; low = med + (low - med) * keep
        near = np.stack([blur(x[..., c] * flesh, 5) / (blur(m, 5) + 1e-3) * 255 for c in range(3)], -1)
        edge = np.clip(1 - blur(inner, 5) / 255, 0, 1)[..., None]; body = low * (1 - edge * .55) + np.minimum(low, near) * edge * .55
        rng = np.random.default_rng(k); g = blur(rng.normal(128, 60, (S, S)), 1.1) - 128
        body += g[..., None] * [0, .10, .05, .13, .18][k]; body = body * np.array([1.015, .985, .985]) + 5
        x[flesh, :3] = body[flesh].clip(0, 255); shade, lite, soft, amount = tuple((med * [.80, .70, .70]).astype(int)), tuple((med * 1.0 + [14, 11, 12]).clip(0, 255).astype(int)), [0, 1.5, 3, 2.4, 2.2][k], [0, .9, .75, .8, .85][k]
        if k == 1: x[flesh, :3] = (x[flesh, :3] / 9).round() * 9
    im = Image.fromarray(x.clip(0, 255).astype('uint8'), 'RGBA')
    for shapes, col, blur_, a in ((PADS + TIPS, lite, soft * 5, amount * .8), (JOINTS, shade, soft, amount * .75), (LINES, shade, soft, amount)):
        g = Image.new('L', (S, S)); d = ImageDraw.Draw(g)
        for q in shapes:
            if len(q) == 4 and not isinstance(q[0], tuple): u, v, a_, b_ = q; d.ellipse(((u - a_) * S, (v - b_) * S, (u + a_) * S, (v + b_) * S), fill=255)
            else:
                p = smooth(q)
                for i, (px, py) in enumerate(p):
                    w = (4.6 if k < 2 else 3.4) * (1 if k == 0 else .35 + .65 * np.sin(np.pi * (.12 + .8 * i / len(p)))); d.ellipse((px - w, py - w, px + w, py + w), fill=255)
        if blur_: g = g.filter(ImageFilter.GaussianBlur(blur_))
        g = Image.fromarray((np.asarray(g, float) * a * flesh).astype('uint8')); im.paste(Image.new('RGBA', (S, S), tuple(int(c) for c in col) + (255,)), (0, 0), g)
    out.paste(im, (S * k, 0))
out.save('game/art/real/pip_palms.png')
