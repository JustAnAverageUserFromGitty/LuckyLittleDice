"""The hits, second generation: python tools/scare_sound.py <project>. Writes game/audio/shock/{shade,grab,wall}{,_b,_c}.wav, after0-2, heart_after, far0-3, near0-3.
What makes a sound frightening, from the research (docs/core/Claude-harder-hits.md):
  attack     it is there within a few milliseconds
  rough      its loudness shakes 30 to 150 times a second, as a scream does and speech never does
  body       something low that is felt, but most of it where a small speaker can still play it (300 to 4000 Hz)
  after      it does not stop dead any more: a building goes on ringing for four seconds, on its own (after*.wav)
Everything is from CC0 recordings (tools/sources/cc0_scares/SOURCES.md) and from what the project already has."""
import sys, wave, av, numpy as np
P = sys.argv[1]; S = P+'/tools/sources/cc0_scares/'; SR = 32000; T = lambda s: np.arange(int(s*SR))/SR
def load(p):
    c = av.open(p); r = av.AudioResampler(format='flt', layout='mono', rate=SR); o = [q.to_ndarray().ravel() for f in c.decode(c.streams.audio[0]) for q in r.resample(f)]
    x = np.concatenate(o); return x/(np.abs(x).max()+1e-9)
own = lambda n: load(f'{P}/game/audio/{n}.wav')
def band(x, lo, hi): f = np.fft.rfftfreq(len(x), 1/SR)+1e-9; return np.fft.irfft(np.fft.rfft(x)/np.sqrt((1+(lo/f)**6)*(1+(f/hi)**6)), len(x))
norm = lambda x: x/(np.abs(x).max()+1e-9)
def slow(x, k): return np.interp(np.arange(0, len(x)-1, k), np.arange(len(x)), x)
def start(x, k=.25): e = np.abs(x); return x[max(0, int(np.argmax(e > k))-40):]
def fit(x, s): n = int(s*SR); return np.pad(x[:n], (0, max(0, n-len(x))))
def push(x, k): return np.tanh(norm(x)*k)
def cut(x, s, gone=.02): t = T(s); return fit(x, s)*np.clip((s-t)/gone, 0, 1)
def drop(s, a, b, d): t = T(s); f = b+(a-b)*np.exp(-t/.06); return np.sin(2*np.pi*np.cumsum(f)/SR)*np.exp(-t/d)
def hall(x, s, size, seed, hi=2600, wet=.55):
    r = np.random.default_rng(seed); n = int(s*SR); ir = band(r.standard_normal(n), 90, hi)*np.exp(-T(s)[:n]/size); ir[0] = 0; ir /= np.sqrt((ir**2).sum())
    y = fit(x, s); return y+wet*np.fft.irfft(np.fft.rfft(y, 2*n)*np.fft.rfft(ir, 2*n))[:n]
