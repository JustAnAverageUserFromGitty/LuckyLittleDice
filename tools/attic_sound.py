"""Sounds of the attic (F032): a wind-up comb, curtain rings, porcelain on wood, a roof that is lifted off, and a car horn eight times too big.
Made here from numbers, the user's own knocks and creaks (game/audio), nothing else.  python tools/attic_sound.py"""
import numpy as np
import greenhouse_sound as G
from greenhouse_sound import R, load, save, band, ring, room, put, root
G.out = root / 'attic'
rng = np.random.default_rng(32); G.rng = rng

def lower(a, k):                                   # k times as slow, and that much deeper
    n = int(len(a) * k); return np.interp(np.arange(n) / k, np.arange(len(a)), a)

def comb(f, seed):
    """One tooth of a steel comb in a wooden box: a bar fixed at one end, so the next tone up is 6.27 times higher."""
    r = np.random.default_rng(seed); n = int(2.6 * R); a = ring(n, [f, f * 1.003, f * 2.0, f * 6.27, f * 17.5], [.95, .8, .35, .10, .02], [1, .35, .13, .10, .03])
    put(a, band(r.standard_normal(500), 900, 5200) * np.linspace(1, 0, 500) ** 3, 0, .10)
    box = ring(int(.25 * R), [172, 268, 415, 640], [.05, .045, .03, .02], [1, .8, .6, .4]); box /= np.sqrt((box ** 2).sum()); m = len(a) + len(box)
    return band(np.concatenate([a, np.zeros(len(box))]) + .5 * np.fft.irfft(np.fft.rfft(a, m) * np.fft.rfft(box, m), m), 90, 3300)

def rings(count, long, size, seed):
    """Curtain rings along a brass rod: each one runs, stops against the next, and the whole row is pushed on."""
    r = np.random.default_rng(seed); n = int((long + .5) * R); a = np.zeros(n); t = np.arange(n) / R
    run = band(r.standard_normal(n), 900 / size, 6000 / size ** .5) * np.clip(np.sin(np.pi * np.clip(t / long, 0, 1)), 0, 1) ** .6 * (.6 + .4 * np.sin(t * 31 / size + 2 * np.sin(t * 7)))
    a += .10 * run
    for i in range(count):
        at = long * (.10 + .86 * (i / max(1, count - 1)) ** .8) + r.uniform(-.02, .02); g = r.uniform(.93, 1.07) / size; m = int(.35 * R)
        k = ring(m, np.array([1310, 2050, 3370, 4900]) * g, np.array([.045, .034, .020, .012]) * size, [1, .7, .5, .25]); put(k, band(r.standard_normal(260), 700, 5000) * np.linspace(1, 0, 260) ** 2, 0, .7); put(a, k, at, r.uniform(.4, 1.) * (.6 + .5 * i / count))
    return a

