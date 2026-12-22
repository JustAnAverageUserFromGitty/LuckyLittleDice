"""What a place sounds like when people are in it, and the chase: game/audio/place/*.wav. All synthesised here, no recordings.
The voices have no words. They are stand-ins until real ones are recorded or chosen (docs/voice-recording-list.md)."""
import numpy as np, wave, os
R=32000; rng=np.random.default_rng(47)
OUT=os.path.join(os.path.dirname(__file__),'..','game','audio','place'); os.makedirs(OUT,exist_ok=True)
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


VOW['ae']=[(750,110,1),(1750,160,.6),(2700,250,.3)]; VOW['er']=[(500,90,1),(1400,140,.5),(1800,200,.35)]
def say(f0,path,breath=.08,small=1.):
    """A voice that moves from vowel to vowel: filtered in short overlapping pieces, so the mouth is never still."""
    n=len(f0); jit=1+.007*filt(rng.standard_normal(n),band(4,14,.5))/.03*.03; ph=np.cumsum(f0*jit)/R
    src=2*(ph%1)-1; src=filt(src,lambda f:1/(1+(f/1500)**1.25))+breath*noise(n,band(1200,6000))
    w=int(.032*R); h=w//2; out=np.zeros(n+w); win=np.hanning(w)
    for i in range(0,n,h):
        p=np.clip(i/n,0,.999)*(len(path)-1); a=VOW[path[int(p)]]; b=VOW[path[int(p)+1]] if len(path)>1 else a; q=p%1; q=q*q*(3-2*q)
        g=np.zeros(w); c=src[i:i+w]; g[:len(c)]=c
        f=np.maximum(np.fft.rfftfreq(w,1/R),1.); H=sum((x[2]*(1-q)+y[2]*q)/(1+((f-small*(x[0]*(1-q)+y[0]*q))/(x[1]*1.25))**2) for x,y in zip(a,b))+.012
        out[i:i+w]+=np.fft.irfft(np.fft.rfft(g*win)*H,w)
    return out[:n]
def cat(*p): return np.concatenate(p)
def gap(T): return np.zeros(int(T*R))
def call(T,lo,hi,path,shape,g=1.,b=.08,vib=0.):
    m=int(T*R); u=np.linspace(0,1,m); f=lo+(hi-lo)*shape(u); f=f*(1+vib*np.sin(2*np.pi*(5.5+u)*u*T)); y=say(f,path,b,1.22); return y/np.std(y)*env(m,.03,T*.35)*g
up=lambda u:np.sin(u*np.pi*.75); fall=lambda u:1-u**1.4; arch=lambda u:np.sin(u*np.pi)
def laugh(f,k,g=1.): return cat(*[cat(call(.10,f*(1-.035*j),f*(1.16-.035*j),['er','a'],fall,g*(1-.07*j),.22),gap(rng.uniform(.05,.08))) for j in range(k)])
# children, one at a time: each is played where a child is
shouts=[cat(call(.16,330,420,['e','i'],up),gap(.04),call(.62,400,560,['i','e','i'],arch,1.1,.07,.012)),                      # calling somebody over
 cat(call(.85,620,980,['i','e','a'],arch,1.,.13,.03)),                                                                       # a squeal, going down the slide
 cat(laugh(400,6)),cat(call(.28,420,640,['a','e'],up,1.,.12),laugh(470,5,.8)),
 cat(call(.20,300,350,['o'],fall),gap(.05),call(.20,320,400,['a','i'],up),gap(.05),call(.50,360,470,['a','u'],fall,1.1)),     # not fair
 cat(call(.55,520,900,['a','ae','e'],up,1.,.15,.02),gap(.07),call(.30,640,480,['a'],fall,.8,.2)),                               # chased, and screaming with it
 cat(call(.14,360,390,['u'],fall),gap(.06),call(.14,370,410,['u'],fall),gap(.06),call(.50,390,520,['i','er'],fall)),
 cat(call(1.15,700,1080,['i','i','e'],arch,.9,.18,.035))]
for i,x in enumerate(shouts): save(f'shout{i}',filt(far(cat(x,gap(.7)),.42,.8),band(230,4200,.6)),.5)
# grown-ups, one voice each, half a sentence at a time
def murmur(f0,T,small):
    out=[]; at=0
    while at<T:
        k=rng.integers(3,8); base=f0*rng.uniform(.95,1.12)
        for j in range(k):
            m=int(rng.uniform(.10,.22)*R); u=np.linspace(0,1,m); v=[list(VOW)[rng.integers(7)] for _ in range(2)]
            f=base*(1.10-.22*j/k+.05*np.sin(u*np.pi)*rng.uniform(-1,1.5)); y=say(f,v,.05,small); out.append(y/np.std(y)*env(m,.02,.045)*rng.uniform(.5,1.)); at+=m/R
            if rng.random()<.4: q=int(rng.uniform(.03,.07)*R); out.append(noise(q,band(2200,6500))*env(q,.01,.03)*.10); at+=q/R
        p=rng.uniform(.25,1.3); out.append(gap(p)); at+=p
    return cat(*out)
