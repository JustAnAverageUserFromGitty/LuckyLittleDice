"""Seats that slam, a lamp that is thrown off, and steel that arrives too fast: python tools/slam_sound.py <project>
Writes game/audio/theatre/slam0-2.wav, game/audio/shock/{needle,lamp_out,shelves}.wav. Made from recordings already in the project."""
import sys, wave, numpy as np
P = sys.argv[1]; SR = 32000; rng = np.random.default_rng(94); T = lambda s: np.arange(int(s*SR))/SR
def load(p):
    w = wave.open(P+'/game/audio/'+p+'.wav'); n = w.getnchannels(); assert w.getsampwidth() == 2, p; x = np.frombuffer(w.readframes(w.getnframes()), '<i2').astype(float).reshape(-1, n).mean(1)
    x = np.interp(np.arange(int(len(x)/w.getframerate()*SR))/SR*w.getframerate(), np.arange(len(x)), x); return x/(np.abs(x).max()+1e-9)
def band(x, lo, hi): f = np.fft.rfftfreq(len(x), 1/SR)+1e-9; return np.fft.irfft(np.fft.rfft(x)/np.sqrt((1+(lo/f)**6)*(1+(f/hi)**6)), len(x))
norm = lambda x: x/(np.abs(x).max()+1e-9); push = lambda x, k: np.tanh(norm(x)*k)
slow = lambda x, k: np.interp(np.arange(0, len(x)-1, k), np.arange(len(x)), x)
start = lambda x: x[max(0, int(np.argmax(np.abs(x) > .25))-60):]
def fit(x, s): n = int(s*SR); return np.pad(x[:n], (0, max(0, n-len(x))))
def room(x, s, size, seed):
    r = np.random.default_rng(seed); n = int(s*SR); ir = band(r.standard_normal(n), 60, 1900)*np.exp(-T(s)[:n]/size); ir /= np.sqrt((ir**2).sum()); return fit(x, s)+.6*np.fft.irfft(np.fft.rfft(fit(x, s), 2*n)*np.fft.rfft(ir, 2*n))[:n]
drop = lambda s, a, b, d: np.sin(2*np.pi*np.cumsum(b+(a-b)*np.exp(-T(s)/.05))/SR)*np.exp(-T(s)/d)
def save(name, x, peak):
    x = np.atleast_2d(x); x = x/np.abs(x).max()*peak; n = int(.03*SR); x[:, -n:] *= np.linspace(1, 0, n); w = wave.open(f'{P}/game/audio/{name}.wav', 'wb'); w.setnchannels(len(x)); w.setsampwidth(2); w.setframerate(SR)
    w.writeframes((x.T.reshape(-1)*32767).astype('<i2').tobytes()); w.close(); q = np.abs(np.fft.rfft(x.mean(0)))**2; f = np.fft.rfftfreq(x.shape[1], 1/SR); print(name, round(x.shape[1]/SR, 2), 's, above 5k %.1f%%' % (100*q[f > 5000].sum()/q.sum()))
boards = [load('night/boards%d' % i) for i in (1, 2, 3)]; door = load('night/drawer_close'); iron = load('boots/iron0'); weight = load('night/weight'); boot = [load('boots/wood%d' % i) for i in range(3)]
# A whole row of sprung seats going back against wood and iron: nine blows within forty milliseconds, then the hall.
for v in range(3):
    s = 1.7; x = np.zeros(int(s*SR))
    for k in range(9): i = int((.002+.038*rng.random()**1.5)*SR); q = fit(start(slow([door, boards[(k+v) % 3], iron, boot[k % 3]][k % 4], rng.uniform(.9, 1.5))), .5)*np.exp(-T(.5)/.09); x[i:i+len(q)] += q*rng.uniform(.5, 1.)
    save(f'theatre/slam{v}', np.tanh(1.25*room(push(band(x, 70, 4200), 3.2)+1.0*drop(s, 120, 46-3*v, .16), s, .34, 40+v)), .95)
# Steel on a rail, let go: a shove of air, one stop, and what the chest feels. Nothing rings on.
s = 1.15; t = T(s); shove = band(rng.standard_normal(len(t)), 300, 2600)*np.exp(-((t-.035)/.022)**2); stop = np.zeros(len(t)); i = int(.055*SR); q = fit(start(slow(iron, 1.15)), s)*np.exp(-t/.10)+.8*fit(start(slow(weight, 1.9)), s)*np.exp(-t/.16); stop[i:] = q[:len(t)-i]
breath = np.zeros(len(t)); g = fit(start(slow(load('shaft/growl2_near'), .7)), s)*np.exp(-t/.4); breath[i:] = g[:len(t)-i]
save('shock/needle', np.array([np.tanh(1.2*room(.8*norm(shove)+1.2*push(band(stop, 60, 4200), 3.)+.9*np.roll(drop(s, 160, 36, .30), i)*(t > .055)+.5*norm(band(np.roll(breath, e*17), 90, 2200)), s, .12, 7+e)) for e in (0, 1)]), .97)
# A big lamp thrown off at the switch: the contact, and the pipe it hangs on.
s = 1.5; t = T(s); save('shock/lamp_out', room(push(band(fit(start(slow(door, .8)), s)*np.exp(-t/.09)+.7*fit(start(slow(iron, .75)), s)*np.exp(-t/.14), 55, 3200), 2.6)+.8*drop(s, 95, 41, .15), s, .42, 3), .92)
# Nine shelves full of boxes that stop at once, an arm's length from his face.
s = 1.7; t = T(s); x = np.zeros(len(t))
for k in range(12): i = int((.001+.05*rng.random()**1.6)*SR); q = fit(start(slow([iron, boards[k % 3], load('archive/stop'), weight][k % 4], rng.uniform(.62, 1.05))), .8)*np.exp(-T(.8)/.17); x[i:i+len(q)] += q*rng.uniform(.6, 1.)
save('shock/shelves', np.array([np.tanh(1.3*room(push(band(np.roll(x, e*23), 45, 4300), 3.6)+1.1*drop(s, 130, 33, .34), s, .30, 90+e)) for e in (0, 1)]), .97)
