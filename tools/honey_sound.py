"""Cuts the sounds of F041 (Mr. Bell's bees) out of CC0 recordings from Freesound. Which recording is which: docs/audio-sources.md.
   python -I tools/honey_sound.py FOLDER        FOLDER/<number>/<number>.ogg"""
import sys,os,wave,av,numpy as np
SR=44100; SRC=sys.argv[1]
OUT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','game','audio','honey'); os.makedirs(OUT,exist_ok=True)
kept={}
def load(n):
    if n not in kept:
        c=av.open(f'{SRC}/{n}/{n}.ogg'); r=av.AudioResampler('flt','mono',SR); kept[n]=np.concatenate([g.to_ndarray()[0] for f in c.decode(audio=0) for g in r.resample(f)])
    return kept[n]
def band(x,lo=0.,hi=0.):
    f=np.fft.rfft(x); w=np.fft.rfftfreq(len(x),1/SR); g=np.ones_like(w)
    if lo: g*=1/(1+(lo/np.maximum(w,1e-3))**6)**.5
    if hi: g*=1/(1+(w/hi)**6)**.5
    return np.fft.irfft(f*g,len(x))
cut=lambda n,a,b:load(n)[int(a*SR):int(b*SR)].copy()
pace=lambda x,k:np.interp(np.arange(0,len(x)-1,k),np.arange(len(x)),x)
def loop(x,over=1.):
    k=int(over*SR); u=np.linspace(0,1,k); y=x[k:].copy(); y[-k:]=y[-k:]*np.sqrt(1-u)+x[:k]*np.sqrt(u); return y
def level(x,to=-20.):
    k=int(.5*SR); c=np.cumsum(np.concatenate([[0],x**2])); i=np.arange(len(x)); a,b=np.maximum(0,i-k//2),np.minimum(len(x),i+k//2); return x*(10**(to/20)/(np.sqrt((c[b]-c[a])/k)+1e-5))**.7
def save(name,x,peak=-3.,fade=(.004,.05)):
    x=x-x.mean(); a,b=int(fade[0]*SR),int(fade[1]*SR)
    if a: x[:a]*=np.linspace(0,1,a)
    if b: x[-b:]*=np.linspace(1,0,b)**1.5
    x=x/max(1e-9,np.abs(x).max())*10**(peak/20)
    with wave.open(os.path.join(OUT,name+'.wav'),'wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x*32767).astype('<i2').tobytes())
    print(name,f'{len(x)/SR:.2f}s',end=' ')
def mix(n,*parts):
    m=np.zeros(int(n*SR))
    for x,at,g in parts: k=int(at*SR); y=x[:len(m)-k]; m[k:k+len(y)]+=g*y/np.abs(y).max()
    return m
save('hives',loop(level(band(cut(546934,4,17),90,6500))),-8.,(0,0))
save('walls',loop(level(band(pace(cut(353199,2,14),.72),45,1500))),-6.,(0,0))
save('swarm',loop(level(np.tanh(band(cut(553728,30,43),120,8000)*2))),-3.,(0,0))
x=level(cut(553728,40,43.2)); save('swarm_up',np.tanh(x*np.linspace(.1,1,len(x))**1.4*6)*np.minimum(1,np.linspace(0,8,len(x))),-1.5,(.05,.9))
save('by0',cut(570986,.15,2.2),-3.,(.12,.6)); save('by1',cut(846433,.2,2.4),-3.,(.10,.5)); save('by2',pace(cut(570986,.25,1.9),1.14),-3.,(.1,.5))
save('jar',mix(.8,(cut(160444,.3,.7),0,.8),(cut(259671,3.3,3.7),.12,.35)),-6.,(.004,.2))
save('coins',mix(.9,(pace(cut(259671,7.3,7.6),2.2),0,1.),(pace(cut(259671,8.0,8.3),2.5),.16,.8),(pace(cut(259671,7.35,7.6),2.7),.29,.6)),-9.,(.002,.25))
save('frame',mix(1.1,(pace(cut(482766,.5,1.2),.8),0,.8),(pace(cut(482766,2.2,2.9),.65),.3,1.)),-5.,(.01,.3))
rng=np.random.default_rng(41)
for i in range(3):
    n=int(.85*SR); u=np.linspace(0,1,n); x=band(rng.normal(0,1,n),500.,3800.)*(np.sin(np.pi*u)**.7)*(1+.7*np.sin(2*np.pi*(31+3*i)*u+3*np.sin(9*u))); save(f'scrape{i}',mix(.95,(x,0,1.),(pace(cut(482766,1+i,1.5+i),1.3),.02,.25)),-9.,(.02,.12))
for i in range(3): save(f'tear{i}',mix(.7,(pace(cut(536777,0,.9),1.7+.2*i),0,.7),(pace(cut(536777,0,.9),2.6),.10,.5),(band(rng.normal(0,1,int(.3*SR)),900,5000)*np.linspace(1,0,int(.3*SR))**2,.02,.4)),-3.,(.002,.2))
print()
