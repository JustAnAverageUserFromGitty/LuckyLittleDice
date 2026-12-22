"""A machine letting go: python tools/descent_sound.py <project>. Writes game/audio/pip/{descent,descent_short}.wav.
A new piece, not one of the shaft's recordings. A motor loses its load and sinks: the note falls in uneven steps, each one caught and
lost again, the teeth under it come further and further apart, and then something heavy is at the bottom. No bright part, nothing that tinkles."""
import sys; P = sys.argv[1]; src = open(P+'/tools/metal_sound.py', encoding='utf8').read(); i = src.index('import sys'); exec(src[i:src.index('for i, m in enumerate')])
rng = np.random.default_rng(31)
def descent(s, catches, top, low):
    n = int((s+2.2)*SR); t = np.arange(n)/SR; u = np.clip(t/s, 0, 1)
    f = top*(low/top)**(u**.82)                                           # the fall itself
    for at, d, g in catches: f *= 1+g*np.exp(-((t-at)/d)**2)*(t < at+d)      # caught for a moment, and lost
    f *= 1+.012*np.interp(t, np.linspace(0, t[-1], 60), rng.standard_normal(60)); ph = 2*np.pi*np.cumsum(f)/SR
    turns = np.clip(1-((t-s)/.5), 0, 1)                                   # it runs until the bottom
    body = np.zeros(n)
    for k in range(1, 22):                                                # every harmonic rings the iron it passes through
        y = f*k; ring = sum(a/(1+((y-c)/(c*.10))**2) for c, a in ((163, 1.), (251, .9), (418, .8), (689, .5), (1130, .25)))
        body += np.sin(k*ph+rng.uniform(0, 6))*(.22+ring)/k**.85
    mesh = 2*np.pi*np.cumsum(f*.19)/SR; body *= .62+.38*np.abs(np.sin(mesh/2))**.6
    x = .85*np.tanh(unit(body)*1.5)*turns*np.clip(t/.35, 0, 1)
    x += .20*unit(band(rng.standard_normal(n), 90, 900)*np.abs(np.sin(mesh/2)))*turns
    at = .5; gap = .16
    while at < s-.2: put(x, clank(rng.uniform(.62, .74), .9, .7), at, .30*rng.uniform(.75, 1.1)); at += gap; gap *= 1.19
    put(x, clank(.46, 2., 1.5), s, .85); put(x, thump(.9, 38, .22, 1.2), s); put(x, thump(.5, 92, .10, .5), s)
    dry = np.tanh(unit(x)*1.25); y = unit(dry+.30*unit(corridor(dry, .9, 900))); y = band(y, 34, 2100)
    return unit(y)*np.clip((t[-1]-t)/1.2, 0, 1)
for name, x in (('descent', descent(7.4, ((1.5, .32, .16), (3.3, .45, .22), (5.2, .5, .25)), 176, 41)), ('descent_short', descent(3.2, ((1.3, .3, .16),), 132, 44))):
    save('pip/'+name, x, .5); e = np.abs(np.fft.rfft(x))**2; q = np.fft.rfftfreq(len(x), 1/SR); r = np.sqrt(np.convolve(x**2*.25, np.ones(SR//10)/(SR//10), 'same'))
    print(name, '%.1f s' % (len(x)/SR), 'under 120 Hz %.0f%%, 120-700 %.0f%%, over 2 kHz %.1f%%' % tuple(100*e[m].sum()/e.sum() for m in (q < 120, (q >= 120) & (q < 700), q > 2000)), 'loudest tenth %.1f dB' % (20*np.log10(r.max())))