for name,f0,small in[('talk_m',108,.95),('talk_f',192,1.12),('talk_m2',131,1.),('talk_f2',214,1.16)]: save(name,filt(far(murmur(f0,9.,small),.22),band(110,3600,.6)),.42)
for name,f0,small in[('talk_m3',94,.92),('talk_m4',121,1.03),('talk_f3',176,1.08),('talk_f4',228,1.18)]: save(name,filt(far(murmur(f0,11.,small),.22),band(110,3600,.6)),.42)
for i,(f0,small) in enumerate([(285,1.32),(318,1.38),(262,1.28)]): save(f'kid{i}',filt(far(murmur(f0,9.,small),.22),band(180,4200,.6)),.42)
# what hands do: a broom on slabs, a newspaper turned, a wet sponge on paint, a paper bag, a thumb on glass
for i in range(3):
    n=int(.62*R); u=np.linspace(0,1,n); save(f'broom{i}',noise(n,band(1400,6500,.5))*np.sin(np.pi*u)**1.6*(1+.5*drift(n,14)),.34)
    n=int(.9*R); x=noise(n,band(1100,7000,.5))*env(n,.05,.5)*.4
    for _ in range(26): q=int(rng.uniform(.002,.009)*R); add(x,noise(q,band(1800,9000))*env(q,.0005,.004),rng.uniform(.02,.62),rng.uniform(.4,1.4))
    save(f'page{i}',x,.36)
    n=int(.7*R); u=np.linspace(0,1,n); save(f'sponge{i}',noise(n,band(380,2400,.5))*np.sin(np.pi*u)**1.2*(1+.6*np.sin(2*np.pi*(5+i)*u)),.3)
for i in range(2):
    n=int(.55*R); x=np.zeros(n)
    for _ in range(18): q=int(rng.uniform(.002,.012)*R); add(x,noise(q,band(1200,6000))*env(q,.0005,.006),rng.uniform(.0,.45),rng.uniform(.3,1.))
    save(f'paper{i}',x,.3)
n=int(.05*R); save('tick0',noise(n,band(900,3000))*env(n,.001,.03),.2)
# half a sentence through something that is in the way of the mouth
for i,(f0,small) in enumerate([(104,.95),(118,.98),(186,1.1),(96,.92)]): save(f'mutter{i}',filt(far(np.concatenate([murmur(f0,1.6,small),gap(.4)]),.35),band(110,900,.45)),.5)
# the seesaw: a dry pin in a wooden plank, then the end meets the ground and the plank shivers
for i in range(4):
    T=.75; m=int(T*R); u=np.linspace(0,1,m); r=np.zeros(m); at=.02
    while at<T*.95:   # stick and slip: the plank lets go again and again, faster in the middle
        q=int(.03*R); k=int(at*R); w=np.arange(min(q,m-k))/R
        r[k:k+len(w)]+=np.exp(-w*150)*(np.sin(2*np.pi*(270+40*i)*w)+.7*np.sin(2*np.pi*(612+55*i)*w)+.45*np.sin(2*np.pi*1190*w))*rng.uniform(.5,1); at+=(.010+.018*(1-np.sin(np.pi*at/T)))*rng.uniform(.75,1.3)
    creak=filt(r,band(180,2400,.6))*env(m,.12,.25); creak/=np.std(creak)
    w=np.arange(int(.5*R))/R; knock=np.exp(-w*26)*np.sin(2*np.pi*(74+6*i)*w)*2.6+np.exp(-w*48)*np.sin(2*np.pi*181*w)*1.2+np.exp(-w*90)*noise(len(w),band(200,1600))*.8
    save(f'seesaw{i}',far(cat(creak,knock),.22),.55)
for i in range(2):
    w=np.arange(int(.3*R))/R; save(f'ball{i}',np.exp(-w*30)*np.sin(2*np.pi*(118+14*i)*w*(1+.25*np.exp(-w*40)))+.25*np.exp(-w*140)*noise(len(w),band(500,3000)),.45)
def bark(f,g=1.):
    m=int(.17*R); u=np.linspace(0,1,m); y=say(f*(1+.45*np.sin(u*np.pi*.9)),['a','o'],.35,.9); return y/np.std(y)*env(m,.012,.10)*g
for i,k in enumerate([(0,.32),(0,.27,.58,1.3)]):
    x=np.zeros(int(2.6*R))
    for t0 in k: add(x,bark(rng.uniform(300,350)),t0,rng.uniform(.8,1))
    save(f'dog{i}',filt(far(x,.8,1.2),band(220,2000,.5)),.4)
