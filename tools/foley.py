"""Real recordings, cut up for the game: python tools/foley.py <project>. Needs PyAV (pip package `av`).
Reads tools/foley_src (all CC0, see docs/audio-sources.md). Writes game/audio/steps/<surface>/N.wav and game/audio/foley/*.wav, mono 16 bit.
Nothing is synthesized here: only cut, faded, filtered below 30 Hz and levelled, so that the surfaces match each other."""
import sys, os, glob, wave, shutil, av, numpy as np
P = sys.argv[1]; SR = 44100; SRC = P+'/tools/foley_src/'; OUT = P+'/game/audio/'
def load(n):
    r = av.AudioResampler('flt', 'mono', SR); out = [g.to_ndarray().reshape(-1) for f in av.open(SRC+n).decode(audio=0) for g in r.resample(f)]; return np.concatenate(out).astype(float)
def low(x, hz=30): f = np.fft.rfftfreq(len(x), 1/SR); return np.fft.irfft(np.fft.rfft(x)*f**2/(f**2+hz**2), len(x))
def env(x, n=441): m = len(x)//n; return np.sqrt((x[:m*n].reshape(m, n)**2).mean(1)+1e-14)
def loud(x): return env(np.pad(x, (0, SR//20)), SR//20).max()
def level(x, db, peak=.84):
    x = x*10**(db/20)/loud(x); k = peak*.5; a = np.abs(x); return np.where(a < k, x, np.sign(x)*(k+(peak-k)*np.tanh((a-k)/(peak-k))))      # only the sharpest tips give way
def fade(x, a=.003, b=.08): x = x.copy(); i = int(a*SR); j = min(len(x)//2, int(b*SR)); x[:i] *= np.linspace(0, 1, i); x[-j:] *= np.cos(np.linspace(0, np.pi/2, j))**2; return x
def save(path, x):
    os.makedirs(os.path.dirname(OUT+path), exist_ok=True); w = wave.open(OUT+path+'.wav', 'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((np.clip(x, -1, 1)*32767).astype('<i2').tobytes()); w.close()
def hits(x, gap, rise=1.9, floor=.16):
    e = np.convolve(env(x), np.ones(3)/3, 'same'); on = []; last = -999
    for i in range(3, len(e)):
        if e[i] > floor*e.max() and e[i] > rise*e[i-3] and i-last > gap*100: on.append(max(0, i-4)*441); last = i
    return on
def cut(x, at, s): return x[at:at+int(s*SR)]
def steps(kind, pieces, db=-17):
    shutil.rmtree(OUT+'steps/'+kind, ignore_errors=True)
    seen = []; pieces = [p for p in pieces if not any(len(p) == len(q) and np.allclose(p, q) for q in seen) and (seen.append(p) or True)]
    for i, p in enumerate(pieces): save('steps/%s/%d' % (kind, i), level(fade(low(p), .003, min(.08, len(p)/SR*.3)), db))
    print(kind, len(pieces), 'steps, %.2f s' % (np.mean([len(p) for p in pieces])/SR))

# Steel: somebody really walking on a grating. Keep the ordinary steps: neither the faintest nor the ones that shriek.
x = low(load('398937.ogg')); all_ = [(cut(x, a, .56), b-a) for a, b in zip(hits(x, .42), hits(x, .42)[1:]) if .54*SR < b-a < .70*SR]
def harsh(p): q = np.abs(np.fft.rfft(p))**2; f = np.fft.rfftfreq(len(p), 1/SR); return q[f > 2500].sum()/q.sum()
good = [p for p, _ in all_]; l = np.array([loud(p) for p in good]); h = np.array([harsh(p) for p in good]); keep = [p for p, a, b in zip(good, l, h) if np.percentile(l, 30) < a < np.percentile(l, 92) and b < np.percentile(h, 45)]
steps('steel', keep[::max(1, len(keep)//14)][:14])
x = load('530589.ogg'); on = hits(x, .7); steps('gravel', [cut(x, a, min(.75, (b-a)/SR-.02)) for a, b in zip(on, on[1:]+[len(x)])])
more = {'concrete': sorted(glob.glob(P+'/game/audio/night/0*footstep*.ogg'))}                  # GboxMikeFozzy's, already in the game
for k in ('concrete', 'wood', 'carpet', 'grass', 'snow'): steps(k, [load(os.path.basename(f)) for f in sorted(glob.glob(SRC+'footstep_%s_*.ogg' % k))]+[load(os.path.relpath(f, SRC)) for f in more.get(k, [])], {'carpet': -24, 'grass': -22}.get(k, -17))

def bits(name, src, gap, s, n, db, start=0., floor=.16, tail=.15):
    x = low(load(src)); x = x[int(start*SR):]; on = [a for a in hits(x, gap, 1.6, floor) if a+s*SR < len(x)]; on = sorted(sorted(on, key=lambda a: -loud(cut(x, a, s)))[:n])
    for i, a in enumerate(on): save('foley/%s%d' % (name, i), fade(level(cut(x, a, s), db), .012, tail))
    print(name, len(on))
def loop(name, src, a, s, db, x_s=.6):
    x = low(load(src)); x = x[int(a*SR):int((a+s+x_s)*SR)]; n = int(x_s*SR); k = np.sin(np.linspace(0, np.pi/2, n)); y = x[n:].copy(); y[-n:] = y[-n:]*k[::-1]+x[:n]*k
    save('foley/'+name, level(y, db)); print(name, round(len(y)/SR, 1), 's loop, seam', round(abs(y[0]-y[-1]), 3))
bits('creak', '680639.ogg', .7, .9, 8, -22)
bits('cloth', '788342.ogg', .5, .42, 10, -30, 12.)
bits('rustle', '611276.ogg', .5, .8, 6, -27)
bits('bed', '783802.ogg', .9, 1.3, 6, -24)
bits('rope_creak', '862995.ogg', 1.2, 1.2, 8, -22)
bits('wash', '338108.ogg', .6, 1.1, 6, -20, 0., .10)
loop('rope_strain', '547862.ogg', 12., 12., -22); loop('tap', '202529.ogg', 4., 14., -24)
