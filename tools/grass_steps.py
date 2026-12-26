"""Steps on grass, for every 3D room: soft, no click of a heel. CC0 from Freesound: 331167 (Grass_Footsteps) and 521587 (Hiking Boot Footsteps on Grass).
   python -I tools/grass_steps.py FOLDER        FOLDER/<number>/<number>.ogg"""
import sys,os,wave,av,numpy as np
SR=44100; OUT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','game','audio','steps','grass')
def load(n):
    c=av.open(f'{sys.argv[1]}/{n}/{n}.ogg'); r=av.AudioResampler('flt','mono',SR); return np.concatenate([g.to_ndarray()[0] for f in c.decode(audio=0) for g in r.resample(f)])
def band(x,lo,hi):
    f=np.fft.rfft(x); w=np.fft.rfftfreq(len(x),1/SR); return np.fft.irfft(f/(1+(lo/np.maximum(w,1e-3))**6)**.5/(1+(w/hi)**4)**.5,len(x))
k=0
for n,many,lo in [(331167,5,120.),(521587,5,90.)]:
    x=band(load(n),lo,7500.); h=441; e=np.sqrt(np.convolve(x**2,np.ones(1800)/1800,'same'))[::h]; got=[]
    for i in np.argsort(-e):
        if 20<i<len(e)-50 and all(abs(i-j)>38 for j in got): got.append(i)
        if len(got)==many: break
    for i in sorted(got):
        y=x[i*h-int(.13*SR):i*h+int(.40*SR)].copy(); a,b=int(.05*SR),int(.22*SR); y[:a]*=np.linspace(0,1,a)**2; y[-b:]*=np.linspace(1,0,b)**2
        y=np.tanh(y/np.abs(y).max()*1.6); y*=10**(-27/20)/y.std(); y*=min(1.,.8/np.abs(y).max())      # as loud as the gravel beside it
        with wave.open(f'{OUT}/{k}.wav','wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((y*32767).astype('<i2').tobytes())
        print(k,f'{20*np.log10(y.std()):.0f} dB peak {np.abs(y).max():.2f} at {np.abs(y).argmax()/SR:.2f}'); k+=1
