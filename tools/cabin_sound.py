"""Cuts the sounds of F083 (the aeroplane) out of CC0 recordings from Freesound. Which recording is which: docs/audio-sources.md.
   python -I tools/cabin_sound.py FOLDER        FOLDER/<number>/<number>.ogg"""
import sys,os,wave,av,numpy as np
SR=44100
SRC=sys.argv[1]
OUT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','game','audio','cabin')
os.makedirs(OUT,exist_ok=True)
kept={}
def load(n):
    if n not in kept:
        p=os.path.join(SRC,f'{n}.ogg'); p=p if os.path.exists(p) else os.path.join(SRC,str(n),f'{n}.ogg')
        c=av.open(p); r=av.AudioResampler('flt','mono',SR); out=[]
        for f in c.decode(audio=0):
            for g in r.resample(f): out.append(g.to_ndarray()[0])
        kept[n]=np.concatenate(out)
    return kept[n]
def band(x,lo=0.,hi=0.):
    f=np.fft.rfft(x); w=np.fft.rfftfreq(len(x),1/SR); g=np.ones_like(w)
    if lo: g*=1/(1+(lo/np.maximum(w,1e-3))**6)**.5
    if hi: g*=1/(1+(w/hi)**6)**.5
    return np.fft.irfft(f*g,len(x))
def cut(n,a,b): return load(n)[int(a*SR):int(b*SR)].copy()
def pace(x,k): return np.interp(np.arange(0,len(x)-1,k),np.arange(len(x)),x)          # k<1: slower and deeper
def loop(x,over=.6):
    k=int(over*SR); u=np.linspace(0,1,k); y=x[k:].copy(); y[-k:]=y[-k:]*np.sqrt(1-u)+x[:k]*np.sqrt(u); return y
