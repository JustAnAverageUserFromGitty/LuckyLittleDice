# Blender background mode. Inputs are listed in docs/night-assets.md.
import aud,numpy as np,wave
from pathlib import Path
def cut(name,source,start=0,end=99):
    a=aud.Sound.file(str(Path('.wipe-check')/source)).rechannel(aud.CHANNELS_MONO).resample(44100,True).data().flatten()
    a=a[round(start*44100):round(end*44100)].copy()
    a-=a.mean()
    a*=.73/np.abs(a).max()
    a[:330]*=np.linspace(0,1,330)
    a[-1400:]*=np.linspace(1,0,1400)
    with wave.open('game/audio/night/'+name+'.wav','wb') as w:
        w.setparams((1,2,44100,0,'NONE',''))
        w.writeframes((a*32767).astype('<i2').tobytes())
cut('sit','chair.mp3',.46,2.32)
cut('stand','chair.mp3',4.93,6.63)
cut('lean','chair.mp3',2.88,4.07)
cut('swallow','qubodup-bottle-and-drink-sounds/swallow-02.flac')
cut('sloshing','qubodup-bottle-and-drink-sounds/bottle-shake-01.flac')
for n in [1,2,3]:cut('boards'+str(n),'floor_creak'+str(n)+'.wav')
