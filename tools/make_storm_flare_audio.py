# Builds the storm and flare sounds from scratch: no recordings, nothing downloaded.
# Usage: python tools/make_storm_flare_audio.py   (needs numpy)
# Writes game/assets/m032/rain_outside.wav, rain_roof.wav (seamless loops, stereo)
# and game/assets/dive/flare_strike.wav, flare_ignite.wav, flare_burn.wav (loop), flare_out.wav.
# Loops are made in the frequency domain, so they are circular and join without a click.
import numpy as np, wave, os

SR = 44100
rng = np.random.default_rng(1103)
ROOT = os.path.join(os.path.dirname(__file__), "..", "game", "assets")


def shaped(n, shape):
    """Circular noise whose spectrum follows shape(freq_hz)."""
    spec = np.fft.rfft(rng.standard_normal(n))
    f = np.fft.rfftfreq(n, 1 / SR)
    return np.fft.irfft(spec * shape(np.maximum(f, 1.0)), n)


def band(lo, hi, tilt=0.0):
    return lambda f: (f / 1000.0) ** tilt * (1 / (1 + (lo / f) ** 4)) * (1 / (1 + (f / hi) ** 4))


def cconv(x, k):
    """Circular convolution (keeps a loop seamless)."""
    n = len(x)
    return np.fft.irfft(np.fft.rfft(x) * np.fft.rfft(k, n), n)


def drops(n, rate, f_lo, f_hi, decay, rough=0.0):
    """Many small impacts: each a short decaying tone, randomly pitched and placed."""
    out = np.zeros(n)
    count = int(rate * n / SR)
    klen = int(SR * decay * 6)
    t = np.arange(klen) / SR
    for _ in range(count):
        at = rng.integers(0, n)
        f = rng.uniform(f_lo, f_hi)
        a = rng.lognormal(0, 0.6)
        k = a * np.sin(2 * np.pi * f * t * (1 + rough * t * 30)) * np.exp(-t / decay)
        end = at + klen
        if end <= n:
            out[at:end] += k
        else:
            out[at:] += k[: n - at]
            out[: end - n] += k[n - at:]
    return out


def norm(x, peak=0.89):
    return x / (np.max(np.abs(x)) + 1e-9) * peak


def write(path, chans):
    data = np.stack(chans, 1) if isinstance(chans, (list, tuple)) else chans[:, None]
    data = np.clip(data, -1, 1)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with wave.open(path, "wb") as w:
        w.setnchannels(data.shape[1])
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes((data * 32767).astype("<i2").tobytes())
    print("wrote", os.path.relpath(path), f"{len(data) / SR:.2f}s")


def fade(n, a, b):
    """Raised-cosine envelope: rises over a samples, falls over the last b samples."""
    e = np.ones(n)
    if a:
        e[:a] = 0.5 - 0.5 * np.cos(np.linspace(0, np.pi, a))
    if b:
        e[-b:] *= 0.5 + 0.5 * np.cos(np.linspace(0, np.pi, b))
    return e


# ---------------------------------------------------------------- storm
N = SR * 9
loop_t = np.arange(N) / SR


def gusts(seed_shift):
    # slow, loop-periodic wind swell made of whole cycles of the loop length
    g = np.zeros(N)
    for k, amp in [(1, .35), (2, .25), (3, .18), (5, .12)]:
        g += amp * np.sin(2 * np.pi * k * loop_t / 9 + seed_shift * k * 1.7)
    return 0.75 + 0.25 * g


def rain_outside(ch):
    hiss = shaped(N, band(900, 11000, 0.25))                 # the roar of countless drops on water
    wash = shaped(N, band(120, 900, -0.6))                    # body of a downpour
    wind = shaped(N, band(40, 420, -1.0)) * gusts(ch)         # wind over open sea
    patter = drops(N, 2600, 1500, 5200, 0.0016, 0.4)          # near drops on deck and rail
    plinks = drops(N, 260, 700, 1800, 0.004)                  # bigger drops off the rigging
    mix = norm(hiss) * .52 + norm(wash) * .30 + norm(wind) * .34 + norm(patter) * .26 + norm(plinks) * .11
    return norm(mix, .78)


