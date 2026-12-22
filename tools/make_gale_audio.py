# Builds the gale sounds from scratch: no recordings, nothing downloaded.
# Usage: python tools/make_gale_audio.py   (needs numpy)
# Writes game/assets/m032/gale.wav (14 s seamless stereo loop: wind shrieking in the rigging),
# hull_slam.wav (a sea hitting the hull) and sea_screech.wav (a long metallic cry, far off).
# A wire in wind sings at about 0.2 * speed / diameter, so every tone here follows the gusts.
import numpy as np, wave, os

SR = 44100
rng = np.random.default_rng(412)
ROOT = os.path.join(os.path.dirname(__file__), "..", "game", "assets", "m032")


def shaped(n, shape):
    f = np.maximum(np.fft.rfftfreq(n, 1 / SR), 1.0)
    return np.fft.irfft(np.fft.rfft(rng.standard_normal(n)) * shape(f), n)


def band(lo, hi, tilt=0.0):
    return lambda f: (f / 1000.0) ** tilt / (1 + (lo / f) ** 4) / (1 + (f / hi) ** 4)


def norm(x, peak=1.0):
    return x / (np.max(np.abs(x)) + 1e-9) * peak


def slow(n, hz):
    """Circular smooth random curve, about -1..1."""
    x = shaped(n, lambda f: (f < hz) * 1.0)
    return x / (np.std(x) * 2.2)


def write(name, chans):
    d = np.clip(np.stack(chans, 1), -1, 1)
    with wave.open(os.path.join(ROOT, name), "wb") as w:
        w.setnchannels(d.shape[1]); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((d * 32767).astype("<i2").tobytes())
    print("wrote", name, "%.2fs peak %.2f rms %.3f" % (len(d) / SR, np.abs(d).max(), np.sqrt((d ** 2).mean())))


N = SR * 14
t = np.arange(N) / SR
# Gust speed, made of whole cycles of the loop so it joins without a seam.
gust = .5 + .5 * np.tanh(1.5 * (.6 * np.sin(2 * np.pi * 2 * t / 14) + .5 * np.sin(2 * np.pi * 3 * t / 14 + 1.1)
                                + .35 * np.sin(2 * np.pi * 7 * t / 14 + 2.3) + .25 * slow(N, 3)))


def wire(base, rise, width):
    freq = base * (.62 + rise * gust) * (1 + .012 * slow(N, 9))
    cycles = freq.sum() / SR
    freq *= round(cycles) / cycles                       # close the phase at the loop point
    ph = 2 * np.pi * np.cumsum(freq) / SR
    rough = 1 + .5 * slow(N, width)                      # turbulence makes the tone flutter
    tone = np.sin(ph) + .33 * np.sin(2 * ph + .4) + .14 * np.sin(3 * ph)
    return tone * np.clip(rough, 0, 2) * gust ** 2.2


def gale(ch):
    roar = norm(shaped(N, band(45, 520, -.9))) * (.45 + .55 * gust)
    rush = norm(shaped(N, band(700, 5200, -.3))) * gust ** 1.6
    wires = [(430, .62, 24), (655, .7, 31), (1010, .8, 38), (1490, .72, 45)]
    sing = sum(wire(b * (1 + .006 * ch), r, w) * a for (b, r, w), a in zip(wires, [.5, .42, .34, .17]))
    return norm(roar * .5 + rush * .26 + norm(sing) * .34, .8)


write("gale.wav", [gale(0), gale(1)])

# A sea striking the hull: a low boom through the planking, then the water coming down on deck.
n = int(SR * 2.6)
u = np.arange(n) / SR
boom = np.sin(2 * np.pi * (58 * u + 9 * np.exp(-u / .05) * .05)) * np.exp(-u / .22)
panel = sum(np.sin(2 * np.pi * f * u + p) * np.exp(-u / d) for f, p, d in [(112, .3, .14), (171, 1.2, .1), (263, 2., .06)])
crash = norm(shaped(n, band(160, 3200, -.35))) * np.interp(u, [0, .012, .12, .5, 2.6], [0, 1, .7, .3, 0])
fall = norm(shaped(n, band(900, 8000, .1))) * np.interp(u, [0, .25, .6, 1.3, 2.6], [0, .05, .5, .3, 0])
slam = norm(boom) * .75 + norm(panel) * .3 + crash * .5 + fall * .4
write("hull_slam.wav", [norm(slam, .86)])

# The screech: metal dragged under load somewhere out on the water. Stick-slip excites a few
# unrelated resonances that slide as the load changes; distance takes the top off and adds a tail.
n = int(SR * 5.2)
u = np.arange(n) / SR
glide = np.interp(u, [0, .6, 1.7, 2.6, 3.4, 5.2], [.82, 1.0, 1.21, 1.08, .86, .8])
flutter = 1 + .018 * np.sin(2 * np.pi * 6.3 * u + 2 * slow(n, 2)) + .02 * slow(n, 14)
out = np.zeros(n)
for f, a in [(390, .5), (617, 1.), (934, .8), (1382, .5), (2110, .26)]:
    ph = 2 * np.pi * np.cumsum(f * glide * flutter * (1 + .006 * slow(n, 30))) / SR
    out += a * np.sin(ph + 1.4 * np.sin(ph * .5)) * (1 + .45 * slow(n, 40))
env = np.interp(u, [0, .5, 1.5, 2.4, 3.1, 3.7, 5.2], [0, .3, 1, .75, .35, 0, 0])
dry = norm(out * env)
tail = norm(shaped(n, band(200, 2200, -.4))) * np.exp(-u / .75)
wet = np.fft.irfft(np.fft.rfft(dry, 2 * n) * np.fft.rfft(tail, 2 * n), 2 * n)[:n]
far = np.fft.irfft(np.fft.rfft(norm(dry) * .35 + norm(wet) * .8) / (1 + (np.fft.rfftfreq(n, 1 / SR) / 2400) ** 2), n)
far *= np.interp(u, [0, 4.4, 5.2], [1, 1, 0])
write("sea_screech.wav", [norm(far, .8)])
