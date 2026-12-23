"""Pip says "Yeet!" like an old game console would: python tools/yeet_sound.py <project>  ->  game/audio/wipe/yeet.wav. Made here, nothing recorded.
A square wave for the voice, two moving filters for the mouth (y to ee), a stop, and a burst of console noise for the t. Then 11 kHz and 5 bits."""
import sys, wave, numpy as np
P = sys.argv[1]; SR = 44100; LOW = 11025
S = .62; t = np.arange(int(S*SR))/SR; E = .40                                 # the voice stops at E
f0 = np.interp(t, [0, .06, .17, .30, E], [300, 370, 640, 590, 470])*(1+.012*np.sin(2*np.pi*13*t)*(t > .16))
f0 = np.interp(np.floor(t*60)/60, t, f0)                                       # the pitch moves in steps, sixty a second
ph = np.cumsum(f0)/SR % 1; duty = np.where(t < .09, .5, .25); src = np.where(ph < duty, 1., -1.)-(2*duty-1)
def mouth(x, f, bw):                                                           # one resonance that can move
    y = np.zeros(len(x)); a = b = 0.
    r = np.exp(-np.pi*bw/SR); c = 2*r*np.cos(2*np.pi*f/SR); g = (1-r)*np.sqrt(1-2*r*np.cos(4*np.pi*f/SR)+r*r)
    for i in range(len(x)): v = g[i]*x[i]+c[i]*a-r*r*b; b = a; a = v; y[i] = v
    return y
k = lambda *v: np.interp(t, [0, .05, .14, E], v)
v = 1.*mouth(src, k(270, 280, 360, 330), 90)*np.interp(t,[0,.12],[.9,.62])+3.2*mouth(src, k(1500, 2000, 2650, 2700), 160)+2.2*mouth(src, k(2500, 2900, 3400, 3400), 220)+.05*src
v *= np.interp(t, [0, .03, .12, .30, E-.02, E, S], [0, .35, 1, 1, .8, 0, 0])
rng = np.random.default_rng(8); at = E+.055; u = t-at; steps = np.repeat(rng.choice([-1., 1.], len(t)//4+1), 4)[:len(t)]   # one-bit noise, as those chips had
x = v/np.abs(v).max()+.62*steps*np.where((u > 0) & (u < .085), np.exp(-np.maximum(u, 0)/.022), 0)
n = int(S*LOW); i = (np.arange(n)*SR/LOW).astype(int); x = x[i]/np.abs(x).max(); x = np.round(x*15)/15*.72
w = wave.open(P+'/game/audio/wipe/yeet.wav', 'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(LOW*2); w.writeframes((np.repeat(x, 2)*32767).astype('<i2').tobytes()); w.close()
for a, b in [(0, .05), (.15, .35), (E, E+.05), (at, at+.05)]:
    q = x[int(a*LOW):int(b*LOW)]; F = np.abs(np.fft.rfft(q*np.hanning(len(q)), 4096))**2; f = np.fft.rfftfreq(4096, 1/LOW); hi = f > 1200; print('%.2f-%.2f rms %.1f dB  strongest above 1200 Hz: %d' % (a, b, 20*np.log10(q.std()+1e-6), f[hi][F[hi].argmax()]))
