"""Pip's farewell: the title theme (music_gen.gd, _theme) as a solo piano piece. Score, performance and piano in one file.
python tools/farewell_piano.py [outdir]    writes farewell.wav, farewell.m4a and farewell.mid (default docs/core/farewell). Then --game makes game/audio/farewell/piano.mp3 from the M4A

The tune is the title song's own 26 notes at their own pitches. Everything under it is new. Nothing is taken from another piece.
The piano is computed: strings, felt hammers, a wooden box, dampers, a pedal. There are no samples in it."""
import os,re,sys,wave,struct,numpy as np
from multiprocessing import Pool
HERE=os.path.dirname(os.path.abspath(__file__)); R=44100
hz=lambda m:440*2**((m-69)/12)

# ---------------------------------------------------------------- the score
# One line a bar: tempo, how loud (0..1), melody, middle voice, left hand, pedal changes (beats), seconds of waiting after the bar.
# A note is name:beats, "r" is a rest, + is a chord. A ~ after a note leans on it, a - after it holds back.
S=[
# Alone. The first three notes, and the fourth only after thinking about it.
(52,.27,'C5:1 E5:1 G5:2','','',[0],1.5),
(50,.23,'E5:3 r:1','','',[0],1.3),
# 1. As it was, but quietly, with one finger of the left hand.
(60,.32,'C5:1 E5:1 G5:1~ E5:1','r:1 G3:3','C3:4',[0],0),
(60,.36,'F5:1 A5:1~ G5:2','r:1 C4:1 r:1 C4:1','F3:2 E3:2',[0,2],.10),
(60,.33,'E5:1 C5:1 D5:1 E5:1~','r:1 E3:1 r:1 C4:1','A2:4',[0],0),
(56,.28,'D5:2 G4:2','r:1 D3:1 C4:1 B3:1','G2:4',[0,3],.55),
(60,.36,'C5:1 E5:1 G5:1 C6:1~','r:1 G3:1 C4:2','E3:4',[0],0),
(59,.39,'B5:1~ A5:1 G5:2','r:1 A3:1 r:1 C4:1','F3:2 E3:2',[0,2],.08),
(57,.33,'F5:1 E5:1 D5:1 B4:1-','r:1 A3:1 r:1 F3:1','D3:2 G2:2',[0,2],0),
(52,.25,'C5:3 r:1','r:1 E3:1 G3:2','A2:4',[0],.9),
# 2. Warmer. The left hand starts to walk.
(64,.38,'C5:1 E5:1 G5:1~ E5:1','','A2:.5 E3:.5 G3:.5 C4:.5 A3:.5 G3:.5 E3:.5 G3:.5',[0],0),
(65,.43,'F5:1 A5:1~ G5:2','','F2:.5 C3:.5 A3:.5 E4:.5 C4:.5 A3:.5 C3:.5 A3:.5',[0],0),
(64,.40,'E5:1 C5:1 D5:1 E5:1~','','E2:.5 C3:.5 G3:.5 C4:.5 G3:.5 C4:.5 G3:.5 E3:.5',[0],0),
(60,.36,'D5:2 G4:2','','G2:.5 D3:.5 C4:.5 D4:.5 B3:.5 D3:.5 G3:1',[0],.35),
(65,.45,'C5:1 E5:1 G5:1 C6:1~','','F2:.5 C3:.5 G3:.5 A3:.5 C4:.5 A3:.5 G3:.5 C3:.5',[0],0),
(63,.48,'B5:1~ A5:1 G5:2','','E2:.5 B2:.5 G3:.5 D4:.5 A2:.5 E3:.5 G3:.5 C4:.5',[0,2],0),
(59,.40,'F5:1~ E5:1 D5:1 B4:1-','','D2:.5 A2:.5 F3:.5 C4:.5 G2:.5 D3:.5 F3:1',[0,2],.12),
(52,.29,'C5:4','','C2:.5 G2:.5 E3:.5 G3:.5 D4:2',[0],1.0),
# 3. Two voices talking. The upper one asks, the lower one answers. The third time nobody does.
(57,.36,'E5:2~ C5:1 D5:1','r:1 E3:1 C4:2','A2:4',[0],0),
(56,.33,'E5:4','r:1 A3:1 C4:1 D4:1~','F2:4',[0],.20),
(57,.36,'D5:2~ B4:1 C5:1','E4:1 D3:1 B3:1 A3:1','G2:4',[0,3],0),
(55,.32,'D5:4','r:1 G3:1 B3:1 C4:1~','E2:4',[0,3],.30),
(58,.40,'C5:2~ A4:1 B4:1','r:1 C3:1 A3:2','F2:4',[0],0),
(55,.42,'C5:1 E5:1 G5:2~','r:1 C3:1 Ab3:2','F2:4',[0],.25),
(54,.36,'F5:1.5~ E5:.5 D5:1 C5:1','r:1 E3:1 C4:2','G2:4',[0],0),
(47,.27,'D5:4','r:1 D3:1 C4:1 B3:1-','G2:4',[0,3],2.1),
# 4. Letting go. Whole notes are missing now, and it is all right.
(53,.25,'C5:1 E5:1 G5:1~ E5:1','','C3+G3:4',[0],0),
(52,.28,'F5:1 A5:1~ G5:2','r:2 C4:2','A2:4',[0],.75),
(51,.24,'E5:1 C5:1 D5:1 E5:1~','r:1 C4:3','A2:4',[0],0),
(48,.22,'D5:4','r:1 F3:3','G2:4',[0],1.6),
(60,.41,'C5:1 E5:1 G5:1 C6:1~','','F2:.5 C3:.5 A3:.5 E4:.5 C4:.5 A3:.5 G3:.5 C3:.5',[0],0),
(57,.43,'B5:1~ A5:1 G5:2','','E2:.5 B2:.5 G3:.5 B3:.5 A2:.5 E3:.5 C4:1',[0,2],.25),
(48,.31,'F5:1~ E5:1 D5:2-','','D2:.5 A2:.5 F3:3',[0],1.7),
(46,.23,'B4:3 r:1','','',[0],2.2),
(44,.23,'C5:4','','C3+G3+E4:4',[0],1.4),
# The question from the start once more. This time it is left open.
(45,.19,'C5:1 E5:1 G5:6','','r:3 C2:5',[0],0),
]
NAME={'C':0,'D':2,'E':4,'F':5,'G':7,'A':9,'B':11}
def pitch(s):
    m=re.match(r'([A-G])([b#]?)(\d)',s);return NAME[m[1]]+{'':0,'b':-1,'#':1}[m[2]]+12*(int(m[3])+1)