def rough(x, hz, much, seed=0):                         # the shaking, never quite regular
    n = len(x); w = np.interp(np.arange(n), np.arange(0, n+1600, 800), np.random.default_rng(seed).uniform(.86, 1.14, n//800+3)[:len(np.arange(0, n+1600, 800))]); return x*(1-much+much*(.5+.5*np.sin(2*np.pi*np.cumsum(hz*w)/SR)))
def report(name, x):
    m = np.atleast_2d(x).mean(0); q = np.abs(np.fft.rfft(m))**2; f = np.fft.rfftfreq(len(m), 1/SR); k = int(.4*SR); e = np.sqrt(np.convolve(m*m, np.ones(64)/64, 'same')); a = e[:min(len(e), int(.6*SR))]; z = np.fft.rfftfreq(len(a), 1/SR)
    E = np.abs(np.fft.rfft((a-a.mean())*np.hanning(len(a))))*2/len(a)/(a.mean()+1e-9); ro = np.sqrt((E[(z > 30) & (z < 150)]**2).sum()); up = int(np.argmax(e > .7*e[:SR//2].max()))
    print(f'{name:12} {len(m)/SR:5.2f}s  loudest .4s {20*np.log10(max(np.sqrt((m[i:i+k]**2).mean()) for i in range(0, max(1, len(m)-k), k//4))+1e-9):6.1f} dB  under 120 Hz {q[f < 120].sum()/q.sum():.2f}  300 to 4000 Hz {q[(f > 300) & (f < 4000)].sum()/q.sum():.2f}  rough {ro:.2f}  there after {up/SR*1000:.0f} ms')
def save(name, x, peak):
    x = np.atleast_2d(x); x = x/np.abs(x).max()*peak; w = wave.open(f'{P}/game/audio/shock/{name}.wav', 'wb'); w.setnchannels(len(x)); w.setsampwidth(2); w.setframerate(SR)
    w.writeframes((x.T.reshape(-1)*32767).astype('<i2').tobytes()); w.close(); report(name, x)

A, B, C = load(S+'monster-snarl-attack.ogg'), load(S+'monster-snarl-5.ogg'), load(S+'monsters-snarls-3_0.ogg')
cry = lambda x, at, s: start(x[int(at*SR):int((at+s)*SR)], .12*np.abs(x[int(at*SR):int((at+s)*SR)]).max())
shout, big, growl5, wolf = load(S+'Spirit Shout.wav'), load(S+'Beast Growl 2.wav'), load(S+'Beast Growl 5.wav'), load(S+'wolf_monster_6.mp3')
slap, crack, slam, far_blast = load(S+'thwack-03.wav'), load(S+'Deep Break 6.wav'), load(S+'qubodup-DoorClose08.flac'), load(S+'NenadSimic_-_Muffled_Distant_Explosion.wav')
woman, beat = load(S+'screams_0.ogg'), load(S+'heartbeat.mp3_.flac')
boards, door, weight, wood = own('night/boards2'), own('night/drawer_close'), own('night/weight'), own('ambience/kit_wood_break_01')

def hit(s, blows, voices, lo, hz, hold, seed):
    """blows: [sound, speed, gain], real things hitting real things. voices: [sound, speed, gain, late], from big and slow to small and torn."""
    t = T(s); body = push(drop(s, 165, lo, .26), 2.6)
    b = sum(g*fit(start(norm(slow(x, k))), s) for x, k, g in blows); b = push(.7*norm(band(b, 70, 500))+norm(band(b, 500, 7000)), 4.)*np.exp(-t/.20)
    v = sum(g*fit(np.concatenate([np.zeros(int(late*SR)), norm(slow(x, k))]), s) for x, k, g, late in voices)
    v = push(band(v, 190, 5200), 4.5)*np.clip(t/.006, 0, 1)*np.where(t < hold, 1., np.exp(-(t-hold)/.16))
    # The shaking goes over all of it, last, so nothing smooths it out again. The first 30 ms are left whole: that is the blow.
    shake = rough(np.ones(len(t)), hz, .72, seed); shake = np.where(t < .03, 1., shake)
    return np.array([cut(np.tanh((.50*body+.55*b+1.15*hall(np.roll(v, ear*17), s, .14, seed+ear, 3400, .22))*2.3)*shake, s, .25) for ear in (0, 1)])

# Somebody is there. Three of each, so nobody hears the same one twice running (rooms/shock.gd).
save('shade',   hit(1.7, [(slap, .8, 1.), (weight, 1.7, .8), (slam, .9, .5)], [(cry(A, 10.75, 1.), .62, .9, 0.), (cry(A, 8.8, .75), .95, .9, .004), (shout, 1.05, .5, .01)], 36, 74, .62, 1), .97)
save('shade_b', hit(1.7, [(slap, .9, 1.), (boards, 2.1, .8), (crack, .9, .5)], [(cry(B, .35, 1.05), .60, .9, 0.), (cry(A, 3.4, .7), .85, .9, .004), (cry(C, 9.5, 1.4), 1.1, .5, .01)], 34, 83, .66, 11), .97)
save('shade_c', hit(1.7, [(slap, .7, 1.), (weight, 1.4, .9), (crack, 1.1, .5)], [(big, .8, .9, 0.), (cry(A, 16.55, .95), .82, .9, .004), (shout, .9, .6, .008)], 38, 67, .60, 21), .97)
# Something has hold of him.
save('grab',    hit(1.5, [(slap, .6, 1.), (crack, .8, 1.), (own('boots/wood3'), 1.2, .8)], [(cry(A, 14.35, 1.25), .72, .9, 0.), (cry(B, 15.05, 1.5), 1.05, 1., .004)], 40, 58, .56, 5), .97)
save('grab_b',  hit(1.5, [(slap, .7, 1.), (crack, .7, .9), (boards, 1.6, .8)], [(cry(C, 2.9, 2.1), .66, 1., 0.), (cry(A, 12.65, 1.2), .72, .8, .004)], 42, 63, .56, 15), .97)
save('grab_c',  hit(1.5, [(slap, .5, 1.), (wood, 1.4, .8), (crack, .9, .8)], [(wolf, .62, .9, 0.), (cry(B, 2., 1.4), .86, 1., .004)], 38, 71, .56, 25), .97)
# Something falls to, or against it. Mostly the thing itself, and only a little of whoever it was.
save('wall',    hit(1.6, [(slam, .62, 1.), (door, 1.3, 1.), (wood, 1.35, .9)], [(growl5, .7, .5, .03), (cry(B, 4.05, 1.6), .95, .8, .02)], 38, 45, .34, 3), .97)
save('wall_b',  hit(1.6, [(slam, .55, 1.), (own('theatre/slam1'), .7, 1.), (slap, .5, .8)], [(growl5, .6, .4, .03), (cry(A, 10.75, 1.), .9, .8, .02)], 36, 41, .34, 13), .97)
save('wall_c',  hit(1.6, [(own('theatre/slam2'), .6, 1.), (door, 1.0, 1.), (boards, 1.4, .9)], [(big, .9, .8, .03), (cry(A, 12.65, 1.2), .8, .6, .02)], 40, 49, .32, 23), .97)
# The building, for four seconds afterwards, while his ears are shut (rooms/shock.gd plays it under every hit).
for i, k in enumerate((1., .86, 1.12)):
    s = 4.6; x = fit(slow(far_blast, k), s); t = T(s); x = band(x, 24, 420)+.35*band(np.random.default_rng(i).standard_normal(len(t)), 40, 260)*np.exp(-t/1.1)*.3
    save(f'after{i}', np.array([cut(hall(np.roll(x, e*37), s, .9, 50+i*2+e, 500, .8)*np.clip(t/.05, 0, 1), s, 1.6) for e in (0, 1)]), .62)
# His own heart, fast and then slower, dull, from inside. One beat out of the recording, over and over.
one = band(start(beat, .2)[:int(.62*SR)], 25, 210)*np.clip((.62-T(.62))/.1, 0, 1); s = 6.4; h = np.zeros(int(s*SR)); at = .12; gap = .40
while at < 5.6: i = int(at*SR); m = min(len(one), len(h)-i); h[i:i+m] += one[:m]*(1-at/6.6)**1.3; gap *= 1.052; at += gap
save('heart_after', cut(h, s, .5), .8)
# Somebody, a long way off and through walls. The top is gone and the building has it.
for i, (at, n) in enumerate(((.05, 1.), (1.8, .8), (3.4, .85), (5.2, .5))):
    s = 4.2; x = fit(slow(cry(woman, at, n), (.80, .74, .84, .70)[i]), s); x = band(rough(norm(x), 70, .4, i), 260, 1500)
    save(f'far{i}', np.array([cut(.35*x+hall(np.roll(x, e*53), s, .85, 80+i*2+e, 1100, 1.6), s, 1.2) for e in (0, 1)]), .5)
# Something large, close, and in no hurry: for something that has come up behind him.
for i, (x, k) in enumerate(((cry(B, 4.05, 1.6), .50), (cry(B, 6.35, 1.65), .46), (cry(A, 1.65, 1.05), .42), (growl5, .74))):
    s = 2.8; save(f'near{i}', cut(band(hall(norm(slow(x, k)), s, .10, 95+i, 1800, .3), 60, 2400), s, .5), .6)
