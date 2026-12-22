"""Sounds for the five goodbyes (game/scripts/events/goodbye*.gd). Made here, no recordings. python tools/goodbye_sound.py
Everything is low and close, made of wood, felt, cloth and small machines. Nothing rings above about 2.5 kHz."""
import os,wave,numpy as np
R=32000
OUT=os.path.join(os.path.dirname(__file__),'..','game','audio','goodbye'); os.makedirs(OUT,exist_ok=True)
g=np.random.default_rng(5)
def T(s):return np.arange(int(R*s))/R
def noise(s):return g.standard_normal(int(R*s))
def band(x,lo,hi,soft=.25):
    F=np.fft.rfft(x);f=np.fft.rfftfreq(len(x),1/R)+1e-6
    w=1/(1+(lo/f)**(2/soft))/(1+(f/hi)**(2/soft));return np.fft.irfft(F*w,len(x))
def put(a,b,at,k=1.):
    i=int(at*R);n=min(len(b),len(a)-i)
    if n>0:a[i:i+n]+=b[:n]*k
    return a
def room(x,wet=.25,size=.35):
    n=int(R*size);ir=band(g.standard_normal(n),120,1800)*np.exp(-np.arange(n)/R*9/size);ir/=np.sqrt((ir**2).sum())
    L=len(x)+n;y=np.fft.irfft(np.fft.rfft(x,L)*np.fft.rfft(ir,L),L);y[:len(x)]+=x*(1/wet-1);return y*wet
def save(name,x,peak=-7.,fade=.02):
    n=int(R*fade);x=x.copy();x[:32]*=np.linspace(0,1,32);x[-n:]*=np.linspace(1,0,n)
    x=x/np.abs(x).max()*10**(peak/20)
    with wave.open(os.path.join(OUT,name+'.wav'),'wb') as w:
        w.setnchannels(1);w.setsampwidth(2);w.setframerate(R);w.writeframes((x*32767).astype('<i2').tobytes())
def loop(name,x,peak=-14.,lap=1.):
    n=int(R*lap);u=np.linspace(0,1,n);y=x[:-n].copy();y[:n]=y[:n]*np.sqrt(u)+x[-n:]*np.sqrt(1-u);save(name,y,peak,.0005)
def wood(body,ring=.10,bite=.5,s=.5):
    """A blow on a panel: a few low modes, each a little flat of the last, and the dull contact itself."""
    t=T(s);x=np.zeros_like(t)
    for k,(r,a) in enumerate([(1,1),(1.58,.55),(2.31,.34),(3.4,.18),(4.9,.09)]):x+=a*np.sin(2*np.pi*body*r*t*(1+.012*np.exp(-t*30))+k)*np.exp(-t/(ring/(1+.5*k)))
    return x+bite*band(noise(s),150,1300)*np.exp(-t/.007)
# --- the door
k=np.zeros(int(R*.9));put(k,wood(118,.085,.9,.6),.01);put(k,wood(205,.03,.4,.3),.013,.4);save('knock',room(k,.34,.5),-6)
k=np.zeros(int(R*.9));put(k,wood(420,.016,.7,.2),.02,.5);put(k,wood(260,.022,.6,.2),.16,.8);put(k,wood(95,.06,.5,.4),.19,.7);save('latch',room(k,.3,.4),-9)
t=T(13);x=band(noise(13),70,420)*(.8+.2*np.sin(2*np.pi*t/6.1))
for f,a in [(98,.5),(147,.32),(196.6,.2)]:x+=a*np.std(x)*1.5*np.sin(2*np.pi*f*t+.6*np.sin(2*np.pi*.13*t))
for at in np.arange(.4,12,1.0):put(x,wood(330,.012,.5,.1),at,.35*np.std(x)*2)          # a clock in there
loop('room',x,-14)
k=np.zeros(int(R*.5));put(k,wood(520,.008,.9,.1),.01,.5);put(k,wood(310,.013,.9,.1),.045);save('switch',room(k,.2,.25),-10)
k=np.zeros(int(R*.35));put(k,wood(88,.045,.3,.3),.01);save('thump',k,-7)
# --- the mirror: a wet finger round the edge of something, far down
t=T(13);x=np.zeros_like(t)
for f,a,d in [(146.8,1,.11),(147.6,.8,.07),(220.4,.35,.09),(293.1,.16,.05)]:x+=a*np.sin(2*np.pi*f*t+.5*np.sin(2*np.pi*d*t*4))*(.7+.3*np.sin(2*np.pi*d*t+f))
x+=.10*band(noise(13),200,900)*(.6+.4*np.sin(2*np.pi*.4*t));loop('glass',x,-15)
# --- the numbers: relays, and a small machine that is trying
k=np.zeros(int(R*.4));put(k,wood(640,.006,1.,.1),.005,.6);put(k,wood(380,.010,.8,.1),.022);save('relay',room(k,.18,.2),-10)
t=T(11);x=band(noise(11),90,520)+.9*np.sin(2*np.pi*50*t)*.05+.03*np.sin(2*np.pi*100.2*t)
x*=1.;x/=np.std(x);loop('fan',x*(1+.06*np.sin(2*np.pi*3.1*t)),-16)
x=np.zeros(int(R*2.6));at=.05
for _ in range(9):
    put(x,wood(300+g.integers(0,5)*18,.009,.8,.1),at,.5+.5*g.random());at+=[.07,.07,.11,.2,.42][g.integers(0,5)]
save('seek',room(x,.2,.25),-13)
for i in range(3):
    k=np.zeros(int(R*.18));put(k,wood(250+i*28,.011,.9,.12),.004);put(k,wood(150+i*9,.014,.5,.12),.052+.006*i,.45);save('key%d'%i,k,-10)
# --- the board
def creak(s,f0,f1,rate0,rate1):
    """Wood under load lets go in tiny steps. The rate of them is the pitch you hear."""
    n=int(R*s);x=np.zeros(n);p=0.
    u=0.
    while u<s:
        q=u/s;r=rate0+(rate1-rate0)*q;put(x,wood(f0+(f1-f0)*q+g.normal(0,9),.018,.25,.08),u,(.35+.65*g.random())*np.sin(np.pi*min(.98,q+.02))**.6);u+=1/r*(.75+.5*g.random())
    return x
x=creak(3.4,150,96,13,34);t=T(3.4);x+=.5*np.std(x)*band(noise(3.4),45,190)/.25*np.sin(np.pi*t/3.4);put(x,wood(62,.13,.3,.8),2.55,1.7);save('open',room(x,.34,.6),-7)
x=creak(1.9,100,140,30,17);x=np.concatenate([x,np.zeros(int(R*1.1))]);put(x,wood(58,.15,.8,1.),1.86,3.);put(x,wood(74,.09,.5,.6),2.02,1.1);save('close',room(x,.34,.6),-6)
t=T(12);loop('draft',band(noise(12),55,300)*(.6+.4*np.sin(2*np.pi*t/5.3))*(.8+.2*np.sin(2*np.pi*t/1.9)),-14)
x=np.zeros(int(R*1.7));at=.02;gap=.045
while at<1.55:put(x,wood(410+g.normal(0,15),.007,.5,.06),at,.35+.3*g.random());at+=gap;gap*=1.035
x+=.10*np.std(x)*band(noise(1.7),200,900)/.3;save('roll',room(x,.16,.2),-14)
t=T(.7);save('felt',band(noise(.7),180,1100)*np.sin(np.pi*t/.7)**1.4,-17)
