"""Cuts the user's own recordings (22 Dec 2026, Fifine microphone, in game/audio/voice/raw, never in Git) into the game's sounds.
python -I tools/real_takes.py RAW_FOLDER [GAME_AUDIO_FOLDER]      about 20 seconds. Where each one plays: docs/core/Claude-real-recordings.md
Every take: rumble out, the room's own hiss lowered (never to nothing, that sounds like water), short fades, one level."""
import sys,os,wave,numpy as np,av
RAW=sys.argv[1]; HERE=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); OUT=sys.argv[2] if len(sys.argv)>2 else HERE+'/game/audio'
R=48000; g=np.random.default_rng(22); kept={}
def take(name):
    if name not in kept:
        c=av.open(f'{RAW}/{name}.m4a'); rs=av.AudioResampler('flt','mono',R)
        x=np.concatenate([r.to_ndarray().ravel() for f in c.decode(audio=0) for r in rs.resample(f)]).astype(np.float64); kept[name]=x
    return kept[name]
def band(x,lo=0,hi=1e9,soft=.25):
    n=len(x); X=np.fft.rfft(x,2*n); q=np.fft.rfftfreq(2*n,1/R)+1e-9; m=np.ones(len(q))
    if lo:m/=np.sqrt(1+(lo/q)**6)
    if hi<R/2:m/=np.sqrt(1+(q/hi)**6)
    return np.fft.irfft(X*m,2*n)[:n]
def quiet(name,much=14.,quant=8,lo=70):
    """The whole take with its hiss lowered by at most `much` dB: a spectral gate, smooth in time and pitch."""
    key=(name,much,quant,lo)
    if key in kept:return kept[key]
    x=band(take(name),lo); N=2048;H=512; w=np.sqrt(np.hanning(N+1)[:N]); p=np.concatenate([np.zeros(N),x,np.zeros(N)]); k=(len(p)-N)//H+1
    F=np.fft.rfft(np.stack([p[i*H:i*H+N]*w for i in range(k)])); A=np.abs(F); e=(A**2).sum(1); live=e>1e-9
    hush=A[live][np.argsort(e[live])[:max(12,int(live.sum()*quant/100))]].mean(0)
    s=np.clip((A/(hush*2.2+1e-12)-1)/2.2,0,1)
    s=np.stack([np.convolve(r,np.ones(5)/5,'same') for r in s])
    for i in range(1,len(s)):s[i]=np.maximum(s[i],s[i-1]*.72)              # what rings on may ring on
    s[:-2]=np.maximum(s[:-2],s[2:]*.7)
    G=10**(-much/20*(1-s)); Y=np.fft.irfft(F*G,N)*w; y=np.zeros(len(p))
    for i in range(k):y[i*H:i*H+N]+=Y[i]
    y=y[N:N+len(x)]/2.; kept[key]=y
    return y
def cut(x,a,b,fi=.004,fo=.03):
    y=x[int(a*R):int(b*R)].copy(); i=int(fi*R);o=int(fo*R)
    y[:i]*=np.sin(np.linspace(0,np.pi/2,i))**2; y[-o:]*=np.cos(np.linspace(0,np.pi/2,o))**2
    return y
def speed(x,k):return np.interp(np.arange(0,len(x)-1,k),np.arange(len(x)),x)
def hall(x,secs,wet,hi=3500):
    n=int(secs*1.3*R); ir=g.normal(size=n)*np.exp(-6.9*np.arange(n)/(secs*R)); ir=band(ir,120,hi); ir[:int(.012*R)]=0; ir/=np.sqrt((ir**2).sum())
    m=len(x)+n; t=np.fft.irfft(np.fft.rfft(x,2*m)*np.fft.rfft(ir,2*m),2*m)[:m]; t[:len(x)]=t[:len(x)]*wet+x*(1-wet*.6); t[len(x):]*=wet
    t[-int(.2*R):]*=np.linspace(1,0,int(.2*R))
    return t
