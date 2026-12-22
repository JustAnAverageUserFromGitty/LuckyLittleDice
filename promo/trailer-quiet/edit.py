"""Quiet cut. Whole moments from the game's films with the sound they were recorded with.
Run from the project root: python promo/trailer-quiet/edit.py"""
import wave
from fractions import Fraction
from pathlib import Path
import av, numpy as np
from PIL import Image, ImageDraw, ImageFont
OUT = Path('promo/trailer-quiet/Lucky Little Dice - Quiet cut.mp4')
W, H, FPS, SR = 1920, 1080, 30, 48000
C, F = 'docs/core/horror/', 'docs/core/films/'
# film, in, out, gain dB, seconds its sound starts before its picture, sound tail after the cut
CUTS = [
    (None, 0, .9),
    (C + 'real-eyes.mp4', 0, 9.4, 0, .25, 0),            # ordinary play
    (C + 'real-eyes.mp4', 33.9, 38.3, 0, 0, 0),          # real eyes, one blink, gone
    (C + 'closer.mp4', 4.6, 14.7, 6, 0, .3),             # You're a sort of shape.
    (None, 0, .7),
    (F + 'bathophobia.mp4', 40, 57.6, -1, .9, 0),        # They're waving.
    (C + 'closer.mp4', 19.4, 26.0, 8, 0, .4),            # There's glass.
    ('docs/dive/out-of-reach-deep.mp4', 103.4, 109.4, 0, 1.4, 0),
    ('docs/core/Mannequin-walk.mp4', 10.9, 13.5, 0, 0, 0),  # Marco? Polo!
    (C + 'closer.mp4', 38.2, 46.0, 8, 0, 0),             # You moved. You look tired.
    (None, 0, .8),
    (F + 'spectrophobia.mp4', 181.6, 186.9, 0, 0, 0),    # You finally looked.
    (C + 'closer.mp4', 61, 64.7, 2, 0, 0),               # All clean! Where were we?
    (None, 0, 1.6),
    ('title', 0, 4.2),
    (None, 0, .8),
]
# Closer on Pip for the eyes. Leaves out the score panel, which shows a test target there.
CROP = {33.9: (0, 0, 1290, 726)}
def sound(path, a, b):
    with av.open(path) as c:
        s = c.streams.audio[0]
        c.seek(max(0, int((a - .5) / s.time_base)), stream=s)
        r = av.AudioResampler(format='fltp', layout='stereo', rate=SR)
        out, first = [], None
        for f in c.decode(s):
            if first is None: first = f.time
            if f.time > b + .2: break
            out += [q.to_ndarray() for q in r.resample(f)]
    x = np.concatenate(out, 1).T
    k, n = round((a - first) * SR), round((b - a) * SR)
    if k < 0: x, k = np.pad(x, ((-k, 0), (0, 0))), 0
    x = x[k:k + n]
    assert len(x) > n - SR // 10 and abs(x).max() > .001, (path, a, len(x), n)
    return np.pad(x, ((0, n - len(x)), (0, 0)))
def pictures(path, a, n):
    with av.open(path) as c:
        v = c.streams.video[0]; v.thread_type = 'AUTO'
        c.seek(int(a / v.time_base), stream=v)
        done = 0
        for f in c.decode(v):
            if f.time < a - .001: continue
            yield f.to_image(); done += 1
            if done == n: return
def title(u):
    im = Image.new('RGB', (W, H))
    font = ImageFont.truetype('game/assets/fonts/DotGothic16-Regular.ttf', 16)
    small = Image.new('L', (W // 6, H // 6))
    ImageDraw.Draw(small).text((W // 12, H // 12), 'Lucky Little Dice', 255, font, 'mm')
    small = small.point(lambda v: 255 if v > 110 else 0).resize((W, H), Image.Resampling.NEAREST)
    im.paste((255, 248, 238), (0, 0), small)
    return im
def main():
    lengths = [round((c[2] - c[1]) * FPS) for c in CUTS]
    starts = np.cumsum([0] + lengths)
    total = int(starts[-1])
    mix = np.zeros((total * SR // FPS, 2))
    for cut, n, s in zip(CUTS, lengths, starts):
        if len(cut) == 3: continue
        path, a, b, gain, lead, tail = cut
        lead = min(lead, a) if a else 0
        x = sound(path, a - lead, a + n / FPS + tail) * 10 ** (gain / 20)
        t = np.arange(len(x)) / SR
        env = np.clip(t / max(.012, lead), 0, 1) * np.clip((len(x) / SR - t) / max(.012, tail), 0, 1)
        k = round((s / FPS - lead) * SR)
        x = (x * env[:, None])[:len(mix) - k]
        mix[k:k + len(x)] += x
    # One die settles under the name.
    with av.open('game/audio/kit/voting_countdown_tick.wav') as c:
        r = av.AudioResampler(format='fltp', layout='stereo', rate=SR)
        tick = np.concatenate([q.to_ndarray() for f in c.decode(audio=0) for q in r.resample(f)], 1).T
    tick = tick / abs(tick).max()
    at = starts[14] / FPS
    for d, g in [(0, .16), (.21, .12), (.34, .085), (.42, .06), (.475, .04)]:
        k = round((at + d) * SR); mix[k:k + len(tick)] += tick[:len(mix) - k] * g
    over = abs(mix) > .7
    mix[over] = np.sign(mix[over]) * (.7 + .2 * np.tanh((abs(mix[over]) - .7) / .2))
    pcm = (mix * 32767).astype('<i2')
    with av.open(str(OUT), 'w', options={'movflags': '+faststart'}) as out:
        v = out.add_stream('libx264', rate=FPS); v.width, v.height, v.pix_fmt = W, H, 'yuv420p'
        v.options = {'crf': '17', 'preset': 'fast', 'g': '60'}
        au = out.add_stream('aac', rate=SR); au.layout = 'stereo'; au.bit_rate = 256000
        i, step = 0, SR // FPS
        for cut, n in zip(CUTS, lengths):
            if cut[0] is None: ims = (Image.new('RGB', (W, H)) for _ in range(n))
            elif cut[0] == 'title': ims = (title(0) for _ in range(n))
            else: ims = pictures(cut[0], cut[1], n)
            if cut[0] and cut[1] in CROP:
                ims = (im.resize((W, H), Image.Resampling.BICUBIC, box=CROP[cut[1]]) for im in ims)
            got = 0
            for im in ims:
                f = av.VideoFrame.from_image(im); f.pts = i; f.time_base = Fraction(1, FPS)
                for p in v.encode(f): out.mux(p)
                q = av.AudioFrame.from_ndarray(pcm[i * step:(i + 1) * step].reshape(1, -1).copy(), format='s16', layout='stereo')
                q.sample_rate = SR; q.pts = i * step; q.time_base = Fraction(1, SR)
                for p in au.encode(q): out.mux(p)
                i += 1; got += 1
            assert got == n, (cut, got, n)
        for s in (v, au):
            for p in s.encode(): out.mux(p)
    for cut, s in zip(CUTS, starts): print(f'{s / FPS:6.2f}', cut[0], cut[1])
    print('length', total / FPS, 'peak', 20 * np.log10(abs(mix).max()))
if __name__ == '__main__': main()
