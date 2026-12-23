"""Cuts the sounds of F013 (the sign over Route 9) out of CC0 recordings from Freesound. Which recording is which: docs/audio-sources.md.
   python -I tools/gantry_sounds.py FOLDER        FOLDER/<number>.ogg, or FOLDER/<number>/<number>.ogg
Nothing here is made up: every sound is a piece of a recording, faded at the ends and set to a level."""
import sys,os,wave,av,numpy as np
SR=44100
SRC=sys.argv[1]
OUT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','game','audio','gantry')
os.makedirs(OUT,exist_ok=True)
kept={}
def load(n):
    if n not in kept:
        p=os.path.join(SRC,f'{n}.ogg'); p=p if os.path.exists(p) else os.path.join(SRC,str(n),f'{n}.ogg'); c=av.open(p); r=av.AudioResampler('flt','mono',SR); out=[]
        for f in c.decode(audio=0):
            for g in r.resample(f): out.append(g.to_ndarray()[0])
        kept[n]=np.concatenate(out)
    return kept[n]
def band(x,lo=0.,hi=0.):
    f=np.fft.rfft(x); w=np.fft.rfftfreq(len(x),1/SR); g=np.ones_like(w)
    if lo: g*=1/(1+(lo/np.maximum(w,1e-3))**6)**.5
    if hi: g*=1/(1+(w/hi)**6)**.5
    return np.fft.irfft(f*g,len(x))
def save(name,x,peak=-3.,fade=(.004,.05)):
    x=x-x.mean(); a,b=int(fade[0]*SR),int(fade[1]*SR)
    if a: x[:a]*=np.linspace(0,1,a)
    if b: x[-b:]*=np.linspace(1,0,b)**1.5
    x=x/max(1e-9,np.abs(x).max())*10**(peak/20)
    with wave.open(os.path.join(OUT,name+'.wav'),'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x*32767).astype('<i2').tobytes())
    print(name,f'{len(x)/SR:.2f}s')
def cut(n,a,b): return load(n)[int(a*SR):int(b*SR)].copy()
def loop(x,over=.6):
    k=int(over*SR); u=np.linspace(0,1,k); y=x[k:].copy(); y[-k:]=y[-k:]*np.sqrt(1-u)+x[:k]*np.sqrt(u); return y
def level(x,to=-20.):                      # even out slow swells, so that a loop does not pump
    k=int(.35*SR); e=np.sqrt(np.convolve(x**2,np.ones(k)/k,'same'))+1e-5; return x*(10**(to/20)/e)**.7
for i,a in enumerate([1.52,1.81,2.39,3.13,3.96,4.82,5.61,7.50]): save(f'rung{i}',cut(767343,a,a+.30),-3.,(.003,.12))
save('click0',cut(457461,.58,.80)); save('click1',cut(457460,.44,.82)); save('click2',cut(399926,.80,1.10)); save('click3',cut(399926,4.44,4.98))
save('open0',cut(457460,.44,.62)); save('open1',cut(399926,.14,.40))
save('slide',loop(level(band(cut(196403,2.7,5.6),180.,7000.)),.5),-6.,(0,0))
for i,a in enumerate([7.30,13.27,22.72,40.95]): save(f'twang{i}',cut(350747,a,a+2.1),-4.,(.003,1.2))
save('wire',loop(level(band(cut(664254,60,76),240.,5200.)),2.),-8.,(0,0))
save('truck0',cut(637160,0,8.55),-3.,(.8,1.6))
x=load(451149); h=SR//2; e=np.sqrt((x[:len(x)//h*h].reshape(-1,h)**2).mean(1)); k=int(np.argmax(np.convolve(e[12:-12],np.ones(3),'same')))+12
save('truck1',cut(451149,k/2-6.,k/2+6.),-3.,(1.6,2.5))
save('horn',cut(451697,.10,2.6),-3.,(.01,.9))
for i,(a,b) in enumerate([(16.7,18.4),(24.9,26.4),(26.4,28.6),(33.5,34.7),(34.6,36.2)]): save(f'creak{i}',cut(172411,a,b),-4.,(.05,.4))
for i,(a,b) in enumerate([(5.3,6.6),(6.7,7.9),(8.9,10.3)]): save(f'screw{i}',band(cut(446495,a,b),200.),-6.,(.03,.2))
save('ballast',loop(level(cut(487075,6,14)),1.),-10.,(0,0))
save('flap',loop(level(band(cut(701647,1.5,12.5),120.),-20.),1.2),-6.,(0,0))
x=load(188193); h=int(.01*SR); e=np.abs(x[:len(x)//h*h]).reshape(-1,h).max(1); done=[]
for k in np.argsort(-e):                   # the three clearest knocks of glass on glass, well apart
    if all(abs(k-j)>400 for j in done): done.append(k); save(f'clink{len(done)-1}',cut(188193,k*.01-.03,k*.01+.32),-6.,(.004,.15))
    if len(done)==3: break
