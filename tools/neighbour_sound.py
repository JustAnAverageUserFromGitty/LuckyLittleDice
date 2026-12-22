"""Scopophobia's sounds, all synthesised here (no recordings): game/audio/scopo/*.wav
Children, talk, breathing and panting are stand-ins until docs/voice-recording-list.md is recorded.
Loops are built on a circle, so they have no seam."""
import numpy as np, wave, os
R=32000; rng=np.random.default_rng(11)
OUT=os.path.join(os.path.dirname(__file__),'..','game','audio','scopo'); os.makedirs(OUT,exist_ok=True)
def noise(n,shape):
    f=np.fft.rfftfreq(n,1/R); s=np.fft.rfft(rng.standard_normal(n))*shape(np.maximum(f,1.))
    x=np.fft.irfft(s,n); return x/np.std(x)
def band(lo,hi,s=.35): return lambda f:np.exp(-.5*(np.maximum(np.log2(lo/f),0)/s)**2-.5*(np.maximum(np.log2(f/hi),0)/s)**2)
def drift(n,rate):  # slow wander, seamless: a few whole turns round the loop
    t=np.arange(n)/n; K=max(2,int(rate*n/R)); x=sum(rng.standard_normal()*np.sin(2*np.pi*(k*t+rng.random())) for k in range(1,K+1)); return x/np.std(x)
def filt(x,shape): n=len(x); return np.fft.irfft(np.fft.rfft(x)*shape(np.maximum(np.fft.rfftfreq(n,1/R),1.)),n)
def add(x,y,at,g=1.):  # onto the circle
    i=(int(at*R)+np.arange(len(y)))%len(x); np.add.at(x,i,y*g)
def save(name,x,peak):
    x=x-np.mean(x); x=x/np.max(np.abs(x))*peak
    with wave.open(os.path.join(OUT,name+'.wav'),'wb') as w:
        w.setparams((1,2,R,0,'NONE','')); w.writeframes((x*32767).astype('<i2').tobytes())
    print(f'{name:10s} {len(x)/R:5.1f}s peak {peak:.2f} rms {20*np.log10(np.std(x)):.1f} dB')
def env(n,a,d):
    t=np.arange(n)/R; T=n/R; return np.clip(t/a,0,1)**1.3*np.clip((T-t)/d,0,1)**1.6
def glide(f): return np.sin(2*np.pi*np.cumsum(f)/R)
def voiced(f0,forms,breath=.06):
    n=len(f0); ph=np.cumsum(f0)/R; x=2*(ph%1)-1; x=filt(x,lambda f:1/(1+(f/900)**1.1))+breath*noise(n,band(900,5000))
    return filt(x,lambda f:sum(g/(1+((f-c)/w)**2) for c,w,g in forms)+.01)
VOW={'a':[(850,110,1),(1350,140,.6),(2900,250,.25)],'e':[(560,90,1),(2000,170,.5),(2800,260,.3)],'i':[(350,70,1),(2500,200,.45),(3300,300,.3)],'o':[(520,90,1),(950,120,.6),(2700,250,.15)],'u':[(380,80,1),(850,120,.4),(2500,250,.1)]}
def far(x,wet=.5,T=.9):  # open air: a soft slap back from the houses
    n=int(T*R); h=noise(n,band(200,3000))*np.exp(-np.arange(n)/R*7.5)*.05; h[0]=1
    N=len(x); y=np.fft.irfft(np.fft.rfft(x)*np.fft.rfft(np.pad(h,(0,max(0,N-n)))[:N]),N); return x*(1-wet)+y*wet

n=14*R; x=np.zeros(n)
for k in range(15):   # a few birds, each with one song of its own, far apart
    at=rng.uniform(0,14); base=rng.uniform(2300,4300); kind=rng.integers(3); g=rng.uniform(.25,1.)
    for j in range(rng.integers(2,6)):
        m=int(rng.uniform(.06,.17)*R); u=np.linspace(0,1,m)
        f=base*(1+[.18*np.sin(u*np.pi),.28*(1-u),.05*np.sin(u*40)][kind]); add(x,glide(f)*env(m,.012,.05)*(1+.3*glide(f*2.01)),at+j*[.21,.15,.26][kind],g)
