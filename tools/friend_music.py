"""The table's three tunes again, one instrument for each friend. Same chords, same melody, same length as music_gen.gd (read from it).
Bo upright bass, Tilly vibraphone, Mags piano, Biscuit brushes, Nib a small music box kept low, Pip the melody.
python tools/friend_music.py   writes game/audio/friends/<tune>_<n>.wav, n = seat, 5 = Pip. Loops are exact: tails and room wrap round."""
import os,re,sys,wave,numpy as np
R=22050; HERE=os.path.dirname(os.path.abspath(__file__)); OUT=os.path.join(HERE,'..','game','audio','friends'); os.makedirs(OUT,exist_ok=True)
SRC=open(os.path.join(HERE,'..','game','scripts','music_gen.gd'),encoding='utf8').read()
g=np.random.default_rng(17); sw=.66
Q={"maj7":[0,4,7,11],"m7":[0,3,7,10],"7":[0,4,7,10],"m6":[0,3,7,9],"m":[0,3,7,12],"maj":[0,4,7,12],"7b9":[0,4,7,10,13],"6":[0,4,7,9]}
def data(fn,name):
    s=SRC[SRC.index('func _%s()'%fn):];s=s[s.index('var %s := '%name)+len('var %s := '%name):];d=0
    for i,c in enumerate(s):
        d+=(c=='[')-(c==']')
        if d==0:return eval(s[:i+1])
def voicing(root,q,low=55):
    o=[]
    for iv in Q[q]:
        m=root+iv
        while m<low:m+=12
        while m>=low+12:m-=12
        o.append(m)
    return sorted(o)
def low(root,top=45):
    r=root-24
    while r>top:r-=12
    return r
hz=lambda m:440*2**((m-69)/12)
class Stem:
    def __init__(s,sec):s.b=np.zeros(int(sec*R))
    def add(s,at,x,vol):
        a=int(at*R)%len(s.b);idx=(a+np.arange(len(x)))%len(s.b);np.add.at(s.b,idx,x*vol)
def env(n,dur,rel,att=.004):
    t=np.arange(n)/R;e=np.minimum(1,t/att);k=t>dur;e[k]*=np.exp(-(t[k]-dur)/rel);return t,e
def lp(x,fc):
    F=np.fft.rfft(x);f=np.fft.rfftfreq(len(x),1/R);return np.fft.irfft(F/(1+(f/fc)**4),len(x))
def bass(m,d):                         # a finger, a long string, a wooden box
    n=int((d+.25)*R);t,e=env(n,d,.05,.006);f=hz(m);x=0
    for k,a in enumerate([1,.62,.34,.17,.09,.05],1):x=x+a*np.sin(2*np.pi*f*k*(1+.0004*k*k)*t+.3*k)*np.exp(-t*(1.5+.9*k))
    x=x+.10*lp(g.standard_normal(n),700)*np.exp(-t/.012);return x*e
def vibes(m,d):
    n=int((d+1.1)*R);t,e=env(n,d,.35,.003);f=hz(m);x=np.sin(2*np.pi*f*t)*np.exp(-t*1.25)+.13*np.sin(2*np.pi*4*f*t)*np.exp(-t*9)
    return x*e*(.86+.14*np.sin(2*np.pi*4.6*t))
def piano(m,d):
    n=int((d+.5)*R);t,e=env(n,d,.13,.003);f=hz(m);x=0
    for k,a in enumerate([1,.45,.24,.12,.06],1):
        for det in (-.0006,.0007):x=x+.5*a*np.sin(2*np.pi*f*k*(1+det+.0003*k*k)*t+k)*np.exp(-t*(1.3+.8*k))
    return x*e
def box(m,d):                          # a music box under a cushion: no edge on it
    n=int(1.5*R);t,e=env(n,1.2,.2,.005);f=hz(m);return (np.sin(2*np.pi*f*t)*np.exp(-t*3.0)+.10*np.sin(2*np.pi*2.76*f*t)*np.exp(-t*16))*e