def voice(s):
    t=0;o=[]
    for w in s.split():
        n,d=w.split(':');mark=d[-1] if d[-1] in '~-' else '';d=float(d.rstrip('~-'))
        if n!='r':o.append((t,d,[pitch(q) for q in n.split('+')],mark))
        t+=d
    return o,t

# ---------------------------------------------------------------- the player
def perform():
    g=np.random.default_rng(26);notes=[];pedal=[];now=.6;drag=0.;marks=[]
    for b,(bpm,loud,mel,mid,left,ped,wait) in enumerate(S):
        nxt=S[min(b+1,len(S)-1)];V=[voice(x) for x in (mel,mid,left)];beats=max(4.,max(t for _,t in V));last=wait>0 or nxt[0]<bpm-2
        # the beat breathes: it leans into the middle of the bar and gives the time back at the end, more so where a phrase ends
        fine=np.linspace(0,beats,int(beats*16)+1);u=fine/beats
        tempo=bpm*(1+.045*np.sin(np.pi*np.clip(u*1.15,0,1))-(.16 if last else .045)*u**3)
        at=np.concatenate([[0],np.cumsum(60/tempo[:-1]/16)])
        for v in V[0][0]:                                  # room before the notes that matter, and before the reluctant ones
            k=.055 if v[3]=='~' and v[0]>0 else .16 if v[3]=='-' else 0
            at=at+k*np.clip((fine-v[0]+.5)/.5,0,1)
        T=lambda q:now+float(np.interp(q,fine,at));marks.append(now)
        for who,(line,_) in enumerate(V):
            top=max([max(p) for _,_,p,_ in line],default=0)
            for q,d,ps,mark in line:
                drag=.72*drag+g.normal(0,.0065)            # nobody is a clock, and lateness carries over a little
                # the hands are never exactly together: the tune speaks first
                t=T(q)+drag+(-.012-abs(g.normal(0,.007)) if who==0 else .006+abs(g.normal(0,.005)))
                p=loud*(1. if who==0 else .54 if who==1 else .51)
                if who==0:p+=.010*(max(ps)-76)*loud*1.6+(.035 if mark=='~' else -.03 if mark=='-' else 0)-.02*(q%1>0)
                elif who==1:p+=.05 if mark=='~' else 0
                else:p*=1.12 if q==0 else .93+.05*(q%1==0)
                if d>=2 and who==0 and q>0:p-=.015
                p=float(np.clip(p*(1+g.normal(0,.05)),.07,.8))
                end=T(min(q+d,beats))+(.045 if who==0 else -.03)+g.normal(0,.012)
                for i,m in enumerate(sorted(ps)):
                    roll=i*(.045+abs(g.normal(0,.008))) if len(ps)>1 else 0
                    notes.append([t+roll,max(end,t+roll+.12),m,p*(1+.05*(i==len(ps)-1)),who])
        for k,q in enumerate(ped):                         # the foot follows the hands: up just after the new bass, down again when it is clean
            up=T(q)+(.045+abs(g.normal(0,.01)));down=up+.13+abs(g.normal(0,.02));pedal.append([up,down])
        now+=at[-1]+wait
        if wait>=.9 and b<len(S)-1:pedal.append([now-wait*.42,now-.02])      # a real silence: the foot comes off before it
    end=now+6.;pedal.sort();return notes,pedal,end,marks