save('birds',far(x,.55),.32)
n=12*R; g=np.clip(1+.55*drift(n,.35),.15,None)
save('leaves',noise(n,band(500,5200,.8))*g+.5*noise(n,band(90,320,.6))*np.roll(g,R//2),.30)
n=16*R; x=np.zeros(n)
for k in range(26):
    at=rng.uniform(0,16); f=rng.uniform(290,430); g=rng.uniform(.2,1)
    if rng.random()<.35:   # laughing
        for j in range(rng.integers(3,7)):
            m=int(.13*R); u=np.linspace(0,1,m); add(x,voiced(f*(1.25-.05*j)*(1-.12*u),VOW['e' if j%2 else 'a'],.2)*env(m,.015,.07),at+j*.19,g*.8)
    else:                  # calling
        for j in range(rng.integers(1,4)):
            m=int(rng.uniform(.16,.42)*R); u=np.linspace(0,1,m); w=rng.uniform(.05,.3)
            add(x,voiced(f*(1+w*np.sin(u*np.pi)-.12*u)*(1+.012*np.sin(u*m/R*36)),VOW['aeiou'[rng.integers(5)]])*env(m,.03,.1),at+j*.33,g)
save('children',filt(far(x,.72,1.3),band(260,2900,.6)),.34)
n=12*R; x=np.zeros(n); at=.2
while at<11.2:
    who=int(at/2.9)%2; f0=[112,186][who]*rng.uniform(.9,1.14); m=int(rng.uniform(.11,.26)*R); u=np.linspace(0,1,m)
    add(x,voiced(f0*(1.05-.1*u),VOW['aeiou'[rng.integers(5)]],.04)*env(m,.025,.06),at,rng.uniform(.5,1)*[1,.8][who])
    if rng.random()<.4: add(x,noise(int(.05*R),band(2500,6000))*env(int(.05*R),.01,.03),at-.05,.035)
    at+=m/R*rng.uniform(.85,1.05)+(.5 if rng.random()<.12 else 0)
save('talk',filt(far(x,.3),band(120,2600,.6)),.34)
n=8*R; t=np.arange(n)/R; f=np.round(47*8)/8; w=.004*drift(n,1.2); ph=f*t+np.cumsum(w)/R*f*0+w
p=((ph%1)<.22)*np.exp(-(ph%1)*9); x=filt(p-np.mean(p),band(70,1500,.9))
save('mower',x/np.std(x)+.5*noise(n,band(300,2600,.6))*(1+.4*np.sin(2*np.pi*f*t)),.38)
n=8*R; save('hose',noise(n,band(1500,7500,.6))*(1+.13*drift(n,5))+.35*noise(n,band(350,1100))*np.clip(1+.6*drift(n,7),.1,None),.24)
n=int(2.6*2*R); x=np.zeros(n)   # an iron swing: two dry squeals to a swing
for j in range(4):
    m=int(.42*R); u=np.linspace(0,1,m); f=[610,545][j%2]*(1+.07*np.sin(u*np.pi)); r=.5+.5*np.sign(np.sin(2*np.pi*np.cumsum(np.full(m,[52,44][j%2]*1.))/R))
    y=sum(a*glide(f*q) for q,a in[(1,1),(1.51,.6),(2.34,.5),(3.7,.2)])*(.35+.65*filt(r,lambda f:1/(1+(f/900)**2)))
    add(x,(y+.6*noise(m,band(500,2600)))*env(m,.09,.2),j*1.3+.2,[1,.7][j%2])
save('swing',far(x,.3),.24)
n=6*R; x=.25*noise(n,band(180,900,.6))   # freewheel and tyre
for k in range(6*19):
    m=int(.012*R); add(x,noise(m,band(1300,3600))*np.exp(-np.arange(m)/R*420),k/19,.55)
save('wheel',x,.17)
n=6*R; x=.35*noise(n,band(1800,7000,.6))
for k in range(6*5):
    m=int(.07*R); add(x,noise(m,band(900,5200))*env(m,.006,.05),k/5,1.1)
save('sprinkler',x,.22)
n=20*R; t=np.arange(n)/R; x=.3*noise(n,band(50,240,.6))
for at,g in[(5,1.),(13.5,.6)]: x+=noise(n,band(110,900,.7))*np.exp(-((t-at)/1.7)**2)*g*1.4
save('cars',x,.26)
def puff(T,inn,g=1.):
    m=int(T*R); y=noise(m,(lambda f:band(900,3400,.5)(f)*(1+2/(1+((f-1700)/300)**2))) if inn else (lambda f:band(350,2000,.6)(f)*(1+2.4/(1+((f-700)/170)**2))))
    return y*env(m,T*.35,T*.55)*g
n=int(4*.86*R); x=np.zeros(n)
for j in range(4): add(x,puff(.33,True,.8),j*.86,rng.uniform(.85,1.1)); add(x,puff(.42,False),j*.86+.39,rng.uniform(.85,1.1))
save('breath',x,.40)
save('gasp',np.concatenate([puff(.42,True,1.2),np.zeros(int(.3*R)),puff(.6,False,.35)]),.5)
for i in(0,1):
    x=np.zeros(int(1.9*R))
    for j in range(2): add(x,puff(.36,True,.7),j*.95+.02,1); add(x,puff(.5,False),j*.95+.42,[1,.85][i])
    save(f'pant{i}',x,.42)
n=16*R; t=np.arange(n)/R; x=np.zeros(n)   # low C and, late, the half-step under it
for f,a in[(65.4375,1.),(65.5625,.7),(98.125,.25)]:
    v=.0035*np.sin(2*np.pi*4.875*t+a*4)/(4.875*2*np.pi)*f*2*np.pi/6; s=2*((f*t+v)%1)-1; x+=a*s
sw=.5+.5*np.sin(2*np.pi*t/16-np.pi/2); s=2*((61.75*t)%1)-1; x+=.55*sw**2*s
x=filt(x,lambda f:(1/(1+(f/420)**1.7))*(1+1.2/(1+((f-230)/45)**2)+.8/(1+((f-460)/70)**2)))
x=x/np.std(x)*(1+.12*drift(n,.8))+.08*noise(n,band(400,2600))
save('cello',x,.42)
