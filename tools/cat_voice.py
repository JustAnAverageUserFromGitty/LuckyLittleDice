"""Listens to one recorded meow and writes down how that cat sounds, so the game can sing any note with the same mouth.
python -I tools/cat_voice.py tools/cat_src/<meow>.mp3 [game/audio/cat/voice.json]

1. Finds the pitch by itself: autocorrelation for a first guess, then the pitch whose harmonics explain the sound best, every 4 ms.
2. Measures how loud every harmonic is and draws the curve through them: that curve is the mouth (the formants), apart from the pitch.
3. Saves the mouth for a few dozen moments of the meow, the pitch curve, the loudness and the breath. No recorded sound is stored.
game/scripts/cat_voice.gd sings from that file."""
import sys,os,json,numpy as np,av
HERE=os.path.dirname(os.path.abspath(__file__))
HOP=.004; WIN=.024; TOP=10500.; GRID=64; KEYS=48
NAMES='C C# D D# E F F# G G# A A# B'.split()

def load(p):
    c=av.open(p);s=c.streams.audio[0]
    x=np.concatenate([(f.to_ndarray() if f.format.is_planar else f.to_ndarray().reshape(-1,len(f.layout.channels)).T).astype('f8') for f in c.decode(s)],1)
    x=x.mean(0);return x/np.abs(x).max(),s.rate
def rough(x,R,at,lo=150,hi=1600):
    f=x[max(0,at-900):at+900];f=(f-f.mean())*np.hanning(len(f));n=len(f)
    a=np.fft.irfft(abs(np.fft.rfft(f,4*n))**2)[:n];w=np.hanning(n);b=np.fft.irfft(abs(np.fft.rfft(w,4*n))**2)[:n]
    a=a/(b/b[0]+1e-3)/(a[0]+1e-12);i=np.arange(int(R/hi),int(R/lo));p=[k for k in i if a[k]>=a[k-1] and a[k]>=a[k+1]]
    if not p:return 0,0
    m=max(a[k] for k in p);k=next(k for k in p if a[k]>.88*m);return R/k,a[k]
def fit(x,R,at,f0,full=False):
    n=int(WIN*R)//2;f=x[at-n:at+n]
    if len(f)<2*n:return None
    w=np.hanning(2*n);t=(np.arange(2*n)-n)/R;K=max(1,int((TOP if full else 5000)/f0))
    A=np.exp(2j*np.pi*f0*np.outer(t,np.arange(1,K+1)));A=np.concatenate([A.real,A.imag],1)*w[:,None]
    c,*_=np.linalg.lstsq(A,f*w,rcond=None);r=f*w-A@c;e=(r**2).sum()/((f*w)**2).sum()
    return e,np.hypot(c[:K],c[K:]),r
def track(x,R):
    at=np.arange(int(.03*R),len(x)-int(.03*R),int(HOP*R));lev=np.array([np.sqrt((x[a-500:a+500]**2).mean()) for a in at]);on=lev>lev.max()*.03
    g=[rough(x,R,a) if o else (0,0) for a,o in zip(at,on)];good=np.array([q[1]>.7 for q in g])
    mid=np.median([q[0] for q,o in zip(g,good) if o]);f=[]
    for a,q,o in zip(at,g,on):                       # keep to one octave, then let the harmonics decide
        if not o:f.append(np.nan);continue
        s=q[0] if q[0]>0 else mid
        while s>mid*1.45:s/=2
        while s<mid/1.45:s*=2
        for w in (.06,.012,.003):
            c=s*(1+np.linspace(-w,w,13));s=c[np.argmin([(fit(x,R,a,k) or (9,))[0] for k in c])]
        f.append(s)
    f=np.array(f);h=f.copy()
    for i in range(len(f)):
        v=f[max(0,i-3):i+4];v=v[~np.isnan(v)]
        if on[i]:h[i]=np.median(v)
    k=np.ones(5)/5;h[on]=np.convolve(np.pad(h[on],2,'edge'),k,'valid')
    return at,h,on,lev