n=int(9*R); t=np.arange(n)/R; save('car_pass',(noise(n,band(70,420,.6))+.5*noise(n,band(500,2600,.6)))*np.exp(-((t-4.2)/1.35)**2),.4)
# indoors: other people's lives behind walls
for i in range(3):   # a heavy door, two floors away
    T=3.4; n=int(T*R); w=np.arange(n)/R; x=np.exp(-w*13)*np.sin(2*np.pi*(52+5*i)*w)*3+np.exp(-w*30)*noise(n,band(90,700))*1.4
    if i!=1: add(x,np.exp(-w[:R//4]*60)*noise(R//4,band(500,2200)),.16,.5)
    tail=noise(n,band(70,600,.6))*np.exp(-w*1.9)*.03; tail[0]=1; save(f'door{i}',np.fft.irfft(np.fft.rfft(x,2*n)*np.fft.rfft(tail,2*n),2*n)[:n],.6)
for i in range(3):   # hot water arriving in an old pipe
    n=int(2.4*R); x=np.zeros(n); at=.02
    for j in range([4,3,6][i]):
        w=np.arange(int(.35*R))/R; add(x,np.exp(-w*38)*(np.sin(2*np.pi*(196+9*i)*w)+.5*np.sin(2*np.pi*427*w))+.5*np.exp(-w*120)*noise(len(w),band(200,1200)),at,rng.uniform(.4,1)); at+=rng.uniform(.13,.42)
    save(f'pipe{i}',filt(x,band(90,900,.6)),.5)
for i in range(3):   # somebody clears their throat
    a=int(.11*R); b=int(.16*R); x=cat(noise(a,band(300,2600))*env(a,.008,.07)*1.2,gap(.09),noise(b,band(260,1900))*env(b,.01,.11)+.5*call(b/R+.0002,105+40*i,88+40*i,['er'],fall)[:b],gap(.5)); save(f'cough{i}',far(x,.4),.5)
n=11*R; t=np.arange(n)/R; save('gust',noise(n,band(110,620,.5))*np.exp(-((t-5)/2.1)**2)*(1+.25*drift(n,2)),.4)
n=7*R; t=np.arange(n)/R; x=(noise(n,band(60,180))*.5+sum(a*np.sin(2*np.pi*f*t) for f,a in[(49,1.),(98,.6),(147,.3)]))*np.clip(t/.9,0,1)*np.clip((5.6-t)/.35,0,1); w=np.arange(R//2)/R; add(x,np.exp(-w*18)*np.sin(2*np.pi*66*w)*3+np.exp(-w*70)*noise(len(w),band(200,1500)),5.6); save('lift',x,.45)
# the chase. Eight bars; it never comes to rest, and the last bar runs straight into the first
beat=60/152; n=int(round(32*beat*R)); x=np.zeros(n)
def tom(f,d,g):
    w=np.arange(int(.42*R))/R; return g*(np.exp(-w*d)*np.sin(2*np.pi*(f*w+18*(1-np.exp(-w*45))/45))*2.2+np.exp(-w*110)*noise(len(w),band(160,1500))*.55)
def bow(f,T,g):  # a short hard stroke on a low string: bite first, then the note
    m=int(T*R); w=np.arange(m)/R; s=2*((f*w)%1)-1+.6*(2*((f*1.004*w)%1)-1); s=filt(s,lambda q:(1/(1+(q/(900))**1.6))*(1+1.1/(1+((q-240)/50)**2))); return (s/np.std(s)+.35*noise(m,band(900,3800))*np.exp(-w*40))*np.clip(w/.006,0,1)*np.exp(-w*5.2)*g
C=65.41; line=[1,1,2**(1/12),1, 1,2**(3/12),2**(1/12),2**(-1/12)]
for b in range(32):
    for h,g in((0,1.),(.5,.55)): add(x,tom(58 if h==0 else 66,11,g*(1.25 if b%4==0 else .9)),(b+h)*beat)
    if b%4==3: add(x,tom(92,16,.6),(b+.75)*beat)
    for h in range(2):
        k=(b*2+h)%8; up_=2**(1/12) if b//8==2 else 2**(-1/12) if b//8==3 else 1.
        add(x,bow(C*line[k]*up_,beat*.55,.62 if k%4 else .95),(b+h*.5)*beat)
        if b>=16: add(x,bow(C*2*line[k]*up_,beat*.4,.30),(b+h*.5)*beat)
save('chase',x,.62)
n=int(round(16*beat*R)); t=np.arange(n)/R; x=np.zeros(n)   # high strings, too close together, trembling. Louder the nearer he is
for f in(523.2,554.5,587.0,622.9): f=round(f*n/R)*R/n; x+=(2*((f*t)%1)-1)*(.6+.4*np.sin(2*np.pi*round(9.5*n/R)*t*R/n+f))
save('chase_near',filt(x,band(420,2600,.6))*(1+.2*drift(n,2)),.4)
n=int(round(4*beat*R)); x=np.zeros(n)
for b in range(4):
    for d,f,g in((0,46,1.),(.36*beat,54,.65)): w=np.arange(int(.2*R))/R; add(x,np.exp(-w*24)*np.sin(2*np.pi*f*w)*g,b*beat+d)
save('heart',x,.6)
