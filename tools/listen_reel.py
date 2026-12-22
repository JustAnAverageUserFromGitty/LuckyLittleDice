"""One file to judge the 3D sounds on headphones: python tools/listen_reel.py <project>. Writes docs/core/bathophobia/listen.wav and
prints when each sound starts. Every sound is at the level of its own file, so compare character here and balance in the film."""
import sys, wave, numpy as np
P = sys.argv[1]; SR = 32000; parts = []; at = 0.
ROWS = [('Boots, concrete', ['boots/concrete0', 'boots/concrete1']), ('Boots, wood', ['boots/wood0', 'boots/wood1']), ('Boots, grate', ['boots/grate0', 'boots/grate1']), ('Winch teeth', ['shaft/click0', 'shaft/click1', 'shaft/click2']), ('Drum running on', ['shaft/coast']),
    ('Growl, near', ['shaft/growl0_near', 'shaft/growl2_near']), ('Throat clicks, near', ['shaft/click0__near', 'shaft/click1__near']), ('Howl, near then far', ['shaft/howl0_near', 'shaft/howl0_far']), ('Scream, near', ['shaft/shriek0_near', 'shaft/shriek2_near']), ('The last rush', ['shaft/frenzy0']),
    ('The fall: screech', ['shaft/whip', 'shaft/screech1', 'shaft/screech0']), ('Radio', ['shaft/radio0', 'shaft/radio1']), ('The man below', ['shaft/hail0', 'shaft/hail2']), ('Looking down', ['shaft/maw']), ('The dark rising', ['shaft/rise'])]
for name, files in ROWS:
    peak = 0.; first = at
    for f in files:
        w = wave.open(f'{P}/game/audio/{f}.wav'); x = np.frombuffer(w.readframes(w.getnframes()), '<i2').astype(float)/32768; assert w.getframerate() == SR and w.getnchannels() == 1, f
        if f.endswith('maw'): x = x[:8*SR]*np.interp(np.arange(8*SR)/SR, [0, 6, 8], [1, 1, 0])
        if f.startswith('boots/'): x = x*.18           # as quiet against the rest as in the game
        peak = max(peak, np.abs(x).max()); q = np.abs(np.fft.rfft(x))**2; hz = np.fft.rfftfreq(len(x), 1/SR); harsh = q[(hz > 2000) & (hz < 5000)].sum()/q.sum(); low = q[hz < 60].sum()/q.sum(); x = np.append(x, np.zeros(int(.5*SR))); parts.append(x); at += len(x)/SR
    parts.append(np.zeros(SR)); at += 1.; print('| %d:%02d | %s | %.1f dB | %d%% | %d%% |' % (first//60, first % 60, name, 20*np.log10(peak), 100*low, 100*harsh))
x = np.concatenate(parts); w = wave.open(P+'/docs/core/bathophobia/listen.wav', 'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x*32767).astype('<i2').tobytes()); w.close()
