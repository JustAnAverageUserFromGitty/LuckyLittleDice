"""The sounds of F041, the fear of small holes. Everything wet in it is made of ten slime sounds and three bubbles out of the
"RPG Sound Pack" by artisticdude, CC0, https://opengameart.org/content/rpg-sound-pack.
    python tools/holes_sound.py rpg_sound_pack.zip
Writes game/audio/holes/*.wav and game/audio/shock/holes*.wav."""
import io,os,sys,wave,zipfile
import numpy as np
SR=44100
OUT=os.path.join(os.path.dirname(__file__),'..','game','audio')
rng=np.random.default_rng(41)
def read(z,name):
    with wave.open(io.BytesIO(z.read('RPG Sound Pack/'+name))) as w:
        n,c,b,r=w.getnframes(),w.getnchannels(),w.getsampwidth(),w.getframerate()
        d=np.frombuffer(w.readframes(n),np.uint8).reshape(-1,b)
        x=np.zeros(len(d),np.int64)
        for i in range(b):x|=d[:,i].astype(np.int64)<<(8*(i+4-b))
        x=(x.astype(np.int64)^0x80000000)-0x80000000 if b>1 else (x-0x80000000)
        x=(x/2**31).reshape(-1,c).mean(1)
    x=np.interp(np.arange(0,len(x),r/SR),np.arange(len(x)),x)
    loud=np.where(np.abs(x)>.02*np.abs(x).max())[0]
    x=x[loud[0]:loud[-1]+1]
    return x/np.abs(x).max()
def speed(x,k):return np.interp(np.arange(0,len(x)-1,k),np.arange(len(x)),x)
def low(x,hz):
    a=np.exp(-2*np.pi*hz/SR);y=np.empty_like(x);s=0.
    for i,v in enumerate(x):s=a*s+(1-a)*v;y[i]=s
    return y
def fade(x,a=.002,b=.01):
    n,m=int(a*SR),int(b*SR);x=x.copy()
    x[:n]*=np.linspace(0,1,n);x[-m:]*=np.linspace(1,0,m);return x
def save(name,x,peak=.8):
    x=x/np.abs(x).max()*peak
    p=os.path.join(OUT,name);os.makedirs(os.path.dirname(p),exist_ok=True)
    with wave.open(p,'wb') as w:
        w.setnchannels(1);w.setsampwidth(2);w.setframerate(SR)
        w.writeframes((x*32767).astype('<i2').tobytes())
    print(name,round(len(x)/SR,2))
def add(to,x,at,gain):
    i=int(at*SR);n=min(len(x),len(to)-i)
    if n>0:to[i:i+n]+=x[:n]*gain
z=zipfile.ZipFile(sys.argv[1])
slime=[read(z,'NPC/slime/slime%d.wav'%i) for i in range(1,11)]
bubble=[read(z,'inventory/bubble%s.wav'%s) for s in ['','2','3']]
for i in range(5):save('holes/wet%d.wav'%i,fade(speed(slime[i*2],.92),.002,.05))
# one small hole that opens: the first hundredth of one of them, very high
def tick():
    s=speed(slime[rng.integers(10)],rng.uniform(1.9,3.6))
    at=rng.integers(0,max(1,len(s)-3200));p=s[at:at+rng.integers(900,2600)].copy()
    return fade(p/np.abs(p).max()*np.exp(-np.linspace(0,5,len(p))),.0012,.004)
for i in range(6):save('holes/tick%d.wav'%i,tick(),.7)
save('holes/pop.wav',fade(np.concatenate([speed(bubble[0],1.25)])[:int(.5*SR)],.001,.1))
# hundreds at once, and it goes round
n=int(6*SR);x=np.zeros(n+SR)
for i in range(1500):add(x,tick(),rng.uniform(0,6),rng.uniform(.05,.5)**1.5)
for i in range(22):add(x,speed(slime[rng.integers(10)],rng.uniform(1.1,1.7)),rng.uniform(0,5.2),rng.uniform(.05,.16))
x[:SR]+=x[n:n+SR];save('holes/crawl.wav',x[:n],.6)
# they open: a few, then all of them
n=int(1.6*SR);x=np.zeros(n)
for i in range(420):
    at=1.45*rng.beta(2.2,1.6);add(x,tick(),at,.25+.75*rng.random())
save('holes/open.wav',fade(x,.002,.1),.75)
# and the hit: all at once, wet, with a weight under it and a breath drawn in through a hundred small mouths
for v,name in enumerate(['holes','holes_b','holes_c']):
    n=int(2.7*SR);x=np.zeros(n);t=np.arange(n)/SR
    for i in range(700):add(x,tick(),.02+rng.exponential(.16),.55*rng.random())
    for i in range(9):add(x,speed(slime[(i+v*3)%10],rng.uniform(.52,.95)),.006*i*rng.random()+.01,.8)
    for i in range(6):add(x,speed(slime[(i*3+v)%10],.36+.05*i),.05+.13*i,.6*np.exp(-i*.3))
    f=58-9*v+70*np.exp(-t*16);sub=np.sin(2*np.pi*np.cumsum(f)/SR)*np.exp(-t*2.5)
    air=rng.standard_normal(n);air=low(air,2600)-low(air,500)
    air*=np.clip((t-.15)/.9,0,1)**2*np.exp(-np.clip(t-1.05,0,9)*9)
    saw=sum(np.sin(2*np.pi*(311*k*(1+.004*np.sin(t*37+k)))*t)/k for k in [1,1.41,2.09,2.87])*np.exp(-t*3.2)
    x=np.tanh((x*1.25+sub*2.1+air*.55+saw*.5)*.95)
    save('shock/%s.wav'%name,fade(x,.001,.2),.97)