def mel(f):return 1127*np.log(1+np.asarray(f)/700)
def imel(m):return 700*(np.exp(np.asarray(m)/1127)-1)
if __name__=='__main__':
    src=sys.argv[1];out=sys.argv[2] if len(sys.argv)>2 else os.path.join(HERE,'..','game','audio','cat','voice.json')
    x,R=load(src);at,f0,on,lev=track(x,R);i=np.flatnonzero(on);a0,a1=i[0],i[-1];at,f0,lev=at[a0:a1+1],f0[a0:a1+1],lev[a0:a1+1]
    # the held part: the longest stretch that moves less than a quarter tone, used as the cat's own note
    st=12*np.log2(f0/440)+69;best=(0,0)
    for s in range(len(st)):
        e=s
        while e<len(st) and np.ptp(st[s:e+1])<.5:e+=1
        if e-s>best[1]-best[0]:best=(s,e)
    own=float(np.median(st[slice(*best)]));n=int(round(own))
    print('%.0f Hz, nearest note %s%d, %+.0f cents off, steady for %.2f s'%(440*2**((own-69)/12),NAMES[n%12],n//12-1,100*(own-n),(best[1]-best[0])*HOP))
    print('glides',' '.join('%.0f'%v for v in f0[::6]))
    # the mouth
    grid=imel(np.linspace(mel(120),mel(TOP),GRID));E=[];B=[]
    for a,f in zip(at,f0):
        r=fit(x,R,a,f,True);k=np.arange(1,len(r[1])+1)*f;d=20*np.log10(r[1]+1e-6);E.append((k,d));B.append(r[0])
    M=np.zeros((len(at),GRID))
    for j in range(len(at)):                         # neighbours in time have other pitches: together they show more of the curve
        F=np.concatenate([E[q][0] for q in range(max(0,j-4),min(len(at),j+5))]);D=np.concatenate([E[q][1]-20*np.log10(lev[q]) for q in range(max(0,j-4),min(len(at),j+5))])
        W=np.concatenate([np.full(len(E[q][0]),np.exp(-abs(q-j)/2.)) for q in range(max(0,j-4),min(len(at),j+5))])
        s=np.maximum(55.,.27*f0[j]);g=np.exp(-.5*((grid[:,None]-F)/s)**2)*W+1e-9*np.exp(-abs(grid[:,None]-F)/300)
        M[j]=(g*D).sum(1)/g.sum(1)
        lo=f0[j]*.95;q=grid<lo;M[j][q]=np.interp(lo,grid,M[j])-7.*np.log2(lo/grid[q])   # nothing was recorded below the voice: fall away gently
    # phases of a small tube: minimum phase of the average mouth
    fine=np.linspace(0,R/2,2049);mag=np.interp(fine,grid,M[len(M)//5:].mean(0))/8.686;c=np.fft.irfft(mag);c[1:2048]*=2;c[2049:]=0;ph=np.interp(grid,fine,np.fft.rfft(c).imag)
    # keep KEYS moments, more of them where the mouth moves
    v=np.r_[0,np.abs(np.diff(M,axis=0)).mean(1)+.25];v=np.cumsum(v);pick=np.unique(np.searchsorted(v,np.linspace(0,v[-1],KEYS)).clip(0,len(at)-1))
    open_=int(np.argmax(lev));T=(at-at[0])/R;stay=[float(T[max(0,open_-6)]),float(T[min(len(T)-1,np.flatnonzero(lev>.72*lev.max())[-1])])]
    breath=np.convolve(np.pad(np.sqrt(np.array(B)),4,'edge'),np.ones(9)/9,'valid')
    J=dict(source=os.path.basename(src),own_midi=round(own,3),grid=[round(float(q),1) for q in grid],phase=[round(float(q),3) for q in ph],
        time=[round(float(T[p]),4) for p in pick],cents=[round(float(100*(st[p]-own)),1) for p in pick],level=[round(float(lev[p]/lev.max()),4) for p in pick],
        breath=[round(float(breath[p]),3) for p in pick],stay=[round(q,4) for q in stay],mouth=[[round(float(q),1) for q in M[p]] for p in pick])
    os.makedirs(os.path.dirname(out),exist_ok=True);json.dump(J,open(out,'w'),separators=(',',':'));print(out,os.path.getsize(out),'bytes',len(pick),'moments, open from %.2f to %.2f of %.2f s'%(*stay,T[-1]))