def main():
    G.out.mkdir(exist_ok=True)
    knock = load('ambience/real_tap.wav'); i = int(np.argmax(np.abs(knock))); knock = knock[max(0, i - 200):i + 6000]; knock /= np.abs(knock).max()
    chairs = [load('place/chair%d.wav' % i) for i in range(5)]; creak = [load('foley/creak%d.wav' % i) for i in range(8)]; strain = load('foley/rope_strain.wav')
    for i, f in enumerate([196.0, 220.0, 261.6, 293.7, 329.6, 392.0, 440.0, 523.3]): save('comb%d' % i, comb(f, i), .5)
    save('rings_small', band(rings(9, .85, .62, 3), 700, 7000), .42)
    save('rings_big', room(rings(8, 1.35, 1.75, 5), .5, .16, 3600), .75)
    def china(size, wood, seed):
        r = np.random.default_rng(seed); g = r.uniform(.94, 1.06) / size; m = int(.5 * R); a = np.zeros(m); w = lower(knock, size ** .5)
        put(a, ring(m, np.array([1720, 2890, 4310, 6150]) * g, np.array([.030, .021, .013, .008]) * size, [.9, .75, .5, .3]), 0, 1.); put(a, w, 0, wood); return a
    for i in range(4): save('step%d' % i, room(china(1.35, 1.5, 20 + i), .35, .10, 3200), .62)
    for i in range(4): save('tick%d' % i, china(.9, .5, 30 + i), .45)
    for i in range(3): save('thud%d' % i, room(china(5.6, 2.1, 40 + i) + .5 * np.pad(ring(int(.5 * R), [46, 71], [.16, .10], [1, .6]), (0, 0)), .7, .22, 1500), .85)
    # a weighted eye: lead, a short fall, china
    a = np.zeros(int(.5 * R)); put(a, china(1.0, .5, 50), .0, .45); put(a, china(1.2, .8, 51), .085, 1.); save('eyes', a, .5)
    b = np.zeros(int(1.6 * R)); put(b, china(5.0, 1.4, 52), .0, .5); put(b, china(6.5, 2.2, 53), .16, 1.); save('eyes_big', room(b, .8, .25, 2200), .9)
    # the eye at the window falls open: lead and china, the pane, and every tooth of the comb at once
    n = int(1.9 * R); c = np.zeros(n); put(c, china(6.0, 2.6, 54), 0, 2.2); put(c, lower(knock, 3.4), 0, 2.4); put(c, ring(int(1.2 * R), [38, 57, 83], [.35, .25, .16], [1, .8, .5]), 0, 1.5)
    for i, f in enumerate([196., 207.6, 220., 233., 261.6, 277.2, 311., 329.6, 349.2, 392., 415.3, 440.]): put(c, comb(f * 1.5, 70 + i), .012 + .004 * i, .34)
    for i in range(7): put(c, china(1.6, .8, 60 + i), .05 + .33 * rng.random(), rng.uniform(.3, .8))
    put(c, band(rng.standard_normal(int(.35 * R)), 900, 7000) * np.exp(-np.arange(int(.35 * R)) / (.05 * R)), .0, 4.); c = np.tanh(room(c, .9, .22, 3800) * .55); G.out = root / 'shock'; save('china', c, .97); G.out = root / 'attic'
    # small furniture on a small floor, and the same thing done to the big one
    n = int(.9 * R); t = np.arange(n) / R; s = band(rng.standard_normal(n), 420, 3400) * (np.sin(np.pi * t / .9) ** .5) * (.55 + .45 * np.sign(np.sin(2 * np.pi * (34 * t + 6 * np.sin(t * 5)))) * rng.uniform(.6, 1, n)); save('slide_small', s, .30)
    for j, (c, k) in enumerate(((0, 1.9), (2, 2.2), (3, 1.7))):
        a = lower(chairs[c], k); m = len(a); low = band(rng.standard_normal(m), 40, 190) * np.convolve(np.abs(a), np.ones(1800) / 1800, 'same') * 5; save('slide_big%d' % j, room(band(a, 45, 3000) / np.abs(a).max() + low / max(np.abs(low).max(), 1e-6) * .45, .5, .18, 2400), .8)
    # the roof
    n = int(4.6 * R); a = np.zeros(n); t = np.arange(n) / R
    put(a, lower(strain, 2.6), 0, 1.1 / np.abs(strain).max())
    for i in range(9): c = lower(creak[i % 8], rng.uniform(2.0, 3.2)); put(a, c / np.abs(c).max(), rng.uniform(0, 2.8), rng.uniform(.3, .8))
    for i in range(26): put(a, lower(knock, rng.uniform(.7, 1.6)), .15 + 1.6 * rng.random() ** 2, rng.uniform(.10, .5))
    a += .30 * band(rng.standard_normal(n), 28, 90) * np.sin(np.pi * np.clip(t / 4.4, 0, 1)) ** .7 / .05 * .05 * 6
    save('opens', room(band(a, 26, 4200), .9, .2, 2400), .85)
    a = np.zeros(int(2.8 * R)); put(a, ring(int(1.6 * R), [31, 47, 68, 96], [.5, .4, .25, .16], [1, .9, .6, .4]), 0, 1.); put(a, lower(knock, 4.5), 0, 1.4); put(a, lower(knock, 2.8), .07, .8)
    for i in range(18): put(a, lower(knock, rng.uniform(.6, 1.2)), .1 + .9 * rng.random(), rng.uniform(.04, .16))
    save('shuts', room(a, 1.1, .3, 1900), .92)
    n = int(2.4 * R); t = np.arange(n) / R; e = rng.random(n) > 1 - .0045 * np.exp(-t / .9); save('dust', band(e * rng.uniform(.2, 1, n), 1500, 8000), .22)
    # two reeds a third apart, in a street, and everything four times too low
    n = int(1.75 * R); t = np.arange(n) / R; a = np.zeros(n)
    for f in (97.0, 121.5):
        for k in range(1, 22): a += np.sin(2 * np.pi * f * k * t + k * k * .4) * k ** -.55 / (1 + ((f * k - 620) / 420) ** 2)
    a *= np.clip(t / .035, 0, 1) * np.clip((1.5 - t) / .06, 0, 1); a = np.tanh(a * 1.4 / np.abs(a).max()); a = room(a, 1.9, .55, 900); save('horn', band(a, 40, 950), .9)
    n = int(.42 * R); a = np.zeros(n)                            # a bead chain, and the switch in the socket
    for i in range(9): put(a, ring(900, np.array([3900, 5600, 7400]) * rng.uniform(.9, 1.1), [.004, .003, .002], [1, .7, .4]), .012 * i + rng.uniform(0, .006), rng.uniform(.08, .22))
    put(a, lower(knock, .55), .16, .6); put(a, ring(1600, [1240, 2650, 4100], [.008, .006, .004], [1, .8, .5]), .16, .8); save('chain', a, .5)

if __name__ == '__main__': main()