# ---------------------------------------------------------------- the piano
def string(a):
    """One struck note, stereo. t0..key_up is the finger, off is when the damper lands."""
    m,v,off,seed=a;f1=hz(m);own=np.random.default_rng(1000+m);g=np.random.default_rng(seed)
    B=3.2e-4*2**((m-60)/11) if m>=48 else 1.1e-4*2**((48-m)/20);N=int(min(70,9500/f1))
    damp=99. if m>89 else (.16+.22*2**((40-m)/16));long=min(off+damp*1.6,14.);out=np.zeros((int(long*R),2))
    hard=31-19*v;key=(m-60)/48
    s0=6.91/(9.5*2**(-(m-48)/21))                          # how fast the string gives its sound away
    for n in range(1,N+1):
        f=n*f1*np.sqrt(1+B*n*n)
        if f>9500:break
        db=-hard*((f/1000)**.75-(f1/1000)**.75)+20*np.log10(abs(np.sin(np.pi*n*.121))/np.sin(np.pi*.121)*n**-.12+.03)+own.normal(0,2.1)-9*np.log2(max(1,95/f))
        if db<-64:continue
        a0=10**(db/20);s1=s0*(1+(f/1500)**1.1*.6)*own.uniform(.85,1.18);det=own.normal(0,.00018)
        need=min(long,(db+72)/8.686/(s1*.24));k=int(need*R);t=np.arange(k)/R
        w=2*np.pi*f;ph=own.uniform(0,2*np.pi,3)+g.normal(0,.25,3);pan=np.clip(key*.22+own.normal(0,.11),-.4,.4)
        # three strings that never quite agree: a quick first sound and a long quiet one after it
        fast=.80*np.exp(-s1*t);mid=.34*np.exp(-s1*.62*t);slow=.20*np.exp(-s1*.24*t)
        rise=1-np.exp(-t/(.0011+.0022*(1-v)+.0006*2**((48-m)/14)))
        for ch in (0,1):
            q=ph+(own.normal(0,.36,3) if ch else 0)
            x=fast*np.sin(w*t+q[0])+mid*np.sin(w*(1+det)*t+q[1])+slow*np.sin(w*(1-det*1.7+.00012)*t+q[2])
            out[:k,ch]+=a0*x*rise*(1+(pan if ch else -pan))
    # the wood hears the hammer before the ear hears the string
    k=min(len(out),int(.22*R));t=np.arange(k)/R;box=np.random.default_rng(5)
    for f in np.geomspace(72,760,20):
        am=box.uniform(.3,1)*(200/f)**.35;d=box.uniform(22,48)
        for ch in (0,1):out[:k,ch]+=.0125*(.35+v)*am*np.exp(-d*t)*np.sin(2*np.pi*f*t+g.uniform(0,6.28))*(1-np.exp(-t/.0015))
    z=g.standard_normal((min(k,int(.03*R)),2));z=np.cumsum(z,0);z-=np.linspace(0,1,len(z))[:,None]*z[-1];out[:len(z)]+=z*np.exp(-np.arange(len(z))/R/.006)[:,None]*.00022*(.3+v)
    # a tuner evens the keys out: the same touch is about as loud everywhere, a little rounder below, a little smaller at the top
    q=out[int(.02*R):int(.32*R)];out*=v**1.2*10**((1.2*max(0,(55-m)/12)-1.6*max(0,(m-74)/12))/20)*.12/np.sqrt((q**2).mean()+1e-12)
    k=int(off*R)
    if k<len(out):
        t=np.arange(len(out)-k)/R;out[k:]*=np.exp(-t*6.91/damp/1.15)[:,None]
    return out
