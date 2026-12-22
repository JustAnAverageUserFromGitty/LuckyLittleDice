"""What you hear while Pip cleans the glass, the way between table and room, and the handling of your cursor.
python tools/wipe_sound.py <project>  ->  game/audio/wipe/*.wav, game/audio/cross_in.wav, cross_out.wav. All made here, nothing downloaded.
The bed is quiet on purpose: a room that hums, somebody breathing too near, and a tune behind a wall that can't find its last note."""
import sys, os, wave, numpy as np
P = sys.argv[1]; SR = 32000; rng = np.random.default_rng(9); T = lambda s: np.arange(int(s*SR))/SR
os.makedirs(P+'/game/audio/wipe', exist_ok=True)
def band(x, lo, hi): f = np.fft.rfftfreq(len(x), 1/SR)+1e-9; return np.fft.irfft(np.fft.rfft(x)/np.sqrt((1+(lo/f)**6)*(1+(f/hi)**6)), len(x))
norm = lambda x: x/(np.abs(x).max()+1e-9)
hiss = lambda n: rng.standard_normal(n)
def save(name, x, peak):
    x = norm(x)*peak; w = wave.open(f'{P}/game/audio/{name}.wav', 'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x*32767).astype('<i2').tobytes()); w.close()
    q = np.abs(np.fft.rfft(x))**2; f = np.fft.rfftfreq(len(x), 1/SR); print(f'{name:16} {len(x)/SR:5.2f}s rms {20*np.log10(x.std()):6.1f} dB  above 4k {100*q[f>4000].sum()/q.sum():.1f}%')
def bump(t, a, b): u = np.clip((t-a)/(b-a), 0, 1); return np.sin(np.pi*u)**1.4
def breath(t, at, long, lo, hi, g):
    e = bump(t, at, at+long); return g*norm(band(hiss(len(t)), lo, hi))*e*(1+.25*np.sin(2*np.pi*23*t))
def voice(f, t, open_):                                            # a hum with the mouth nearly shut, heard through a wall
    ph = 2*np.pi*np.cumsum(f)/SR; x = sum(np.sin(ph*k)/k**1.7 for k in range(1, 7)); return band(x, 120, 520+240*open_)
# ---- the bed: 16 seconds, loops without a seam (it begins and ends between two breaths)
S = 16.; t = T(S)
low = np.sin(2*np.pi*43*t)+.8*np.sin(2*np.pi*46.0625*t)+.35*np.sin(2*np.pi*86.125*t+1.5*np.sin(2*np.pi*t/8))
low *= .6+.4*np.sin(2*np.pi*t/16-np.pi/2)
air = norm(band(hiss(len(t)), 70, 420)); air = air*np.clip(np.minimum(t, S-t)/.4, 0, 1)
b = sum(breath(t, k*4+.35, 1.35, 420, 2300, .62)+breath(t, k*4+1.95, 1.75, 260, 1500, .95) for k in range(4))
tune = np.zeros(len(t)); notes = [(1.2, 220), (2.5, 262), (3.8, 247), (5.1, 196), (8.4, 220), (9.7, 262), (11.0, 247), (12.3, 188.5)]
for at, f in notes:
    n = int(1.7*SR); i = int(at*SR); u = np.arange(n)/SR; glide = f*(1-.045*np.exp(-u/.10))*(1-.022*u)*(1+.008*np.sin(2*np.pi*4.6*u))
    tune[i:i+n] += voice(glide, u, .3)*np.sin(np.pi*np.clip(u/1.7, 0, 1))**.7
wet = np.zeros(len(t))
for at in (3.55, 7.7, 10.35, 14.9):                                 # a mouth that opens
    n = int(.09*SR); i = int(at*SR); wet[i:i+n] += band(hiss(n), 500, 2600)*np.exp(-np.arange(n)/SR/.018)
save('wipe/bed', .50*norm(low)+.10*air+.40*norm(b)+.22*norm(tune)+.10*norm(wet), .62)
# ---- a dry cloth on wet glass: it slips and it catches
for v in range(3):
    s = 1.15; t = T(s); f = [410, 350, 475][v]*(1+.20*np.sin(2*np.pi*(1.1+.3*v)*t+v)+.05*np.sin(2*np.pi*9*t)); ph = 2*np.pi*np.cumsum(f)/SR
    stick = .5+.5*np.sign(np.sin(2*np.pi*(27+9*np.sin(2*np.pi*1.3*t+v))*t)); x = sum(np.sin(ph*k)/k for k in range(1, 6))*(.35+.65*band(stick, 1, 160)); drag = norm(band(hiss(len(t)), 180, 1500))
    save(f'wipe/squeak{v}', (.50*norm(x)+.75*drag)*bump(t, 0, s)*(.5+.5*np.sin(2*np.pi*2.2*t+v)**2), .55)
# ---- a palm full of it, dragged
s = 1.5; t = T(s); x = np.zeros(len(t))
for k in range(130): i = int(rng.uniform(.02, 1.35)*SR); n = int(rng.uniform(.006, .03)*SR); x[i:i+n] += rng.uniform(.2, 1)*np.sin(2*np.pi*rng.uniform(130, 620)*np.arange(n)/SR)*np.hanning(n)
save('wipe/palm', norm(x)*.9*bump(t, 0, s)**.5+.45*norm(band(hiss(len(t)), 90, 800))*bump(t, 0, s), .7)
# ---- breathed on
s = 1.7; t = T(s); x = norm(band(hiss(len(t)), 240, 1900))*np.clip(t/.10, 0, 1)*np.exp(-t/.62); g = voice(92*(1-.12*t), t, 1)
save('wipe/fog', x+.28*norm(g)*np.exp(-t/.5)*np.clip(t/.08, 0, 1), .7)
# ---- a finger drawing on it
s = 1.; t = T(s); f = 300+140*np.sin(2*np.pi*.8*t); x = np.sin(2*np.pi*np.cumsum(f)/SR+1.6*np.sin(2*np.pi*31*t)); save('wipe/finger', (.5*x+.5*norm(band(hiss(len(t)), 200, 1400)))*bump(t, 0, s), .45)
# ---- two heartbeats, for before the blow
s = 1.; t = T(s); x = sum(g*np.sin(2*np.pi*(46+34*np.exp(-np.clip(t-a, 0, 9)/.03))*np.clip(t-a, 0, 9))*np.exp(-np.clip(t-a, 0, 9)/.075)*(t > a) for a, g in ((.02, 1), (.30, .7))); save('wipe/heart', x, .85)
# ---- your cursor: taken, chewed, spat out, thrown, landing
s = .28; t = T(s); save('wipe/take', norm(band(hiss(len(t)), 250, 1900))*np.exp(-t/.05)+.8*np.sin(2*np.pi*(210-300*t)*t)*np.exp(-t/.05), .6)
s = 1.; t = T(s); x = np.zeros(len(t))
for a in (.05, .33, .62): i = int(a*SR); n = int(.13*SR); u = np.arange(n)/SR; x[i:i+n] += (norm(band(hiss(n), 300, 2100))*np.exp(-u/.03)+.8*np.sin(2*np.pi*150*u)*np.exp(-u/.03))
save('wipe/chew', x, .6)
s = .3; t = T(s); save('wipe/spit', norm(band(hiss(len(t)), 500, 3000))*np.exp(-t/.035)+.6*np.sin(2*np.pi*(150+500*t)*t)*np.exp(-t/.05), .6)
s = .42; t = T(s); f = 260+1500*t; save('wipe/throw', norm(band(hiss(len(t)), 260, 1700))*bump(t, 0, s)**1.5, .5)
s = .16; t = T(s); save('wipe/land', np.sin(2*np.pi*(190-420*t)*t)*np.exp(-t/.03)+.4*norm(band(hiss(len(t)), 200, 1500))*np.exp(-t/.014), .6)
# ---- table to room and back: the air goes out of one place and comes up in the other
s = 2.4; t = T(s); w = norm(band(hiss(len(t)), 60, 520)); sweep = np.sin(2*np.pi*np.cumsum(118*np.exp(-t/1.3)+34)/SR)
x = .55*w*np.clip(t/1.3, 0, 1)**2*np.exp(-np.clip(t-1.3, 0, 9)/.35)+.65*sweep*np.clip(t/.9, 0, 1)*np.exp(-np.clip(t-1.4, 0, 9)/.4)
save('cross_in', x*np.clip((s-t)/.3, 0, 1), .55)
s = 1.7; t = T(s); w = norm(band(hiss(len(t)), 80, 700)); x = .6*w*np.exp(-t/.5)*np.clip(t/.05, 0, 1)+.5*np.sin(2*np.pi*np.cumsum(38+70*t/s)/SR)*bump(t, 0, s); save('cross_out', x*np.clip((s-t)/.3, 0, 1), .5)