def far(x,hi,direct,secs,late,walls=0.):
    """Shouted from a long way up a concrete shaft (the user: fine as long as it is echoey and distant). The air takes the top off,
    the walls answer one after another, each darker than the last, and a long tail stays behind them. This also hides the overload."""
    x=band(x,190,hi); n=len(x); out=np.zeros(n+int((secs+.6)*R)); out[:n]+=x*direct
    for at,db,h in [(.115,-4.,.95),(.27,-6.,.8),(.46,-8.5,.68),(.79,-11.,.55),(1.22,-14.5,.45),(1.78,-19.,.36)]:
        i=int(at*R); out[i:i+n]+=band(x,190,hi*h)*10**((db+walls)/20)
    m=int(secs*1.1*R); ir=np.random.default_rng(5).normal(size=m)*np.exp(-6.9*np.arange(m)/(secs*R)); u=np.minimum(1,np.arange(m)/(.09*R)); ir=band(ir*u,160,hi*.62); ir/=np.sqrt((ir**2).sum())
    k=n+m; t=np.fft.irfft(np.fft.rfft(x,2*k)*np.fft.rfft(ir,2*k),2*k)[:k]; i=int(.05*R); e=min(len(out)-i,k); out[i:i+e]+=t[:e]*late
    f=int(.5*R); out[-f:]*=np.cos(np.linspace(0,np.pi/2,f))**2; out[:int(.03*R)]*=np.linspace(0,1,int(.03*R))
    return out
def ring(x,over):
    """A loop without a seam: the end is folded into the start."""
    o=int(over*R); y=x[:-o].copy(); u=np.linspace(0,np.pi/2,o); y[:o]=x[:o]*np.sin(u)+x[-o:]*np.cos(u); return y
def peak(x,db):return x/np.abs(x).max()*10**(db/20)
def level(x,rms,top=-3.):
    y=x*10**(rms/20)/np.sqrt((x**2).mean()); m=np.abs(y).max(); t=10**(top/20)
    return np.tanh(y/t*.9)*t if m>t else y
