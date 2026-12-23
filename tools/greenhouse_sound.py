"""Sounds of the greenhouse (F042): rain on glass, threads that are plucked, feet on glass, a watering can.
Made here from nothing but numbers and the user's own knocks (game/audio/ambience/real_*.wav).  python tools/greenhouse_sound.py"""
import numpy as np, wave, pathlib, sys
R = 44100
root = pathlib.Path(__file__).resolve().parent.parent / 'game' / 'audio'
out = root / 'web'
rng = np.random.default_rng(42)

def load(p):
    w = wave.open(str(root / p)); a = np.frombuffer(w.readframes(w.getnframes()), np.int16).astype(float) / 32768
    if w.getnchannels() == 2: a = a.reshape(-1, 2).mean(1)
    return np.interp(np.arange(0, len(a), w.getframerate() / R), np.arange(len(a)), a) if w.getframerate() != R else a

def save(name, a, peak=.7):
    a = a - a.mean(); a = a / max(np.abs(a).max(), 1e-9) * peak
    f = min(200, len(a) // 8); a[-f:] *= np.linspace(1, 0, f)
    w = wave.open(str(out / (name + '.wav')), 'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(R)
    w.writeframes((np.clip(a, -1, 1) * 32767).astype(np.int16).tobytes()); w.close()
    print(f"{name:12s} {len(a)/R:5.2f} s")

def band(a, lo, hi, soft=.35):
    f = np.fft.rfft(a); q = np.fft.rfftfreq(len(a), 1 / R); q[0] = 1e-3
    g = 1 / (1 + (lo / q) ** (2 / soft)) / (1 + (q / hi) ** (2 / soft)); return np.fft.irfft(f * g, len(a))

def ring(n, freqs, decays, amps):
    t = np.arange(n) / R; return sum(a * np.sin(2 * np.pi * f * t + rng.random() * 6) * np.exp(-t / d) for f, d, a in zip(freqs, decays, amps))

def room(a, long=.5, wet=.22, dark=5200):
    n = int(long * R); h = rng.standard_normal(n) * np.exp(-np.arange(n) / (n / 5)); h = band(h, 180, dark); h /= np.sqrt((h ** 2).sum())
    m = len(a) + n; return np.concatenate([a, np.zeros(n)]) + wet * np.fft.irfft(np.fft.rfft(a, m) * np.fft.rfft(h, m), m)

def put(dst, a, at, k=1.):
    i = int(at * R); m = min(len(a), len(dst) - i)
    if m > 0: dst[i:i + m] += a[:m] * k

# ---- threads: a string with a little stiffness, tied to a frame of timber and iron
def string(f, long, bright=.45, stiff=.00035, pluck=.13, decay=1.):
    n = int(long * R); t = np.arange(n) / R; a = np.zeros(n)
    for k in range(1, 34):
        g = f * k * np.sqrt(1 + stiff * k * k)
        if g > 9000: break
        amp = np.sin(np.pi * k * pluck) / k ** (1.6 - bright); d = decay * 1.3 / (1 + .16 * k ** 1.3)
        # it goes sharp when it is struck and comes down
        a += amp * np.sin(2 * np.pi * (g * t + g * .010 * .06 * (1 - np.exp(-t / .06))) + rng.random() * .3) * np.exp(-t / d)
    thumb = band(rng.standard_normal(int(.012 * R)), 700, 5000) * np.linspace(1, 0, int(.012 * R)) ** 2; put(a, thumb, 0, .5)
    return a

def frame_(a, k=.35):
    # what the string is tied to answers: hollow timber, and one iron latch
    n = int(.6 * R); h = ring(n, [94, 163, 231, 388, 612, 1470, 2310], [.12, .10, .08, .06, .04, .10, .07], [1, .8, .7, .5, .3, .22, .14]); h /= np.sqrt((h ** 2).sum())
    m = len(a) + n; return np.concatenate([a, np.zeros(n)]) + k * np.fft.irfft(np.fft.rfft(a, m) * np.fft.rfft(h, m), m)

def tear(long, seed):
    r = np.random.default_rng(seed); n = int(long * R); a = np.zeros(n); t = 0.
    while t < long:
        w = band(r.standard_normal(260), 1500, 9000) * np.exp(-np.arange(260) / 40.); put(a, w, t, r.uniform(.2, 1) * np.sin(np.pi * min(1, t / long)) ** .6); t += r.exponential(.0042) + .0012 * (1 + 2 * t / long)
    return a + band(r.standard_normal(n), 2500, 9000) * .05 * np.sin(np.pi * np.arange(n) / n)

def main():
    out.mkdir(exist_ok=True); knock = load('ambience/real_tap.wav'); i = int(np.argmax(np.abs(knock))); knock = knock[max(0, i - 200):i + 6000]; knock /= np.abs(knock).max()
    for k, f in enumerate([98., 87.3, 110., 73.4, 82.4]): save(f'pluck{k}', room(frame_(string(f, 1.7, .40 + .05 * k)), .5, .18), .6)
    for k, f in enumerate([61.7, 55.]): save(f'far{k}', band(room(frame_(string(f, 2.4, .1)), 1.1, .8, 1600), 30, 900), .5)
    # one low twang through metal, then the tension settling in the frame (docs/scare-direction.md)
    a = np.zeros(int(3.6 * R)); put(a, frame_(string(46.2, 2.8, .62, .0009, .09, 1.5), .8), 0)
    put(a, ring(int(1.6 * R), [287, 731, 1163, 1987, 3120], [.5, .42, .3, .2, .12], [.10, .10, .07, .05, .03]), .004)
    for q in range(9):
        w = band(rng.standard_normal(900), 300, 2600) * np.exp(-np.arange(900) / 130.); put(a, w, .9 + .24 * q + rng.random() * .12, .13 * (1 - q / 12))
    save('twang', room(a, .8, .22), .85)
    for k in range(3): save(f'tear{k}', tear([.42, .34, .6][k], k), .42)
    n = int(2. * R); t = np.arange(n) / R; a = np.zeros(n)            # threads trembling: a loop
    for f, m in [(46, 9), (69, 11), (92, 9), (138, 13)]: a += np.sin(2 * np.pi * f * t) * (.5 + .5 * np.sin(2 * np.pi * m * t)) / (f / 46)
    save('tremble', a, .35)
    # ---- feet: claws first, then the weight
    for k in range(5):
        n = int(.5 * R); g = rng.uniform(.9, 1.12); a = ring(n, np.array([1240, 2210, 3380, 4720, 6900]) * g, [.050, .040, .028, .018, .010], [.55, .5, .4, .25, .15])
        for c in range(2): put(a, ring(500, np.array([5200, 7400, 9100]) * g, [.002, .0016, .001], [1, .8, .5]), .011 * c + rng.random() * .006, .7)
        put(a, np.interp(np.arange(0, 4000, .8), np.arange(len(knock)), knock), .014, .55); save(f'glass{k}', a, .5)
    for k in range(4):
        n = int(.45 * R); a = np.zeros(n)
        for c in range(3): put(a, band(rng.standard_normal(240), 1800, 8000) * np.exp(-np.arange(240) / 34.), .012 * c + rng.random() * .008, .55)
        put(a, np.interp(np.arange(0, 6000, .72), np.arange(len(knock)), knock), .03, .9); a += band(rng.standard_normal(n), 900, 5000) * .06 * np.exp(-((np.arange(n) / R - .07) / .05) ** 2); save(f'foot{k}', room(a, .3, .12), .5)
    n = int(1.1 * R); a = ring(n, [412, 655, 1043, 1688, 2480, 3777], [.30, .26, .2, .16, .1, .06], [.7, .8, .6, .4, .3, .2]); put(a, knock, 0, .8); save('tin', a, .5)
    a = np.zeros(int(1.5 * R)); put(a, ring(n, [381, 603, 977, 1520, 2390], [.34, .3, .2, .15, .1], [.9, .8, .7, .5, .3]), .0)
    for q in range(6): put(a, ring(9000, np.array([436, 688, 1090, 1755]) * rng.uniform(.95, 1.05), [.12, .1, .08, .05], [.7, .6, .5, .3]), .19 + .17 * q * (1 - .05 * q), .5 * .72 ** q)
    save('tin_over', a, .6)
    # ---- panes
    a = np.zeros(int(1.2 * R))
    for q in range(26): put(a, ring(3000, np.array([930, 1710, 2890, 4300]) * rng.uniform(.93, 1.08), [.018, .014, .01, .006], [.8, .7, .5, .3]), .018 * q + rng.random() * .02 + .0007 * q * q, .88 ** q)
    save('pane', a, .5)
    a = np.zeros(int(1.6 * R)); put(a, ring(8000, [2100, 3900, 6100, 8800], [.03, .02, .012, .008], [.8, .8, .7, .5]), 0)
    for q in range(16): put(a, band(rng.standard_normal(300), 2500, 11000) * np.exp(-np.arange(300) / 30.), .02 + rng.exponential(.11), rng.uniform(.15, .6))
    save('crack', a, .6)
    # ---- water
    def drip(size): f = rng.uniform(700, 1500) / size; m = int(.05 * R); q = np.arange(m) / R; return np.sin(2 * np.pi * (f * q + f * 7 * q * q)) * np.exp(-q / (.010 * size)) * np.minimum(1, q / .001)
    n = int(2.6 * R); a = np.zeros(n)
    for q in range(1500): at = rng.random() * 2.45; put(a, drip(rng.uniform(.6, 1.7)), at, rng.uniform(.1, .7) * min(1, at / .25, (2.55 - at) / .5 if at > 2 else 1))
    env = np.minimum(1, np.minimum(np.arange(n) / (.2 * R), (n - np.arange(n)) / (.5 * R))); save('pour', a + band(rng.standard_normal(n), 1800, 7000) * .5 * env, .45)
    n = int(2.4 * R); a = np.zeros(n)
    for q in range(230): at = .15 + rng.beta(1.6, 2.4) * 1.9; put(a, drip(rng.uniform(1.6, 4.2)), at, rng.uniform(.3, 1.))
    put(a, band(rng.standard_normal(int(.35 * R)), 250, 3000) * np.exp(-np.arange(int(.35 * R)) / 3500.), .1, .8); put(a, ring(20000, [420, 660, 1050], [.1, .08, .05], [.3, .25, .2]), .06); save('dip', a, .55)
    # ---- rain on glass, and the first of it
    def hit(): g = rng.uniform(.75, 1.4); m = 900; return ring(m, np.array([1500, 2600, 4100, 6200]) * g, [.004, .0032, .002, .0014], [.6, .8, .7, .4]) + band(rng.standard_normal(m), 900, 7000) * np.exp(-np.arange(m) / 60.) * .5
    hits = [hit() for _ in range(60)]
    n = int(8 * R); a = np.zeros(n + R)
    for q in range(5200): put(a, hits[q % 60], rng.random() * 8, rng.pareto(2.6) * .22 + .05)
    a[:R] += a[n:n + R]; a = a[:n]; b = band(rng.standard_normal(n), 500, 6500); w = wave
    x = int(.5 * R); b[:x] = b[:x] * np.linspace(0, 1, x) + band(rng.standard_normal(n), 500, 6500)[:x] * np.linspace(1, 0, x); a = np.clip(a / a.std() * .16, -.9, .9) + b / b.std() * .05
    f = wave.open(str(out / 'rain.wav'), 'wb'); f.setnchannels(1); f.setsampwidth(2); f.setframerate(R); a = a / np.abs(a).max() * .7; f.writeframes((a * 32767).astype(np.int16).tobytes()); f.close(); print('rain          8.00 s, loops')
    n = int(6 * R); a = np.zeros(n); at = .1
    while at < 5.8: put(a, hits[int(rng.random() * 60)], at, rng.uniform(.3, 1)); at += rng.exponential(.55 * (1 - at / 7.) + .02)
    save('drops', room(a, .3, .15), .5)
    for k in range(3):
        n = int([6., 7.5, 5.][k] * R); t = np.arange(n) / R; a = np.zeros(n)
        for q in range(26): c = .25 + rng.exponential(1.1); a += np.exp(-np.maximum(0, t - c) / rng.uniform(.25, .9)) * (t > c) * rng.uniform(.2, 1) * band(rng.standard_normal(n), 22, rng.uniform(90, 260))
        save(f'thunder{k}', a * np.minimum(1, t / .3) * np.minimum(1, (n / R - t) / 1.5), .75)
    # ---- it breathes through its hair: legs rubbed against each other
    for k in range(3):
        n = int([1.1, .8, 1.6][k] * R); t = np.arange(n) / R; a = np.zeros(n); at = .02
        while at < n / R - .05: put(a, band(rng.standard_normal(200), 1400, 5200) * np.exp(-np.arange(200) / 45.), at, .4 + .6 * np.sin(np.pi * at * R / n)); at += .0105 + .004 * np.sin(at * 23) + rng.random() * .002
        save(f'rasp{k}', band(a, 300, 5200), .4)

if __name__ == '__main__': main()
