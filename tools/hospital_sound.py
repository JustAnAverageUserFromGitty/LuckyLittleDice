"""Trypanophobia's sounds, all synthesised here (no recordings): game/audio/trypano/*.wav
The brief asks for licensed recordings in the finished version; these stand in until some are approved."""
import numpy as np, os, wave, importlib.util, sys, io, contextlib
here=os.path.dirname(os.path.abspath(__file__))
src=open(os.path.join(here,'neighbour_sound.py'),encoding='utf8').read()
ns={'__file__':os.path.join(here,'neighbour_sound.py')}
exec(compile(src[:src.index("n=14*R; x=np.zeros(n)")],'neighbour_sound','exec'),ns)     # its tools, not its sounds
R,noise,band,drift,filt,add,env,glide,voiced,VOW,far=[ns[k] for k in 'R noise band drift filt add env glide voiced VOW far'.split()]
rng=np.random.default_rng(23); ns['OUT']=OUT=os.path.join(here,'..','game','audio','trypano'); os.makedirs(OUT,exist_ok=True); save=ns['save']
def T(s): return np.arange(int(s*R))/R
def ring(s,modes,decay): t=T(s); return sum(a*np.sin(2*np.pi*f*t+rng.random()*6)*np.exp(-t*decay*(1+f/2500)) for f,a in modes)
def knock(s,lo,hi,d): n=int(s*R); return noise(n,band(lo,hi))*np.exp(-np.arange(n)/R*d)
def put(x,y,at,g=1.): i=int(at*R); m=min(len(y),len(x)-i); x[i:i+m]+=y[:m]*g

n=16*R; t=T(16); x=noise(n,band(45,260,.8))*(1+.14*drift(n,.5))+.16*noise(n,band(700,2400,.7))+.35*sum(a*np.sin(2*np.pi*f*t) for f,a in[(58.,1),(116.,.4),(29.,.6)]); save('vent',x,.30)
n=4*R; t=T(4); x=sum(a*np.sin(2*np.pi*f*t+p) for f,a,p in[(120,1,0),(240,.55,1),(360,.32,2),(600,.18,.4),(840,.10,1.4),(1080,.06,3)])+.10*noise(n,band(3000,7000)); save('hum',x*(1+.05*drift(n,3)),.16)
x=np.zeros(2*R)   # the works of a wall clock: a dry wooden tock, no bell in it
for k,g in[(0,1.),(1,.82)]: put(x,knock(.05,500,2100,150),.02+k,g); put(x,knock(.03,1800,4200,300),.026+k,.4*g); put(x,knock(.07,140,330,75),.02+k,.7*g)
save('clock',x,.30)
n=6*R; t=T(6); x=.5*noise(n,band(90,420,.7))*(1+.3*drift(n,3))
for k in range(5):      # one bad wheel
    m=int(.34*R); u=np.linspace(0,1,m); f=1180*(1+.05*np.sin(u*np.pi))+k%2*70; y=(glide(f)+.45*glide(f*1.48)+.3*noise(m,band(1500,3600)))*env(m,.10,.16)*(.6+.4*np.sign(np.sin(2*np.pi*38*np.arange(m)/R))); add(x,filt(y,band(500,2600,.7)),k*1.2+.15,.42)
for k in range(34): m=int(.03*R); add(x,noise(m,band(420,1700))*np.exp(-np.arange(m)/R*110),rng.uniform(0,6),rng.uniform(.3,1.1))
save('trolley',x,.34)
n=3*R; t=T(3); f=np.round(142*3)/3; w=(((f*t)%1)*2-1); x=filt(w,lambda q:band(150,1300,.7)(q))/1.; x=x/np.std(x)*(1+.12*np.sin(2*np.pi*t*7))+.5*noise(n,band(900,3000))+.25*np.sin(2*np.pi*f*6*t); save('servo',x,.22)
x=np.zeros(int(.45*R)); put(x,knock(.05,350,1500,110),.01,1.); put(x,ring(.4,[(412,1),(987,.6),(1630,.35),(2510,.15)],26),.012,.5); put(x,knock(.09,90,240,45),.01,.9); save('stop',x,.45)
n=10*R; x=.05*noise(n,band(200,1200))   # work: cloth, paper, steel set down on cloth
for k in range(16): m=int(rng.uniform(.12,.4)*R); add(x,noise(m,band(900,4200,.5))*env(m,.06,.12)*(1+.6*np.sin(np.linspace(0,rng.uniform(20,60),m))),rng.uniform(0,10),rng.uniform(.2,.5))
for k in range(7):
    b=rng.uniform(520,900); y=ring(.30,[(b,1),(b*1.83,.6),(b*2.71,.3),(b*4.1,.12)],24)+.0; at=rng.uniform(0,10); add(x,y,at,.55); add(x,knock(.05,250,900,80),at,.6)