def job(a):return a[0],string(a[1])
def conv(x,h):
    n=1<<int(np.ceil(np.log2(len(x)+len(h))));return np.fft.irfft(np.fft.rfft(x,n,axis=0)*np.fft.rfft(h,n,axis=0),n,axis=0)[:len(x)+len(h)]
def record(notes,pedal,end):
    L=int(end*R);mix=np.zeros((L+R*16,2));jobs=[]
    ups=[p[0] for p in pedal]
    first=min(n[0] for n in notes)
    for i,(t,e,m,v,who) in enumerate(notes):
        off=e
        inside=[p for p in pedal if p[0]<=e<p[1]]
        if not inside and e>first:
            later=[u for u in ups if u>e];off=later[0]+.02 if later else end-1.1          # held by the foot
        again=[n[0] for n in notes if n[2]==m and n[0]>t+.05]                         # the same key again takes over from itself
        if again:off=min(off,again[0]+.03)
        jobs.append((int(t*R),(m,v,max(.1,off-t),i)))
    with Pool(5) as p:
        for at,x in p.imap_unordered(job,jobs,chunksize=6):
            k=min(len(x),len(mix)-at);mix[at:at+k]+=x[:k]
    # with the foot down all the other strings hum along, very quietly
    g=np.random.default_rng(9);k=int(3.2*R);t=np.arange(k)/R;bed=np.zeros((k,2))
    for m in range(29,84,1):
        for n in (1,2,3):
            f=hz(m)*n
            if f<2600:
                for ch in (0,1):bed[:,ch]+=g.normal()*n**-.7*np.exp(-t*(1.6+f/700))*np.sin(2*np.pi*f*(1+g.normal(0,.0004))*t+g.uniform(0,6.28))
    bed*=np.minimum(1,t/.02)[:,None];bed/=np.sqrt((bed**2).sum(0));hum=np.zeros_like(mix)
    spans=[];a=0.
    for u,d in pedal:
        if u>a:spans.append((a,u))
        a=d
    spans.append((a,end-1.1))
    for a,b in spans:
        i,j=int(a*R),int(b*R)
        if j-i<2000:continue
        y=conv(mix[i:j],bed);y=y[:min(len(y),j-i+int(.5*R))];fade=np.ones(len(y));q=j-i;fade[q:]=np.exp(-np.arange(len(y)-q)/R/.05);e=min(len(y),len(hum)-i);hum[i:i+e]+=(y*fade[:,None])[:e]
    mix+=hum*.045
    # the foot itself: felt, not a click
    for u,d in pedal:
        for at,am in ((u,.0011),(d,.0016)):
            n=int(.16*R);z=np.random.default_rng(int(at*1000)).standard_normal((n,2));F=np.fft.rfft(z,axis=0);f=np.fft.rfftfreq(n,1/R)
            z=np.fft.irfft(F/(1+(f/170)**4)[:,None]*(f>35)[:,None],n,axis=0);i=int(at*R);mix[i:i+n]+=z/z.std()*am*np.sin(np.pi*np.linspace(0,1,n))[:,None]**2
    # a small living room, a little way off
    n=int(.6*R);t=np.arange(n)/R;h=g.standard_normal((n,2))*np.exp(-t*6.91/.48)[:,None];F=np.fft.rfft(h,axis=0);f=np.fft.rfftfreq(n,1/R);h=np.fft.irfft(F/(1+(f/3200)**2)[:,None]*(f>120)[:,None],n,axis=0)
    h[:int(.009*R)]=0;h/=np.sqrt((h**2).sum(0))
    for d,am in ((.0071,.30),(.0113,.24),(.0169,.20),(.0237,.15),(.0311,.11)):
        h[int(d*R),0]+=am;h[int(d*1.13*R),1]+=am
    wet=conv(mix,h)[:len(mix)];mix=mix+.155*wet
    x=mix[:L];f=int(1.0*R);x[-f:]*=np.linspace(1,0,f)[:,None]**2
    return x*10**(-2.5/20)/np.abs(x).max()