def save(name,x,rate=32000):
    n=len(x); m=int(n*rate/R); X=np.fft.rfft(x); X=X[:m//2+1]; y=np.fft.irfft(X,m)*m/n
    p=f'{OUT}/{name}.wav'; os.makedirs(os.path.dirname(p),exist_ok=True)
    with wave.open(p,'wb') as w:w.setnchannels(1);w.setsampwidth(2);w.setframerate(rate);w.writeframes((np.clip(y,-1,1)*32767).astype('<i2').tobytes())
    print('%-26s %5.2f s  peak %6.1f  rms %6.1f'%(name,m/rate,20*np.log10(np.abs(y).max()+1e-9),10*np.log10((y**2).mean()+1e-12)))

# ------------------------------------------------ his voice: only the rumble goes, nothing is added
# (The microphone was overloaded here, so the tops are cut off: 7.5 kHz off the top takes the worst fizz. Record these again, gain low.)
a=band(take('Pull the line 1'),90,7500); b=band(take('Pull the line + scream'),90,7500)
# (The user, 25 Dec: "my voice is barely heard". So the shout itself is in front, the walls behind it, and it is as loud as a shout.)
save('shaft/pull_line0',level(far(cut(a,1.02,4.0,.006,.25),5200,1.,2.2,.26,-6.),-14.,-1.5),44100)
save('shaft/pull_line1',level(far(cut(b,1.08,2.95,.006,.2),5200,1.,2.4,.28,-6.),-14.,-1.5),44100)
save('shaft/pull_scream',level(far(cut(b,5.36,8.5,.006,.4),3800,.8,3.0,.5,-4.),-14.,-1.5),44100)
# ------------------------------------------------ doors
d=quiet('Creepy doors',16)
save('night/door_squeal',peak(cut(d,3.42,5.5,.02,.1),-3.),44100)
save('night/door_squeal2',peak(cut(d,16.5,18.75,.02,.1),-3.),44100)
for i,(s,e,h) in enumerate([(23.2,25.75,-4.4),(10.0,12.95,-4.4),(16.5,18.75,-9.)]):save(f'place/door{i}',peak(hall(band(cut(d,s,e,.03,.08),90,2600),1.6,.55,2200),h))
# ------------------------------------------------ switch
s=quiet('Light switch',18,20)
for n,(p,e) in {'off':(1.70,2.02),'on':(5.60,5.95)}.items():
    c=cut(s,p,e,.002,.08); save(f'night/switch_{n}',peak(c,-2.9),44100)
save('goodbye/switch',peak(cut(s,5.60,5.95,.002,.08),-10.))
# ------------------------------------------------ keys
t=quiet('Typing',14,3,90); e=np.abs(band(take('Typing'),1500)); w=int(.004*R); e=np.sqrt(np.convolve(e**2,np.ones(w)/w,'same')); hop=96; e=e[::hop]
hits=[]; i=60
while i<len(e)-120:
    if e[i]>4*e[max(0,i-40):i-6].mean() and e[i]>=e[i-3:i+12].max() and e[i]>np.percentile(e,88):hits.append(i);i+=25
    else:i+=1
gap=lambda i:e[i+38:i+62].max()/e[i]                                    # alone: nothing else is struck while it sounds
hits=[i for i in hits if e[i-34:i-7].max()<.30*e[i]]
hits.sort(key=gap); best=hits[:14]; best.sort(key=lambda i:-e[i]); print('single keys found',len(hits),[round(gap(i),2) for i in hits[:14]])
one=lambda i,l:cut(t,i*hop/R-.008,i*hop/R+l,.003,.045)
for k,i in enumerate(best[:2]):save(f'keys/big{k}',peak(one(i,.17),-5.),44100)
for k,i in enumerate(best[2:12]):save(f'keys/{k}',peak(one(i,.13),-6.),44100)
for k,i in enumerate(best[3:6]):save(f'goodbye/key{k}',peak(one(i,.15),-10.))
# ------------------------------------------------ knuckles
k=quiet('Cracking knuckles',18,20,150)
for n,(p,q) in enumerate([(2.94,3.45),(6.46,6.68),(7.52,7.74),(15.56,15.74),(17.08,17.24),(19.70,20.02),(21.54,21.74)]):save(f'hands/joint{n}',peak(cut(k,p,q,.002,.04),-3.),44100)
save('hands/joint_run',peak(cut(k,8.68,9.06,.004,.05),-4.),44100)
# ------------------------------------------------ breath
b=quiet('Breathing',12,6,110)
# single breaths, for his own lungs (rooms/lungs.gd): in is quieter and brighter, out louder and darker, and they take turns
for i,(s,e) in enumerate([(6.32,7.10),(8.32,8.94),(10.10,10.88),(12.02,12.78),(17.58,18.50),(19.66,20.48),(23.38,24.04),(25.08,25.58),(26.88,27.56),(28.84,29.62)]):save(f'breath/in{i}',level(cut(b,s-.04,e+.06,.05,.09),-24.,-6.))
for i,(s,e) in enumerate([(5.42,6.20),(7.28,8.06),(9.22,10.00),(11.00,11.90),(18.58,19.58),(20.68,21.38),(24.26,24.94),(26.00,26.78),(27.78,28.70),(29.86,30.60)]):save(f'breath/out{i}',level(cut(b,s-.04,e+.08,.04,.12),-22.,-5.))
save('scopo/breath',level(ring(cut(b,18.45,31.1,.001,.001),.5),-25.,-6.))
o=quiet('Open breathing',12,6,120)
save('shock/wall_breath',level(speed(cut(o,16.05,19.6,.2,.4),.74),-24.5,-6.))
save('shock/ear_breath',level(cut(o,18.0,20.7,.15,.35),-21.,-4.4))
# ------------------------------------------------ steps, bare feet
f=quiet('Barefoot walking',12,6,45); at=[4.92,5.63,6.32,7.11,7.79,8.55,9.28,9.96,10.68,11.40,12.16]        # one stride each, the clear ones
steps=[cut(f,i-.06,i+.36,.02,.14) for i in at]
for n,s in enumerate(steps):save(f'steps/bare/{n}',level(s,-19.,-3.5),44100)
# ------------------------------------------------ air, water, pipes, blinds, chair
save('trypano/vent',level(ring(band(take('Vents again'),45,9000)[int(.5*R):int(19.5*R)],2.5),-25.1,-8.))
save('email/fan',level(ring(band(take('Vent'),60,7000)[int(4.*R):int(16.5*R)],2.),-23.4,-8.))
save('place/house_air',level(ring(band(take('Vent weak'),45,5000)[int(.5*R):int(15.*R)],2.),-26.,-8.))
w=quiet('Tap',10,10,90)
save('foley/tap_run',level(ring(cut(w,2.3,7.4,.001,.001),.7),-20.,-4.),44100)
p=quiet('Toilet grumple',10,3,40)
for i,(s,e,z) in enumerate([(8.,11.5,.62),(20.5,24.,.5),(33.,36.,.74)]):
    c=speed(cut(p,s,e,.5,1.2),z); save(f'place/pipe{i}',level(hall(band(c,45,1500),1.4,.45,1300),-30.,-6.))
# The same drone, five times slower: something enormous, asleep or not, a long way down. Its throat is the pipe, the air in it is a real breath.
h=np.random.default_rng(9); wander=lambda n,hz:np.interp(np.arange(n)/R*hz,np.arange(int(n/R*hz)+3),h.normal(size=int(n/R*hz)+3))
def glide(x,at,rates):                                                  # rates: how fast the recording runs, at every sample
    q=at*R+np.cumsum(rates); return np.interp(q%(len(x)-1),np.arange(len(x)),x)
drone=quiet('Toilet grumple',10,3,40)[8*R:44*R]; drone=drone/np.sqrt((drone**2).mean())
air=speed(cut(o,16.05,20.7,.1,.1),.36); w_=int(.6*R); air=air/(np.sqrt(np.convolve(air**2,np.ones(w_)/w_,'same'))+1e-5)
def lungs(secs,at,a,b,rise,rough):
    n=int(secs*R); u=np.arange(n)/n; e=np.where(u<rise,np.sin(np.pi/2*np.clip(u/rise,0,1))**2,np.cos(np.pi/2*np.clip((u-rise)/(1-rise),0,1))**1.4)
    r=(a+(b-a)*u)*(1+.012*wander(n,1.6)); flutter=1+rough*np.sin(2*np.pi*np.cumsum(8.5-3.5*u+1.2*wander(n,2.))/R)
    y=band(glide(drone,at,r),30,420)*flutter*.9; k=int(h.uniform(0,2.5)*R); w=band(np.resize(air[k:],n),110,950,)*.42
    return (y*(.35+.65*e)+w)*e
for i,(at,size) in enumerate([(3.,1.),(11.,.92),(19.,1.06)]):
    b=np.concatenate([lungs(3.1,at,.165*size,.215*size,.72,.10)*.62,np.zeros(int(.55*R)),lungs(5.6,at+4,.235*size,.175*size,.16,.34)])
    save(f'shaft/huge{i}',level(hall(band(b,34,900),4.2,.5,700),-19.5,-3.5))
# And as itself, only bigger: here one is meant to hear what it is (the user, 25 Dec). At a bit over half speed, a second one an octave
# under it, and it opens and closes like a throat. 0 and 1 from the start of the take, where the pipe struggles.
for i,(s,e,z) in enumerate([(1.0,4.2,.62),(4.6,7.6,.56),(20.5,24.2,.66),(33.,36.4,.52)]):
    c=cut(p,s,e,.06,.5); c=c/(np.sqrt(np.convolve(c**2,np.ones(w_//3)/(w_//3),'same'))+.12*np.abs(c).max())
    a_=speed(c,z); d_=speed(c,z*.5)[:len(a_)]; d_=np.pad(d_,(0,len(a_)-len(d_))); n=len(a_); u=np.arange(n)/n
    y=(a_+1.25*band(d_,30,700))*(.55+.45*np.sin(2*np.pi*np.cumsum(5.2+3.2*np.sin(np.pi*u)+.9*wander(n,2.5))/R))*np.minimum(1,u/.10)*np.minimum(1,(1-u)/.22)
    y=np.tanh(y/np.percentile(np.abs(y),97)*1.5); save(f'shaft/grumble{i}',level(hall(band(y,38,3000),3.0,.34,1500),-13.,-2.),44100)
# And as a floor that starts to go before something happens (shock.build). It climbs for 28 seconds and is entered late, never at the top.
n=28*R; u=np.arange(n)/n; r=.150+.115*u**1.6; y=glide(drone,2.,r)+.8*glide(drone,17.,r*1.013)
y=band(y,32,360)*(1+(.10+.30*u)*np.sin(2*np.pi*np.cumsum(1.6+5.2*u**2)/R)); save('shock/rumble',level(cut(y,0,28,.4,.05),-17.,-3.5))
bl=quiet('Blinders',14,10,90)
save('scopo/blind_lift',peak(cut(bl,8.36,9.7,.02,.12),-5.),44100)
save('scopo/blind_drop',peak(cut(bl,17.95,19.5,.004,.12),-2.5),44100)
save('scopo/blind_snap',peak(cut(bl,27.02,27.55,.004,.08),-2.),44100)
ch=quiet('Office chair',12,6,60)
# ------------------------------------------------ out of nowhere, round the player's own room (ambience.gd). 22 kHz: it is always behind a wall
for n,x in {'real_chair':cut(ch,6.6,9.2,.12,.35),'real_chair2':cut(ch,10.1,12.1,.1,.2),'real_barefoot':cut(f,5.5,9.5,.05,.15),'real_blinds':cut(bl,17.95,19.5,.01,.12),
    'real_door':cut(d,23.2,25.75,.03,.08),'real_door2':cut(d,16.5,18.75,.03,.1),'real_tap':cut(w,3.5,8.0,.6,.1),
    'real_typing':cut(t,14.9,17.55,.01,.1),'real_knuckles':cut(k,6.44,7.8,.01,.05)}.items():save(f'ambience/{n}',peak(x,-4.),22050)