save('work',x,.32)
n=int(5.6*R); x=np.zeros(n); at=.5; put(x,knock(.05,300,1400,90),.05,1.4)   # someone on the tannoy, too far off to understand
while at<4.6:
    m=int(rng.uniform(.10,.24)*R); u=np.linspace(0,1,m); f=196*rng.uniform(.93,1.1)*(1.05-.12*u)*(1-.03*at)
    put(x,voiced(f,VOW['aeiou'[rng.integers(5)]],.05)*env(m,.02,.05),at,rng.uniform(1.6,2.6)); at+=m/R*.95+(.38 if rng.random()<.2 else 0)
put(x,knock(.05,300,1400,90),5.0,1.2); x=np.tanh(filt(x+.03*noise(n,band(400,2500)),band(480,2300,.25))*1.3); save('intercom',far(np.concatenate([x,np.zeros(R)]),.55,1.6),.34)
x=np.zeros(int(.35*R))
for k in range(3): put(x,knock(.02,1500,6000,260),.02+k*.055,[1,.6,.8][k])
put(x,filt(np.sign(np.sin(2*np.pi*120*T(.2)))*np.exp(-T(.2)*20),band(200,3500)),.03,.5); save('tube',x,.28)
x=np.zeros(int(1.3*R)); put(x,knock(.16,60,260,26),.02,1.5); put(x,knock(.05,400,1700,80),.02,1.); put(x,ring(.9,[(173,1),(346,.5),(611,.35),(1022,.15)],9),.02,.55); put(x,filt(np.sign(np.sin(2*np.pi*100*T(1.1))),band(90,900))*np.exp(-T(1.1)*4),.1,.18); save('lamp',x,.7)
x=np.zeros(int(1.8*R)); put(x,knock(.3,45,200,14),.02,1.8); put(x,knock(.07,300,1500,60),.02,1.1); put(x,ring(1.5,[(88,1),(205,.6),(433,.3)],5),.03,.6); save('breaker',x,.8)
# A thousand steel shafts in their holes. No ringing, no tinkle: scraping, low, and many. (their own dice, so the sounds above stay the same)
rng=np.random.default_rng(71)
def many(x,a,b,count,lo,hi,g):
    for k in range(count):
        m=int(rng.uniform(.05,.22)*R); f=rng.uniform(lo,hi); u=np.arange(m)/R
        y=noise(m,band(f*.7,f*1.5,.5))*(.55+.45*np.sin(2*np.pi*rng.uniform(26,70)*u))*env(m,.02,.05); add(x,y,rng.uniform(a,b),g*rng.uniform(.3,1.))
x=np.zeros(int(2.3*R)); many(x,.0,.95,150,320,1500,.34); many(x,.35,1.0,90,180,700,.5)
for k in range(46): put(x,knock(.05,220,1300,120),1.0+abs(rng.normal(0,.035)),rng.uniform(.3,.9))     # they all stop
put(x,knock(.3,45,190,16),1.0,1.9); put(x,ring(1.1,[(131,1),(263,.5),(417,.35),(733,.12)],7),1.01,.5); save('turn',x,.75)
n=int(6.*R); x=np.zeros(n); many(x,.0,4.9,420,240,1250,.30); t=T(6.); u=np.clip(t/4.8,0,1); x=x*(.25+.75*u)*(1-np.clip((t-4.9)/.8,0,1))+.5*noise(n,band(50,170,.8))*u*(1-np.clip((t-4.7)/1.1,0,1))
put(x,knock(.3,45,200,14),4.95,1.6); save('grow',x,.6)