# ---------------------------------------------------------------- files
def midi(notes,pedal,path):
    ev=[]
    for t,e,m,v,who in notes:
        c=1 if who==2 else 0;ev+=[(t,bytes([0x90|c,m,int(np.clip(12+v*112,1,127))])),(e,bytes([0x80|c,m,0]))]
    for c in (0,1):
        ev.append((.2,bytes([0xB0|c,64,127])))
        for u,d in pedal:ev+=[(u,bytes([0xB0|c,64,0])),(d,bytes([0xB0|c,64,127]))]
        ev.append((max(e for _,e,*_ in notes)+3,bytes([0xB0|c,64,0])))
    ev.sort(key=lambda q:(q[0],q[1][0]>>4!=8));out=b'\x00\xff\x51\x03\x0f\x42\x40'+b'\x00\xc0\x00\x00\xc1\x00';last=0
    for t,b in ev:
        k=int(round(t*960));d=max(0,k-last);last=max(last,k);q=[d&127];d>>=7
        while d:q.insert(0,(d&127)|128);d>>=7
        out+=bytes(q)+b
    out+=b'\x00\xff\x2f\x00';open(path,'wb').write(b'MThd'+struct.pack('>IHHH',6,0,1,960)+b'MTrk'+struct.pack('>I',len(out))+out)
def game(m4a):
    """The game's copy, made from the approved M4A. Godot can't play M4A, so it becomes an MP3."""
    import av
    G=os.path.join(HERE,'..','game','audio','farewell');os.makedirs(G,exist_ok=True)
    with av.open(m4a) as a,av.open(os.path.join(G,'piano.mp3'),'w') as c:
        s=c.add_stream('libmp3lame',rate=R);s.bit_rate=256000;s.layout='stereo'
        to=av.AudioResampler(format='fltp',layout='stereo',rate=R,frame_size=1152)
        for f in a.decode(audio=0):
            for g in to.resample(f):
                for p in s.encode(g):c.mux(p)
        for g in to.resample(None):
            for p in s.encode(g):c.mux(p)
        for p in s.encode():c.mux(p)
if __name__=='__main__' and sys.argv[1:2]==['--game']:game(os.path.join(HERE,'..','docs','core','farewell','farewell.m4a'))
elif __name__=='__main__':
    D=sys.argv[1] if len(sys.argv)>1 else os.path.join(HERE,'..','docs','core','farewell');os.makedirs(D,exist_ok=True)
    notes,pedal,end,marks=perform();midi(notes,pedal,os.path.join(D,'farewell.mid'));x=record(notes,pedal,end)
    np.save(os.path.join(os.environ.get('SCRATCH',D),'marks.npy'),np.array(marks)) if 'SCRATCH' in os.environ else None
    pcm=(x*32767+np.random.default_rng(0).uniform(-.5,.5,x.shape)).astype('<i2')
    with wave.open(os.path.join(D,'farewell.wav'),'wb') as w:w.setnchannels(2);w.setsampwidth(2);w.setframerate(R);w.writeframes(pcm.tobytes())
    import av
    with av.open(os.path.join(D,'farewell.m4a'),'w') as c:
        s=c.add_stream('aac',rate=R);s.bit_rate=256000;s.layout='stereo';fx=x.astype('f4').T.copy()
        for i in range(0,fx.shape[1],1024):
            f=av.AudioFrame.from_ndarray(np.ascontiguousarray(fx[:,i:i+1024]),format='fltp',layout='stereo');f.sample_rate=R;f.pts=i
            for p in s.encode(f):c.mux(p)
        for p in s.encode():c.mux(p)
    print('%d:%04.1f, %d notes, rms %.1f dB'%(end//60,end%60,len(notes),20*np.log10(x.std())))