def rain_roof(ch):
    # Heard from inside a small cabin: a dense drumming on the coachroof, the high end dulled.
    drum = drops(N, 3400, 180, 900, 0.006, 0.2)
    drum = cconv(drum, np.exp(-np.arange(400) / 90.0))       # the roof panel rings a little
    rumble = shaped(N, band(60, 700, -0.8))
    hiss = shaped(N, band(400, 2600, 0.0))
    wind = shaped(N, band(30, 220, -1.2)) * gusts(ch + 3)
    mix = norm(drum) * .48 + norm(rumble) * .34 + norm(hiss) * .16 + norm(wind) * .26
    return norm(mix, .78)


write(os.path.join(ROOT, "m032", "rain_outside.wav"), [rain_outside(0), rain_outside(1)])
write(os.path.join(ROOT, "m032", "rain_roof.wav"), [rain_roof(0), rain_roof(1)])

# ---------------------------------------------------------------- flare (heard underwater)
# Water carries the low end and smothers the top: everything is low-passed near 2.5 kHz.
UNDER = lambda f: 1 / (1 + (f / 2500.0) ** 3)


def underwater(x):
    n = len(x)
    f = np.fft.rfftfreq(n, 1 / SR)
    return np.fft.irfft(np.fft.rfft(x) * UNDER(np.maximum(f, 1)), n)


def strike():
    # The cap's abrasive face dragged across the striker: stick-slip grains, about 0.3 s.
    n = int(SR * .42)
    t = np.arange(n) / SR
    grit = shaped(n, band(700, 6000, 0.3))
    stick = 0.55 + 0.45 * np.sign(np.sin(2 * np.pi * (70 + 60 * t) * t)) * rng.uniform(.6, 1, n)
    env = np.interp(t, [0, .02, .08, .26, .32, .42], [0, 1, .85, .9, .2, 0])
    return norm(underwater(grit * stick * env), .8)


def burn_core(n, fierce=1.0):
    # A pyrotechnic flame underwater: roaring gas, crackle and a boil of bubbles.
    roar = shaped(n, band(90, 1800, -0.4))
    crackle = drops(n, 900 * fierce, 900, 3200, 0.0009)
    bubbles = drops(n, 160 * fierce, 280, 1300, 0.012, 1.6)   # rising chirps
    return norm(roar) * .58 + norm(crackle) * .3 + norm(bubbles) * .34


def ignite():
    n = int(SR * 1.6)
    t = np.arange(n) / SR
    thump = np.sin(2 * np.pi * (95 - 40 * t) * t) * np.exp(-t / .09)
    fizz = shaped(n, band(300, 5000, 0.2)) * np.interp(t, [0, .05, .25, .6, 1.6], [0, 1, .7, .5, .45])
    core = burn_core(n) * np.interp(t, [0, .15, .6, 1.6], [0, .3, .9, 1])
    x = norm(thump) * .7 + norm(fizz) * .45 + core * .8
    return norm(underwater(x) * fade(n, 40, int(SR * .25)), .85)


def burn():
    n = SR * 4
    return norm(underwater(burn_core(n)), .6)   # circular, so it loops cleanly


def out():
    # The last of the composition: the roar coughs, stutters, a final fizz, then only bubbles.
    n = int(SR * 3.2)
    t = np.arange(n) / SR
    core = burn_core(n, .7)
    stutter = np.clip(np.sin(2 * np.pi * (3.2 + 4 * t) * t) * 1.6 + .4, 0, 1)
    env = np.interp(t, [0, .6, 1.4, 2.0, 2.3, 3.2], [1, .8, .55, .25, .05, 0]) * stutter
    sizzle = shaped(n, band(1200, 6000, 0.3)) * np.interp(t, [0, 1.8, 2.1, 2.5, 3.2], [0, 0, .4, .1, 0])
    tail = drops(n, 40, 300, 900, 0.02, 2.0) * np.interp(t, [0, 1.8, 3.2], [0, .5, 0])
    x = core * env + norm(sizzle) * .25 + norm(tail) * .2
    return norm(underwater(x) * fade(n, 0, int(SR * .3)), .7)


write(os.path.join(ROOT, "dive", "flare_strike.wav"), strike())
write(os.path.join(ROOT, "dive", "flare_ignite.wav"), ignite())
write(os.path.join(ROOT, "dive", "flare_burn.wav"), burn())
write(os.path.join(ROOT, "dive", "flare_out.wav"), out())
