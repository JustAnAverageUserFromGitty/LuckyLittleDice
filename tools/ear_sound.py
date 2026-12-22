"""What one hears of the man at the door when he is quiet (Scopophobia): python tools/ear_sound.py <project>. Writes game/audio/shock/ear_{sniff,clicks,clicks2,breath,nails}.wav
As close as if there were only a board between his mouth and one's ear. No words. Uses the throat of rage_sound.py."""
import sys, os, re, numpy as np
src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'rage_sound.py'), encoding='utf8').read()
exec(src.split("shout('screech0'")[0].replace("'shock_sound.py'", "'shock_sound.py'")); rng = np.random.default_rng(71)
def save(name, x, peak): put('../shock/ear_'+name, x, peak)
def nose(s, up, hard):      # air drawn in through a wet nose
    t = T(s); x = band(rng.standard_normal(len(t)), 700, 4200)*(.55+.45*np.abs(np.sin(2*np.pi*(31+9*t/s)*t)))
    return mouth(norm(x), [([900, 1300*up, 1700*up, 1500], 260, 1.), ([2600, 2900, 3100, 2800], 420, .5)])*np.sin(np.pi*np.clip(t/s, 0, 1)**.6)**1.5*hard
x = np.zeros(int(2.0*SR))
for a, s, up, g in ((.0, .22, 1., .6), (.34, .20, 1.1, .7), (.62, .95, 1.2, 1.)): y = nose(s, up, 1.); at(x, y/np.abs(y).max(), a, g)
save('sniff', x, .62)
def clicks(s, first, last, low):   # a throat that opens and shuts, slower and slower: single clicks, each with the hollow of the mouth behind it
    x = np.zeros(int((s+.3)*SR)); a = .02
    while a < s:
        u = a/s; n = int(.055*SR); t = np.arange(n)/SR; f = low*(1+.35*np.sin(3*u)+rng.normal(0, .04))
        y = np.sin(2*np.pi*f*t)*np.exp(-t/.011)+.6*np.sin(2*np.pi*f*2.63*t+1)*np.exp(-t/.006)+.35*band(rng.standard_normal(n), 900, 3600)*np.exp(-t/.0025)
        at(x, y, a, (.45+.55*np.sin(np.pi*min(1, u+.15)))*rng.uniform(.75, 1.)); a += 1/np.interp(u, (0, 1), (first, last))*rng.uniform(.88, 1.14)
    return x
save('clicks', clicks(1.0, 27, 9, 520), .74); save('clicks2', clicks(1.5, 19, 4, 390), .78)
s = 2.6; t = T(s); a, b = voice(s, (70, 62, 58, 52), .85, 1.6, 2.2)      # out through the open mouth, with a rattle under it
k = np.sin(np.pi*np.clip(t/s, 0, 1)**.7)**1.3; save('breath', norm(mouth(a[:len(t)], [([420, 520, 500, 420], 150, 1.), ([1100, 1250, 1200, 1000], 260, .6), ([2500, 2600, 2500, 2400], 420, .35)]))*k, .60)
x = np.zeros(int(1.1*SR))                                                 # four nails laid on a board, little finger first
for i, a in enumerate((.02, .19, .35, .50)): at(x, wood(tap, 1.9-.12*i, .10, 700, 4600, .010) if 'wood' in globals() else fit(slow(tap, 1.9-.12*i), .10)*np.exp(-T(.10)/.012), a, .7+.1*i)
save('nails', x, .55)
