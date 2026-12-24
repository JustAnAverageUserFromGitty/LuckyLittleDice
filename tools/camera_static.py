"""The sound of the cheap old camera: python tools/camera_static.py <project>. Writes game/audio/camera/{hiss,slip0-3}.wav.
The user's TV static (Pixabay Content License, "TV Static" by DRAGON-STUDIO, asked for by the user on 23 December 2026) is one of three layers.
The other two are made here: the hiss of a worn tape and the little motor that pulls it. The recording itself stays out of Git: its licence
does not let anybody hand it on by itself. It lies in tools/sources/not_in_git/."""
import sys, wave, av, numpy as np
P = sys.argv[1]; SR = 32000; R = np.random.default_rng(23)
def load(p):
    c = av.open(p); r = av.AudioResampler(format='flt', layout='mono', rate=SR); return np.concatenate([q.to_ndarray().ravel() for f in c.decode(c.streams.audio[0]) for q in r.resample(f)])
def band(x, lo, hi): f = np.fft.rfftfreq(len(x), 1/SR)+1e-9; return np.fft.irfft(np.fft.rfft(x)/np.sqrt((1+(lo/f)**4)*(1+(f/hi)**4)), len(x))
rms = lambda x: np.sqrt((x**2).mean()); level = lambda x, db: x/rms(x)*10**(db/20)
def wander(n, hz, much):                                # a slow, irregular change that ends where it began
    t = np.arange(n)/n*2*np.pi; k = max(2, int(n/SR*hz)); return 1+much*sum(np.sin(j*t+R.uniform(0, 6.3))/np.sqrt(k) for j in range(1, k+1))
def save(name, x):
    w = wave.open(f'{P}/game/audio/camera/{name}.wav', 'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((np.clip(x, -1, 1)*32767).astype('<i2').tobytes()); w.close()
    print(f'{name:6} {len(x)/SR:5.2f} s  loudness {20*np.log10(rms(x)):6.1f} dB  peak {np.abs(x).max():.2f}')

raw = load(P+'/tools/sources/not_in_git/dragon-studio-tv-static-323620.mp3'); raw = raw[int(.15*SR):int(7.75*SR)]
L = int(6.4*SR); X = int(1.1*SR)
tv = band(raw, 190, 3600)[:L+X]; a = np.sqrt(np.linspace(0, 1, X)); tv = np.concatenate([tv[:X]*a+tv[L:L+X]*a[::-1], tv[X:L]])      # it runs into its own beginning
f = np.fft.rfftfreq(L, 1/SR); noise = np.fft.irfft(np.exp(2j*np.pi*R.random(len(f)))/np.sqrt(np.maximum(f, 60)), L)                       # a full circle: no seam
t = np.arange(L)/SR; hz = round(59*6.4)/6.4; wow = 2.2*np.sin(2*np.pi*t/6.4*3)+.8*np.sin(2*np.pi*t/6.4*11)
motor = sum(g*np.sin(2*np.pi*hz*k*t+wow*k*.12) for k, g in ((2, 1.), (4, .5), (6, .33), (10, .16)))*(1+.12*np.sin(2*np.pi*t*round(9.4*6.4)/6.4))
bed = level(tv, -26)*wander(L, .8, .10)+level(band(noise, 1800, 7000), -33)*wander(L, .5, .08)+level(motor, -39)
for at in (.9, 2.35, 2.42, 4.8):                        # the tape has been played too often
    i = int(at*SR); n = int(R.uniform(.004, .013)*SR); bed[i:i+n] += band(raw[i:i+n*6], 900, 6000)[:n]*np.hanning(n)*.32
save('hiss', level(bed, -26))
for k, s in enumerate((.17, .30, .46, .72)):            # the picture slips and catches itself
    n = int(s*SR); i = int((.4+1.6*k)*SR); x = raw[i:i+n]; q = np.arange(n)/SR
    lines = np.repeat(R.uniform(.25, 1., n//530+2), 530)[:n]; x = band(x, 350, 5200)*lines
    x += .5*band(raw[i+n:i+2*n], 120, 900)*np.repeat(R.uniform(0, 1., n//1900+2), 1900)[:n]
    e = np.minimum(1, q/.004)*np.minimum(1, (s-q)/.05)*(.55+.45*np.exp(-q/(s*.4))); x = x*e
    x = x/np.abs(x).max()+.42*np.sin(2*np.pi*(88*q-60*q*q))*np.exp(-q/.045)*np.minimum(1, q/.003)
    save(f'slip{k}', x/np.abs(x).max()*.62)
