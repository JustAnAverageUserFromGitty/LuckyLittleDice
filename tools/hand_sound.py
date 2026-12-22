"""What gives way in a hand: python tools/hand_sound.py <project>. Writes game/audio/hands/{can0-1,paper0-1,box0-2,swing}.wav.
A tin can buckles twice (hand_acts.gd, GIVES), dull and close, never bright. Paper crackles. Something slides about in a carton.
All of it is made here."""
import os, sys, wave, numpy as np
P = sys.argv[1]; SR = 44100; rng = np.random.default_rng(22); os.makedirs(P+'/game/audio/hands', exist_ok=True)
T = lambda s: np.arange(int(s*SR))/SR
def band(x, lo, hi): f = np.fft.rfftfreq(len(x), 1/SR)+1e-9; return np.fft.irfft(np.fft.rfft(x)/np.sqrt((1+(lo/f)**6)*(1+(f/hi)**6)), len(x))
def save(n, x, peak):
    x = np.tanh(x/np.max(np.abs(x))*1.4); x = x/np.max(np.abs(x))*peak; k = int(.004*SR); x[:k] *= np.linspace(0, 1, k); k = int(.03*SR); x[-k:] *= np.linspace(1, 0, k)
    w = wave.open(P+f'/game/audio/hands/{n}.wav', 'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x*32767).astype('<i2').tobytes()); w.close(); print(n, round(len(x)/SR, 2))
def put(x, y, at, g=1.): i = int(at*SR); n = min(len(y), len(x)-i); x[i:i+n] += g*y[:n]
def buckle(m):                                                      # sheet that snaps through: a blow, a few short dull tones, and crackle after it
    s = .22; t = T(s); x = 1.6*band(rng.standard_normal(len(t)), 160, 2300)*np.exp(-t/.007)
    for f, d, a in ((210, .030, 1.), (385, .024, .8), (640, .017, .6), (1010, .011, .4), (1530, .007, .22)): x += a*np.sin(2*np.pi*f*m*t*(1-.10*np.exp(-t/.02)))*np.exp(-t/d)
    return x
def crackle(s, n, lo, hi, d):
    x = np.zeros(int(s*SR))
    for _ in range(n): k = rng.uniform(.004, .013); put(x, band(rng.standard_normal(int(k*4*SR)), lo, hi)*np.exp(-T(k*4)[:int(k*4*SR)]/k*1.6), rng.beta(1.2, 2.4)*(s-.06), rng.lognormal(-.9, .7))
    return x*np.exp(-T(s)/d)
for i, m in enumerate((1., .86)):                                   # starts where the first one gives
    x = np.zeros(int(.95*SR)); put(x, buckle(m), .004, 1.); put(x, crackle(.24, 26, 350, 2600, .14), .02, .75); put(x, crackle(.30, 10, 250, 1700, .3), .09, .22)
    put(x, buckle(m*.82), .344, .85); put(x, buckle(m*1.12), .392, .45); put(x, crackle(.40, 38, 300, 2400, .18), .35, .75); save(f'can{i}', x, .8)
for i in (0, 1):
    x = np.zeros(int(1.0*SR)); put(x, crackle(.36, 80, 700, 4200, .3), 0, 1.); put(x, crackle(.60, 120, 600, 3800, .28), .30, .9); save(f'paper{i}', x, .6)
for i in (0, 1, 2):                                                 # a dull thing meets the cardboard end
    t = T(.20); x = .7*band(rng.standard_normal(len(t)), 90, 900)*np.exp(-t/.016)
    for f, d, a in ((104+9*i, .05, 1.), (188-8*i, .032, .6), (307, .018, .3)): x += a*np.sin(2*np.pi*f*t)*np.exp(-t/d)
    y = np.zeros(int(.27*SR)); put(y, band(rng.standard_normal(int(.09*SR)), 260, 1800)*np.sin(np.pi*T(.09)/.09)**2, 0, .22); put(y, x, .06); save(f'box{i}', y, .7)
t = T(.34); save('swing', band(rng.standard_normal(len(t)), 140, 900)*np.exp(-((t-.21)/.055)**2)+.2*band(rng.standard_normal(len(t)), 100, 500)*np.exp(-((t-.12)/.07)**2), .5)
