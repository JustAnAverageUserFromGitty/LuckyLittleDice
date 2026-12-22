"""Offline game asset cuts. Run in Blender from the project root. See docs/night-assets.md."""
import numpy as np, wave, zipfile, aud
from pathlib import Path
src=Path('.wipe-check')
dest=Path('game/audio/night')
rate=44100
with zipfile.ZipFile(src/'field.zip') as archive:
    for name in ['tap_water','switch_off','switch_on','door_creak_open','turn_page','drawer_close','drawer_open','clang_glass','cant_open','pickup_keys']:
        (src/(name+'.wav')).write_bytes(archive.read(name+'.wav'))

def read(name):
    a=aud.Sound.file(str(src/name)).rechannel(aud.CHANNELS_MONO).resample(rate,True).data().flatten()
    a-=a.mean()
    return a/max(abs(a).max(),1e-8)

def write(name,a):
    with wave.open(str(dest/(name+'.wav')),'wb') as w:
        w.setparams((1,2,rate,0,'NONE',''))
        w.writeframes((np.clip(a,-1.,1.)*32766).astype('<i2').tobytes())
def cut(file,name,start=0,end=None,level=.72,loop=0):
    a=read(file)[round(start*rate):round(end*rate) if end else None].copy()
    a*=level/max(abs(a).max(),1e-8)
    if loop:
        n=round(loop*rate)
        fade=np.linspace(0,1,n)
        a[-n:]=a[-n:]*(1-fade)+a[:n]*fade
        a=a[n:]
    else:
        a[:65]*=np.linspace(0,1,65)
        a[-1820:]*=np.linspace(1,0,1820)
    print(name,round(len(a)/rate,2),round(float(np.sqrt(np.mean(a*a))),3),flush=True)
    write(name,a)

cut('basement.mp3','fridge',1,24,.48,1.45)
cut('timber.mp3','timber',1.93,3.54)
cut('hollow.mp3','reply',1.78,3.51)
cut('hollow.mp3','insistent',4.88,6.77)
cut('panel.mp3','wood_tap')
cut('hinge.wav','weight',.46,3.48)
cut('tap_water.wav','pipes',.16,3.98)
for f in ['switch_off','switch_on','door_creak_open','turn_page','drawer_close','drawer_open','clang_glass','cant_open','pickup_keys','loose','catch']:
    cut(f+'.wav',f)