def level(x,to=-20.):
    k=int(.35*SR); c=np.cumsum(np.concatenate([[0],x**2])); i=np.arange(len(x)); a,b=np.maximum(0,i-k//2),np.minimum(len(x),i+k//2); e=np.sqrt((c[b]-c[a])/k)+1e-5; return x*(10**(to/20)/e)**.7
def save(name,x,peak=-3.,fade=(.004,.05),to='cabin'):
    x=x-x.mean(); a,b=int(fade[0]*SR),int(fade[1]*SR)
    if a: x[:a]*=np.linspace(0,1,a)
    if b: x[-b:]*=np.linspace(1,0,b)**1.5
    x=x/max(1e-9,np.abs(x).max())*10**(peak/20)
    with wave.open(os.path.join(OUT,'..',to,name+'.wav'),'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x*32767).astype('<i2').tobytes())
    print(name,f'{len(x)/SR:.2f}s',end=' ')
def hits(n,many,apart,lo=0.,step=.01):     # the clearest knocks in a recording, well apart from each other
    x=band(load(n),lo) if lo else load(n); h=int(step*SR); e=np.abs(x[:len(x)//h*h]).reshape(-1,h).max(1); out=[]
    for k in np.argsort(-e):
        if all(abs(k-j)*step>apart for j in out): out.append(k)
        if len(out)==many: break
    return sorted(k*step for k in out)
rng=np.random.default_rng(83)
def put(mix,y,at,g=1.):
    k=int(at*SR); y=y[:max(0,len(mix)-k)]; mix[k:k+len(y)]+=g*y/max(1e-9,np.abs(y).max())
def out(x,k): x=x.copy(); n=int(k*SR); x[-n:]*=np.linspace(1,0,n)**2; return x
click=lambda:cut(482766,(a:=rng.uniform(.3,5.8)),a+.10)
save('hum',loop(band(cut(341591,100.,116.),38.,7000.),1.5),-9.,(0,0))
save('wind',loop(level(band(cut(249439,60.,73.),170.,7500.)),1.5),-9.,(0,0))
save('rattle',loop(level(band(cut(482766,.5,6.2),250.),-22.),.6),-9.,(0,0))
save('roll',loop(level(np.tanh(cut(216605,2.,19.)),-17.),1.),-3.,(0,0))
save('pour',loop(level(cut(658711,1.,6.1),-22.),.7),-9.,(0,0))
x=loop(level(band(cut(249439,60.,68.),90.,9000.),-20.),1.); x/=np.abs(x).max(); y=np.zeros(len(x))
for a in np.arange(0,len(x)/SR-.8,.11): put(y,band(pace(cut(536777,0.,.8),rng.uniform(.8,1.7)),500.),a+rng.uniform(0,.06),rng.uniform(.1,.55))
save('trees',x*.7+y*.6,-3.,(0,0))
save('ding',cut(331680,0.,1.5),-6.,(.001,.5))
save('click0',cut(384406,1.80,2.25),-5.,(.004,.12)); save('click1',cut(384406,5.10,5.62),-4.,(.004,.12))
save('latch',pace(cut(384406,5.80,6.05),.8),-6.,(.004,.08))
save('blind',np.concatenate([level(band(cut(216605,24.6,25.25),700.,5000.),-22.),pace(cut(384406,1.86,2.1),.9)*.35]),-7.,(.05,.08))
for i,(p,q) in enumerate([(.62,6.0),(.74,10.3),(.55,15.8)]):
    m=np.zeros(int(1.9*SR)); put(m,pace(cut(315916,.25,1.7),p),0.); put(m,cut(536777,0,.9),.01,.6); put(m,out(cut(259671,q-.1,q+1.5),.6),.02,.6); put(m,out(cut(216605,3.+i,4.2+i),.8),.03,.5)
    save(f'crash{i}',np.tanh(m*1.4),-1.5,(.002,.4))
m=np.zeros(int(1.6*SR)); put(m,out(cut(259671,9.6,11.1),.5),0.,.8)
for k in range(9): put(m,click(),.02+.09*k*rng.uniform(.6,1.2),.5)
save('rattle_hit',m,-4.,(.002,.4))
for i,p in enumerate([.42,.37,.46]):
    m=np.zeros(int(2.0*SR)); put(m,band(pace(cut(315916,.25,1.5),p),0.,1400.),0.); put(m,out(band(cut(196619,5.+i*3,6.8+i*3),30.,320.),1.4),0.,.9)
    save(f'bang{i}',np.tanh(m*1.8),-1.5,(.002,.7))
def spin(a,b,secs,k):
    v=a+(b-a)*np.linspace(0,1,int(secs*SR))**k; at=np.cumsum(v); x=band(load(341591)[120*SR:140*SR],90.,5200.); return np.interp(at,np.arange(len(x)),x)
w=lambda a,b,secs,k:np.sin(2*np.pi*np.cumsum(a+(b-a)*np.linspace(0,1,int(secs*SR))**k)/SR)+.4*np.sin(4*np.pi*np.cumsum(a+(b-a)*np.linspace(0,1,int(secs*SR))**k)/SR)
x=spin(1.1,.22,5.,.6); x/=np.abs(x).max(); save('spool',(x+.13*w(720.,90.,5.,.55))*np.linspace(1,0,len(x))**1.2,-3.,(.05,.4))
x=spin(.3,1.,4.,1.4); x/=np.abs(x).max(); save('spool_up',(x+.10*w(120.,690.,4.,1.3))*np.sin(np.pi*np.linspace(.03,1,len(x)))**.6,-3.,(.3,1.2))
m=np.zeros(int(1.7*SR))
for k in range(60): put(m,pace(click(),rng.uniform(.8,1.6)),abs(rng.normal(.25,.17)),rng.uniform(.3,1.))
save('masks',m,-3.,(.002,.4))
save('groan',pace(cut(878048,.3,4.4),.62),-2.,(.02,1.))
m=np.zeros(int(6.8*SR)); put(m,out(cut(484513,.4,7.),3.),0.,.8); put(m,out(cut(462362,.0,4.4),2.),.6,.45); save('clap',m,-6.,(.2,1.6))
# the end: the ground, then everything between it and him, and the metal
for i,(p,q,n) in enumerate([(.36,1.0,''),(.32,2.4,'_b'),(.40,.6,'_c')]):
    m=np.zeros(int(3.0*SR)); put(m,pace(cut(315916,.25,1.7),p),0.,1.); put(m,out(band(cut(196619,8.+i*4,10.6+i*4),25.,900.),2.2),0.,.9); put(m,out(pace(cut(878048,q,q+3.),1.5),.9),.05,.75)
    for k in range(16): put(m,pace(cut(536777,0,.9),rng.uniform(.45,1.2)),.02+.05*k,rng.uniform(.3,.8)*(1-k/20))
    put(m,out(cut(259671,10.2,11.6),.6),.12,.5); save('cabin'+n,np.tanh(m*2.2),-.6,(.001,.8),'shock')
save('cabin_ding',band(pace(cut(331680,0.,1.5),.88),0.,1500.),-6.,(.001,.6),'shock')
print()