def whistle(m,d,soft=1.):              # Pip, humming through a very small mouth
    n=int((d+.12)*R);t,e=env(n,d,.045,.035);f=hz(m)*(1-.018*np.exp(-t*26))*(1+.0048*np.sin(2*np.pi*5.1*t)*np.clip(t*2.6-.5,0,1))
    ph=2*np.pi*np.cumsum(f)/R;br=lp(g.standard_normal(n),2400);br-=lp(br,700)
    return (np.sin(ph)+.17*np.sin(2*ph+.4)+.05*np.sin(3*ph)+.055*br)*e*(.93+.07*np.exp(-t*7))
def kick():t=np.arange(int(.28*R))/R;return np.sin(2*np.pi*np.cumsum(46+70*np.exp(-t*34))/R)*np.exp(-t*15)
def brush(d=.16):
    n=int(d*R);x=lp(g.standard_normal(n),2600);x-=lp(x,400);return x*np.sin(np.pi*np.linspace(0,1,n)**.6)*.9
def tap():n=int(.09*R);t=np.arange(n)/R;x=lp(g.standard_normal(n),3000);x-=lp(x,300);return x*np.exp(-t*46)+.35*np.sin(2*np.pi*196*t)*np.exp(-t*40)
def shake():n=int(.07*R);x=lp(g.standard_normal(n),3800);x-=lp(x,1500);return x*np.sin(np.pi*np.linspace(0,1,n))
w=lambda s=.006:g.normal(0,s)          # nobody is exactly on time
v_=lambda a:a*(1+g.normal(0,.09))
def room(b,wet):
    n=int(.9*R);ir=lp(g.standard_normal(n),2200)*np.exp(-np.arange(n)/R*6.5);ir[:int(.012*R)]=0;ir/=np.sqrt((ir**2).sum());h=np.zeros(len(b));h[:n]=ir
    return b+wet*np.fft.irfft(np.fft.rfft(b)*np.fft.rfft(h),len(b))
def jazz():
    B=60/132;S=[Stem(64*B) for _ in range(6)];P=data('jazz','prog');M=data('jazz','mel')
    for bar in range(16):
        b=bar*4*B;c=P[bar];nx=P[(bar+1)%16];v=voicing(*c)
        for i,(m,a,d) in enumerate(M[bar]):S[5].add(b+a*B+w(),whistle(m,d*B*.93),v_(.20))
        # Tilly answers in the space the melody leaves, and doubles the last note a third up when it holds.
        m,a,d=M[bar][-1]
        if d>=1.5:
            for k,n in enumerate([v[2]+12,v[1]+12]):S[1].add(b+(a+.66+k*.66)*B+w(),vibes(n,.8*B),v_(.115))
        else:S[1].add(b+w(),vibes(v[-1]+12,1.6*B),v_(.10));S[1].add(b+(2+sw)*B+w(),vibes(v[1]+12,1.*B),v_(.09))
        for h in ([(0,.8),(1+sw,.6)] if g.random()<.6 else [(sw,.5),(2+sw,.9)]):
            for n in v:S[2].add(b+h[0]*B+w(.009),piano(n,h[1]*B),v_(.070))
        r,nr=low(c[0]),low(nx[0]);th=r+(3 if c[1][0]=='m' and c[1]!='maj7' and c[1]!='maj' else 4)
        for k,n in enumerate([r,th if g.random()<.5 else r+7,r+7,nr+(1 if g.random()<.5 else -1)]):S[0].add(b+k*B+w(),bass(n,B*.92),v_(.30))
        for k in range(4):
            S[3].add(b+k*B+w(),brush(.20),v_(.085));S[3].add(b+k*B,kick(),v_(.10))
            if k%2:S[3].add(b+k*B+w(),tap(),v_(.15));S[3].add(b+(k+sw)*B+w(),brush(.09),v_(.06))
        if bar%2:
            for k,n in enumerate([v[0]+12,v[2]+12,v[1]+12]):S[4].add(b+(2+k*.66)*B+w(.012),box(n,1),v_(.075))
    return S
def shop():
    B=60/112;S=[Stem(32*B) for _ in range(6)];P=data('shop','prog')
    for m,a,d in data('shop','mel'):
        if m>0:S[5].add(a*B+w(),whistle(m,d*B*.93),v_(.18))
    for bar in range(8):
        b=bar*4*B;c=P[bar];v=voicing(c[0],c[1],57);r=low(c[0])
        for h in [0,1.5,2.5,3.5]:
            for n in v:S[2].add(b+h*B+w(.008),piano(n,.45*B),v_(.052))
        for h,d,n in [(0,1.4,r),(1.5,.45,r+7),(2,1.4,r+7),(3.5,.45,r)]:S[0].add(b+h*B+w(),bass(n,d*B),v_(.27))
        S[1].add(b+w(),vibes(v[2]+12,2.4*B),v_(.085));S[1].add(b+2.5*B+w(),vibes(v[3 if len(v)>3 else 1]+12,1.2*B),v_(.075))
        for k in range(8):S[3].add(b+k*.5*B+w(.004),shake(),v_(.10 if k%2==0 else .06))
        for h in [0,1.5,3]:S[3].add(b+h*B+w(.004),tap(),v_(.12))
        S[3].add(b,kick(),.18);S[3].add(b+2*B,kick(),.14)
        for k,n in enumerate([v[1]+12,v[0]+12]):S[4].add(b+(3+k*.5)*B+w(.01),box(n,1),v_(.07))
    return S
def intense():
    B=60/150;S=[Stem(64*B) for _ in range(6)];P=data('intense','prog')
    for m,a,d in data('intense','lead'):
        S[5].add(a*B+w(.004),whistle(m-12,d*B*.92),v_(.15));S[5].add((32+a)*B+w(.004),whistle(m,d*B*.92),v_(.19))
    for bar in range(16):
        b=bar*4*B;c=P[bar];v=voicing(c[0],c[1],57);r=low(c[0],43)
        for h,d in [(0,1.2),(1.5,.4),(3,.6)]:
            for n in v[:3]:S[2].add(b+h*B+w(.004),piano(n-12*(h==0),d*B),v_(.075))
        for k in range(8):S[1].add(b+k*.5*B+w(.004),vibes(v[[0,1,2,1,2,1,0,2][k]]+12,.45*B),v_(.055 if k%2 else .075))
        for k in range(8):S[0].add(b+k*.5*B+w(.003),bass(r+(12 if k%4==3 else 0),.42*B),v_(.24))
        for k in range(4):
            if bar>=8 or k%2==0:S[3].add(b+k*B,kick(),v_(.36))
            if k%2:S[3].add(b+k*B+w(.003),tap(),v_(.30))
            S[3].add(b+(k+.5)*B+w(.003),shake(),v_(.09))
        for k in range(3):S[4].add(b+(2.5+k*.5)*B+w(.006),box(v[(k*2)%3]+12,1),v_(.075))
    return S
LEVEL={'jazz':[.80,1.75,1.9,2.2,2.3,.95],'shop':[.85,2.2,2.0,2.5,2.6,.85],'intense':[.85,1.3,1.5,1.4,1.9,1.05]}      # losing any one of them has to be heard
if __name__=='__main__':
    for name,f in [('jazz',jazz),('shop',shop),('intense',intense)]:
        S=[room(s.b,[.10,.34,.24,.18,.40,.30][i])*LEVEL[name][i] for i,s in enumerate(f())]
        mix=sum(S);k=min(.82/np.abs(mix).max(),.135/np.sqrt((mix**2).mean()))
        print(name,'%.2f s  rms %.1f dB peak %.1f dB '%(len(mix)/R,20*np.log10(k*np.sqrt((mix**2).mean())),20*np.log10(k*np.abs(mix).max())),['%.0f'%(20*np.log10(k*np.sqrt((s**2).mean()))) for s in S])
        for i,s in enumerate(S):
            with wave.open(os.path.join(OUT,'%s_%d.wav'%(name,i)),'wb') as o:
                o.setnchannels(1);o.setsampwidth(2);o.setframerate(R);o.writeframes((np.clip(s*k,-1,1)*32767).astype('<i2').tobytes())
