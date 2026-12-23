"""Five songs sung by the game's own cat. Our own melodies, chords and playing: nothing is sampled or copied.
What they learned from: MeowSynth songs in general (a soft synth cat carries the whole tune over a small, warm band).
  sill   Windowsill            bossa nova, 118, D      shop
  paws   Soft Paws             slow swung beat, 92, G  table
  nap    Sunday Nap            waltz, 88, F            shop
  fence  Two Cats on a Fence   sneaky swing, 126, Dm   table, a duet
  wait   Waiting Up            rainy night, straight and slow, 76, Am   table. A band of its own: thumb piano, warm pad, deep bass, small 8-bit lead, rain
python tools/cat_songs.py score DIR           checks the tunes and writes what the cats sing to DIR/<song>.json
  (godot -s res://tests/cat_stem.gd -- DIR    the cats sing: DIR/<song>_1.f32, _2.f32, made by scripts/cat_voice.gd)
python tools/cat_songs.py mix DIR [OUT [SONG]] plays the band, mixes, writes game/audio/meow/<song>.ogg. Loops are exact."""
import sys,os,json,re,numpy as np
R=44100; HERE=os.path.dirname(os.path.abspath(__file__)); g=np.random.default_rng(5)
hz=lambda m:440*2**((m-69)/12)
SEMI=dict(C=0,D=2,E=4,F=5,G=7,A=9,B=11)
def pitch(s):return SEMI[s[0]]+s.count('#')-s.count('b')+12*(int(s[-1])+1)
# one word a step: a note, _ holds it, . is silence, ~ in front = slides over from the note before in the same breath
SONGS={
'sill':dict(bpm=118,beats=4,grid=2,swing=.5,chords="""
 D:maj9 D:maj9 B:m9 B:m9 E:m9 A:13 F#:m7 B:7b9
 E:m9 G:m6 F#:m7 F:9 E:m9 A:13 D:69 D:69
 G:maj9 G:m9,C:13 F#:m7 B:7b9 E:m9 G:m6 F#:m7,F:9 E:m9,A:13
 D:maj9 D:maj9 B:m9 E:9 E:m9 G:m6,A:13 D:69 E:m9,A:13""",one="""
 . A4 D5 F#5 _ E5 D5 C#5 | _ _ . . . A4 B4 C#5 | D5 _ _ C#5 D5 F#5 _ _ | . . E5 ~D5 B4 _ _ .
 . B4 D5 G5 _ F#5 E5 D5 | _ _ . C#5 D5 E5 C#5 F#5 | _ _ . E5 C#5 _ A4 _ | C5 _ ~B4 D#5 _ _ _ .
 E5 _ _ D5 B4 G5 _ _ | . G5 E5 D5 _ Bb4 _ _ | A4 _ _ C#5 E5 A5 _ _ | G5 _ Eb5 F5 ~C5 _ _ .
 B4 D5 E5 F#5 _ G5 F#5 E5 | _ _ . D5 C#5 B4 A4 C#5 | D5 _ _ _ _ _ . . | . . . . . . . .
 B5 _ _ A5 F#5 _ D5 _ | . Bb4 D5 F5 ~E5 _ _ . | A5 _ _ G#5 E5 _ C#5 _ | . A4 C5 ~D#5 F#5 _ _ .
 G5 _ F#5 E5 _ B4 _ . | G5 _ E5 D5 _ Bb4 _ . | A4 B4 C#5 E5 _ G5 ~Eb5 _ | D5 _ B4 _ C#5 _ E5 _
 . A4 D5 F#5 _ E5 D5 C#5 | _ _ . . . A4 B4 C#5 | D5 _ _ C#5 D5 F#5 _ _ | . . G#5 ~F#5 D5 _ B4 .
 B4 D5 E5 G5 _ F#5 E5 D5 | Bb4 _ D5 _ C#5 _ E5 _ | ~D5 _ _ _ _ _ _ . | . . . . . . . .""",two="""
 .|.|.|.|.|.|.|.|.|.|.|.|.|.|. . . . A4 . A4 .|F#5 _ ~D5 _ . . . .
 .|.|.|.|.|.|.|.|.|.|.|.|.|.|. . . . F#5 . E5 .|A5 _ ~F#5 _ . . . ."""),
'paws':dict(bpm=92,beats=4,grid=4,swing=.57,chords="""
 C:maj9 B:m7 A:m9 E:m9 C:maj9 B:m7 A:m9 D:13
 A:m9 D:13 G:maj9 E:m9 A:m9 D:13 B:m7 B:7b9
 C:maj9 B:m7 A:m9 E:m9 C:maj9 B:m7 A:m9,D:13 G:69""",one="""
 E5 _ . E5 . G5 _ . E5 . D5 . B4 _ _ . | D5 _ . D5 . F#5 _ . D5 . B4 . A4 _ _ . | C5 _ . C5 . E5 _ . D5 . C5 . B4 _ C5 _ | ~B4 _ _ _ _ _ . . . . . . . . . .
 E5 _ . E5 . G5 _ . B5 . G5 . E5 _ _ . | D5 _ . D5 . F#5 _ . A5 . F#5 . D5 _ _ . | C5 _ . E5 . G5 _ . E5 . C5 . B4 _ A4 _ | ~B4 _ _ _ _ _ . . . . . . . . . .
 . . E5 _ _ _ G5 _ _ _ B5 _ _ . A5 _ | ~F#5 _ _ _ _ _ . . E5 . F#5 . E5 _ D5 _ | ~B4 _ _ _ _ _ . . D5 . B4 . D5 _ E5 _ | ~G5 _ _ _ _ _ _ _ . . . . . . . .
 . . C5 _ _ _ E5 _ _ _ G5 _ _ . B5 _ | ~A5 _ _ _ _ _ . . F#5 . E5 . D5 _ E5 _ | ~F#5 _ _ _ D5 _ _ _ B4 _ _ _ A4 _ _ . | C5 _ _ . B4 _ _ . D#5 _ _ _ F#5 _ _ .
 E5 _ . E5 . G5 _ . E5 . D5 . B4 _ _ . | D5 _ . D5 . F#5 _ . D5 . B4 . A4 _ _ . | C5 _ . C5 . E5 _ . D5 . C5 . B4 _ C5 _ | ~B4 _ _ _ _ _ . . . . . . . . . .
 E5 _ . E5 . G5 _ . B5 . G5 . E5 _ _ . | D5 _ . D5 . F#5 _ . A5 . F#5 . D5 _ _ . | C5 _ . E5 . G5 _ . F#5 . E5 . D5 _ B4 _ | ~G4 _ _ _ _ _ _ _ . . . . . . . .""",two="""
 .|.|.|. . . . . . . . E5 . G5 . B5 _ _ .|.|.|.|. . . . . . . . F#5 . A5 . F#5 _ _ .
 .|.|. . . . . . . . . . . . . . B4 _|.|.|.|.|.
 .|.|.|. . . . . . . . E5 . G5 . B5 _ _ .|.|.|.|. . . . . . . . D5 . D5 . G5 _ _ _"""),
'nap':dict(bpm=88,beats=3,grid=2,swing=.5,chords="""
 F:maj9 D:m9 G:m9 C:13 F:maj9 A:m7 Bb:maj9 C:13
 D:m9 A:m7 Bb:maj9 F:maj9 G:m9 C:13 F:69 F:69
 Bb:maj9 Bb:m6 A:m7 D:7b9 G:m9 C:13 F:maj9 C:m9,F:13
 Bb:maj9 Bb:m6 A:m7 D:7b9 G:m9 C:13 F:69 G:m9,C:13""",one="""
 C5 _ _ _ A4 _ | ~F5 _ _ _ E5 _ | D5 _ _ _ Bb4 _ | ~A4 _ _ _ . . | C5 _ _ _ A4 _ | ~G5 _ _ _ E5 _ | F5 _ D5 _ C5 _ | ~D5 _ _ _ . .
 F5 _ _ _ E5 _ | ~C5 _ _ _ G4 _ | A4 _ _ _ D5 _ | ~C5 _ _ _ . . | Bb4 _ D5 _ F5 _ | E5 _ D5 _ A4 _ | ~C5 _ _ _ _ _ | . . . . . .
 A5 _ _ _ F5 _ | ~G5 _ _ _ Db5 _ | E5 _ _ _ C5 _ | ~Eb5 _ _ _ . . | D5 _ _ _ Bb4 _ | ~D5 _ _ _ E5 _ | G5 _ E5 _ C5 _ | Eb5 _ _ _ D5 _
 A5 _ _ _ F5 _ | ~G5 _ _ _ Db5 _ | E5 _ _ _ C5 _ | ~F#5 _ _ _ . . | F5 _ D5 _ Bb4 _ | A4 _ _ _ E5 _ | ~F5 _ _ _ _ _ | . . . . . .""",two="""
 .|.|.|. . . . E4 G4|.|.|.|. . . . A4 E4|.|.|.|. . . . A4 C5|.|.|.|C5 _ ~A4 _ . .
 F4 _ _ _ A4 _|~Bb4 _ _ _ . .|G4 _ _ _ E4 _|~F#4 _ _ _ . .|.|.|.|.
 F4 _ _ _ A4 _|~Bb4 _ _ _ . .|G4 _ _ _ E4 _|~A4 _ _ _ . .|.|.|.|C5 _ ~D5 _ ~C5 _"""),
'fence':dict(bpm=126,beats=4,grid=2,swing=.64,chords="""
 D:m6 D:m6 A:7 D:m6 D:m6 G:m6 A:7 D:m6
 D:m6 D:m6 A:7 D:m6 G:m6 D:m6 E:9,A:7 D:m6
 Bb:maj9 Bb:maj9 F:maj9 F:maj9 G:m9 C:13 F:maj9 A:7
 D:m6 D:m6 A:7 D:m6 G:m6 D:m6 E:9,A:7 D:m6""",one="""
 D5 . D5 . F5 _ ~E5 . | D5 . A4 . . . . . | . . . . . . . . | . . . . . . . . | D5 . D5 . F5 _ ~A5 . | G5 . D5 . . . . . | . . . . . . . . | . . . . . . . .
 A5 _ ~G#5 . A5 . F5 . | D5 . . . . . . . | G5 _ ~F#5 . G5 . E5 . | C#5 . . . . . . . | Bb4 . D5 . G5 _ _ . | A4 . D5 . F5 _ _ . | E5 . F#5 . E5 . C#5 . | D5 . . D5 . . . .
 . . D5 _ F5 _ A5 _ | ~G5 _ F5 _ D5 _ _ . | . . C5 _ E5 _ G5 _ | ~E5 _ D5 _ C5 _ _ . | Bb4 _ _ D5 F5 _ _ . | E5 _ _ D5 A4 _ _ . | C5 _ _ _ E5 _ _ . | G5 _ E5 _ C#5 _ _ .
 A5 _ ~G#5 . A5 . F5 . | D5 . . . . . . . | G5 _ ~F#5 . G5 . E5 . | C#5 . . . . . . . | Bb4 . D5 . G5 _ _ . | A4 . D5 . F5 _ _ . | E5 . F#5 . E5 . C#5 . | D5 . . D5 . . . .""",two="""
 . . . . . . . .|. . . . A4 . B4 .|C#5 . C#5 . E5 _ ~G4 .|F4 . D4 . . . . .|. . . . . . . .|. . . . Bb4 . D5 .|C#5 . E5 . G5 _ ~E5 .|F5 . D5 . . . . .
 . . . . . . . .|. . F4 . A4 . F4 .|. . . . . . . .|. . F4 . A4 . F4 .|. . . . . . . Bb4|. . . . . . . A4|G#4 . B4 . G4 . A4 .|A4 . . F4 . . . .
 D4 _ _ _ F4 _ _ .|. . . . . . . .|C4 _ _ _ E4 _ _ .|. . . . . . . .|. . . . . . F4 G4|. . . . . . . .|. . . . . . A4 G4|. . . . . . A4 .
 F5 _ ~E5 . F5 . D5 .|A4 . F4 . A4 . F4 .|E5 _ ~D#5 . E5 . C#5 .|A4 . F4 . A4 . F4 .|. . . . . . . Bb4|. . . . . . . A4|G#4 . B4 . G4 . A4 .|A4 . . A4 . . . ."""),
# No jazz in this one: plain chords, a straight beat. The tune reaches up, holds on, and comes down again without having got there.
'wait':dict(bpm=76,beats=4,grid=2,swing=.5,chords="""
 A:m F:add9 C:add9 G:sus,G:maj A:m F:add9 D:m7 E:sus,E:maj
 A:m F:add9 C:add9 G:maj F:add9 E:maj A:m A:m,G:maj
 F:add9 G:maj E:m7 A:m F:add9 G:maj C:add9 E:sus,E:maj
 A:m F:add9 C:add9 G:sus,G:maj F:add9 D:m7 A:m A:m""",one="""
 . C5 A5 _ _ G5 E5 _ | . C5 G5 _ _ F5 ~E5 _ | . . E5 D5 C5 _ G4 _ | C5 _ _ _ ~B4 _ _ . | . C5 A5 _ _ G5 A5 _ | . C5 A5 _ _ G5 F5 E5 | D5 _ _ F5 A5 _ G5 F5 | A4 _ B4 _ ~G#4 _ _ .
 . C5 A5 _ _ G5 E5 _ | . C5 G5 _ _ F5 E5 C5 | E5 _ . G5 _ E5 D5 C5 | ~D5 _ _ _ B4 _ . . | . A4 C5 _ F5 _ E5 C5 | B4 _ _ E5 ~G#5 _ _ . | ~A5 _ _ _ _ _ _ . | . . . . . E5 F5 G5
 A5 _ _ _ G5 _ F5 _ | ~G5 _ _ _ D5 _ . D5 | G5 _ _ E5 _ D5 B4 _ | ~C5 _ _ _ _ _ . . | . A4 C5 _ F5 _ A5 _ | ~B5 _ _ _ A5 G5 _ D5 | ~E5 _ _ _ _ _ _ . | . . . . B4 _ E5 _
 . C5 A5 _ _ G5 E5 _ | . C5 G5 _ _ F5 ~E5 _ | . . E5 D5 C5 _ G4 _ | C5 _ _ _ ~B4 _ _ . | . A4 C5 _ F5 _ E5 C5 | D5 _ _ F5 _ E5 D5 _ | ~C5 _ B4 _ ~A4 _ _ _ | _ _ . . . . . .""",two="""
 .|.|.|.|.|.|.|.
 .|.|.|. . . . . . G4 A4|.|.|. . . . E4 _ ~C5 _|A4 _ _ . . . . .
 F5 _ _ _ E5 _ C5 _|~D5 _ _ _ B4 _ . .|E5 _ _ B4 _ B4 G4 _|~A4 _ _ _ _ _ . .|.|D5 _ _ _ . . . .|G4 _ _ _ ~C5 _ _ .|.
 . . . . . . . C5|~A4 _ _ _ . . . .|. . . . . . . E4|~G4 _ _ _ . . . .|.|. . . . . . . .|A4 _ G4 _ ~E4 _ _ _|_ _ . . A4 _ ~C5 _"""),
}
for _s in SONGS.values():                             # a song is a whole number of 1024 samples, so the file has no silence where it loops
    _n=len(_s['chords'].split())*_s['beats']*60/_s['bpm']*R;_s['bpm']*=_n/(round(_n/1024)*1024)
Q={'maj9':[0,4,7,11,14],'m9':[0,3,7,10,14],'m7':[0,3,7,10],'m6':[0,3,7,9],'13':[0,4,10,14,21],'9':[0,4,7,10,14],'7':[0,4,7,10],'7b9':[0,4,7,10,13],'69':[0,4,7,9,14],'m':[0,3,7],'maj':[0,4,7],'add9':[0,4,7,14],'sus':[0,5,7]}
AVOID={'maj9':[5,8,10,1,3],'m9':[4,8,1,11,6],'m7':[4,8,1,11,6],'m6':[4,1,8,10],'13':[5,11,3,8,1],'9':[5,11,3,8,1],'7':[5,11],'7b9':[5,11,2],'69':[5,8,10,1,3],'m':[4,8,1,11,6],'maj':[5,8,10,1,3,6],'add9':[5,8,10,1,3,6],'sus':[3,4,1,6,8]}
def chords(s):
    out=[]
    for bar in s['chords'].split():
        c=[(SEMI[x[0]]+('#' in x.split(':')[0])-('b' in x.split(':')[0]),x.split(':')[1]) for x in bar.split(',')];out.append(c)
    return out
def chord_at(C,s,bar,beat):c=C[bar];return c[min(len(c)-1,int(beat/(s['beats']/len(c))))]
def when(s,step):                                    # seconds. The second half of every pair comes late when it swings
    k=step%2;return ((step-k)+(2*s['swing'] if k else 0))/s['grid']*60/s['bpm']
def notes(s,text):
    """[[step, steps, midi, joined], ...]"""
    n=s['beats']*s['grid'];bars=[b for l in text.strip().split('\n') for b in l.strip().strip('|').split('|')];out=[]
    for i,b in enumerate(bars):
        w=b.split();w=['.']*n if w==['.'] else w;assert len(w)==n,(i,len(w),b)
        for k,x in enumerate(w):
            if x=='.':hold=False
            elif x=='_':assert hold,(i,b);out[-1][1]+=1
            else:out.append([i*n+k,1,pitch(x.strip('~')),x[0]=='~']);hold=True
    return out,len(bars)
def score(d):
    os.makedirs(d,exist_ok=True)
    for name,s in SONGS.items():
        C=chords(s);n=s['beats']*s['grid'];sec=len(C)*s['beats']*60/s['bpm'];bad=[];job=dict(rate=R,seconds=sec,cats=[])
        for who in ('one','two'):
            N,bars=notes(s,s[who]);assert bars==len(C),(name,who,bars,len(C));lines=[]
            for st,ln,m,join in N:
                a=when(s,st);e=when(s,st+ln);r,q=chord_at(C,s,st//n,(st%n)/s['grid']);iv=(m-r)%12
                if iv in AVOID[q] and (ln/s['grid']>=.99 or st%n==0) :bad.append('bar %d %s over %s: %d'%(st//n+1,m,q,iv))
                short=(e-a)<.34
                nt=[a+.006*g.standard_normal(),(e-a)*(.80 if short else .93),m]
                if join and lines:p=lines[-1][-1];p[1]=nt[0]-p[0];lines[-1].append(nt)
                else:lines.append([nt])
            job['cats'].append(lines)
        json.dump(job,open(os.path.join(d,name+'.json'),'w'))
        N,_=notes(s,s['one']);M=[x[2] for x in N];print('%-6s %2d bars %5.1f s  %3d + %2d meows, %d..%d'%(name,len(C),sec,len(N),len(notes(s,s['two'])[0]),min(M),max(M)),'  clashes:',bad or 'none')
# ---------- the band ----------
class Mix:
    def __init__(s,sec):s.n=int(round(sec*R));s.dry=np.zeros((2,s.n));s.wet=np.zeros((2,s.n))
    def add(s,at,x,vol,pan=0.,room=.2):
        a=int(at*R)%s.n;L=np.cos((pan+1)*np.pi/4)*vol;Rr=np.sin((pan+1)*np.pi/4)*vol;k=0
        while k<len(x):
            m=min(len(x)-k,s.n-a);y=x[k:k+m];s.dry[0,a:a+m]+=y*L;s.dry[1,a:a+m]+=y*Rr;s.wet[0,a:a+m]+=y*L*room;s.wet[1,a:a+m]+=y*Rr*room;k+=m;a=0
def filt(x,lo=0,hi=1e9,o=4):
    F=np.fft.rfft(x);f=np.fft.rfftfreq(x.shape[-1],1/R);H=1/np.sqrt(1+(f/hi)**(2*o))
    if lo:H=H*np.sqrt(1-1/(1+(f/lo)**(2*o)))
    return np.fft.irfft(F*H,x.shape[-1])
def rel(n,d,r):t=np.arange(n)/R;e=np.ones(n);k=t>d;e[k]=np.exp(-(t[k]-d)/r);return t,e
_g={}
def string(m,bright):                                # a plucked nylon string: a burst of noise going round, losing a little of its edge each time
    if (m,bright) in _g:return _g[m,bright]
    f=hz(m);N=int(R/f-.5);n=int(1.9*R);x=filt(g.uniform(-1,1,N*4),0,bright,2)[:N];x-=x.mean();p=max(1,int(N*.17));x=x-np.roll(x,p);y=np.zeros(n+N+1);y[:N]=x;loss=.9965-.0011*max(0,(m-50)/12)
    i=N
    while i<n:
        k=min(N,n-i);prev=y[i-N:i-N+k];before=np.concatenate([[y[i-N-1] if i-N-1>=0 else 0],prev[:-1]]);y[i:i+k]=loss*(.62*prev+.38*before);i+=k
    q=(N+.38)*f/R;y=np.interp(np.arange(int(n/q)-2)*q,np.arange(len(y)),y)[:n-9]   # exactly in tune
    F=np.fft.rfft(y);w=np.fft.rfftfreq(len(y),1/R);body=1+1.2*np.exp(-((w-105)/28)**2)+.9*np.exp(-((w-215)/50)**2)+.4*np.exp(-((w-430)/90)**2)
    y=np.fft.irfft(F*body/(1+(w/4200)**2),len(y));y/=np.abs(y).max();_g[m,bright]=y;return y
def guitar(m,d,bright=1900):y=string(m,bright).copy();t,e=rel(len(y),d,.05);return (y*e)[:int((d+.4)*R)]
def bass(m,d):
    n=int((d+.3)*R);t,e=rel(n,d,.05);f=hz(m);x=0
    for k,a in enumerate([1,.6,.32,.17,.09,.05],1):x=x+a*np.sin(2*np.pi*f*k*(1+.0004*k*k)*t+.3*k)*np.exp(-t*(1.4+.9*k))
    x=x+.08*filt(g.standard_normal(n),0,800)*np.exp(-t/.012);return x*e*np.minimum(1,t/.006)*.6
def rhodes(m,d):
    n=int((d+.6)*R);t,e=rel(n,d,.14);f=hz(m);x=np.sin(2*np.pi*f*t+.75*np.sin(2*np.pi*f*t)*np.exp(-t*4))+.10*np.sin(2*np.pi*5.98*f*t)*np.exp(-t*22)+.25*np.sin(2*np.pi*2*f*t)*np.exp(-t*3)
    return x*e*np.minimum(1,t/.005)*np.exp(-t*1.3)*(1-.10*np.sin(2*np.pi*4.3*t))*.6
def pizz(m,d=.2):return string(m,1300)[:int(.55*R)]*np.exp(-np.arange(int(.55*R))/R*11)
def hum(m,d):                                        # soft held strings, far back
    n=int((d+.5)*R);t,e=rel(n,d,.2);x=0
    for k in (-.003,.0,.0035):
        for h in range(1,7):x=x+np.sin(2*np.pi*hz(m)*(1+k)*h*t+h*k*900)/h**1.7
    return filt(x*e*np.minimum(1,t/.4),0,1800,2)*.25
def kick(deep=48):t=np.arange(int(.3*R))/R;return np.sin(2*np.pi*np.cumsum(deep+75*np.exp(-t*38))/R)*np.exp(-t*13)*np.minimum(1,t/.002)
def snare():t=np.arange(int(.22*R))/R;x=filt(g.standard_normal(len(t)),900,5200,2);return x*np.exp(-t*24)*.8+.5*np.sin(2*np.pi*185*t)*np.exp(-t*32)
def rim():t=np.arange(int(.07*R))/R;return (np.sin(2*np.pi*1650*t)*.5+np.sin(2*np.pi*760*t))*np.exp(-t*75)*np.minimum(1,t/.001)*.7
def hat(d=.05):n=int(d*2.5*R);t=np.arange(n)/R;return filt(g.standard_normal(n),5200,10500,2)*np.exp(-t/d*2.2)*.7
def shake(d=.075):n=int(d*R);return filt(g.standard_normal(n),3400,8200,2)*np.sin(np.pi*np.linspace(0,1,n)**.7)
def brush(d=.2):n=int(d*R);return filt(g.standard_normal(n),700,3800,2)*np.sin(np.pi*np.linspace(0,1,n)**.55)*.8
def snap():t=np.arange(int(.12*R))/R;return filt(g.standard_normal(len(t)),1300,3300,3)*np.exp(-t*55)*1.6
# the rainy one plays nothing the others play
def thumb(m,d=1.6):                                  # a thumb piano: a steel tongue on a hollow box, a dull knock under the nail
    n=int(d*R);t=np.arange(n)/R;f=hz(m);x=np.sin(2*np.pi*f*t)*np.exp(-t*3.1)+.16*np.sin(2*np.pi*2*f*t)*np.exp(-t*6)+.07*np.sin(2*np.pi*5.4*f*t)*np.exp(-t*34)
    x=x+.22*filt(g.standard_normal(n),200,900,2)*np.exp(-t/.010)+.12*np.sin(2*np.pi*172*t)*np.exp(-t*30);return x*np.minimum(1,t/.0025)*np.clip((d-t)/.1,0,1)*.7
def warm(m,d):                                       # an old synthesiser with its filter nearly shut, opening and closing like breath
    n=int((d+1.1)*R);t,e=rel(n,d,.45);x=0
    for k,a in ((-.0045,.8),(.0005,1.),(.0052,.8)):
        ph=hz(m)*(1+k)*t+a*m;x=x+a*sum(np.sin(2*np.pi*h*ph)/h for h in range(1,10))
    a=filt(x,0,420,1);b=filt(x,0,1500,1);u=.5-.5*np.cos(2*np.pi*np.minimum(1,t/(d+.4)));return (a*(1-.55*u)+b*.55*u)*e*np.minimum(1,t/.5)*.22
def deep(m,d):                                       # felt more than heard, with just enough edge for small speakers
    n=int((d+.2)*R);t,e=rel(n,d,.06);x=np.sin(2*np.pi*hz(m)*t);x=np.tanh(1.9*x*(.72+.28*np.exp(-t*5)))+.10*np.sin(2*np.pi*3*hz(m)*t)*np.exp(-t*7);return filt(x*e*np.minimum(1,t/.012),0,700,1)*.55
def pulse(m,d):                                      # the little lead of a game console, played softly
    n=int((d+.25)*R);t,e=rel(n,d,.07);f=hz(m)*(1+.0045*np.sin(2*np.pi*5.2*t)*np.clip(t*2-.4,0,1));ph=np.cumsum(f)/R
    x=sum(np.sin(np.pi*h*.25)*2/(np.pi*h)*np.cos(2*np.pi*h*ph) for h in range(1,12));return filt(x*e*np.minimum(1,t/.02),0,2600,1)*.5
def thud():t=np.arange(int(.34*R))/R;return np.tanh(1.6*np.sin(2*np.pi*np.cumsum(43+58*np.exp(-t*30))/R)*np.exp(-t*10))*np.minimum(1,t/.004)*.8
def clap():
    t=np.arange(int(.30*R))/R;x=filt(g.standard_normal(len(t)),700,3600,2);e=sum(np.exp(-np.clip(t-a,0,9)*150)*(t>=a)*.6 for a in (0,.011,.021))+np.exp(-np.clip(t-.028,0,9)*19)*(t>=.028);return x*e*.6+.35*np.sin(2*np.pi*168*t)*np.exp(-t*26)
def tick():t=np.arange(int(.05*R))/R;return filt(g.standard_normal(len(t)),4200,8200,2)*np.exp(-t*95)*.8
def rain(n):
    """The user's own tap (audio/foley/tap_run.wav), thinned until it is rain on a roof. Laid in overlapping pieces that go round with the loop."""
    import wave
    w=wave.open(os.path.join(HERE,'..','game','audio','foley','tap_run.wav'));r0=w.getframerate();x=np.frombuffer(w.readframes(10**9),np.int16)/32768;x=np.interp(np.arange(0,len(x)-1,r0/R),np.arange(len(x)),x);x=filt(x,700,5200,1);x/=np.sqrt((x**2).mean())
    q=np.random.default_rng(12);out=np.zeros((2,n));L=int(2.4*R);k=int(round(n/(L/2)));win=np.sin(np.pi*np.arange(L)/L)
    for c in (0,1):
        for i in range(k):a=int(i*n/k);b=int(q.integers(0,len(x)-L));np.add.at(out[c],(a+np.arange(L))%n,x[b:b+L]*win*q.uniform(.8,1.15))
    return out
def low(r,top=43):
    m=r+36
    while m>top:m-=12
    while m<=top-12:m+=12
    return m
def voicing(r,q,lo=52):                              # no root: the bass has it
    o=[]
    for iv in Q[q][1:] if len(Q[q])>4 else Q[q]:
        m=r+iv
        while m<lo:m+=12
        while m>=lo+13:m-=12
        o.append(m)
    return sorted(set(o))
j=lambda s=.005:g.normal(0,s)
v=lambda a:a*(1+g.normal(0,.08))
def band(name,s,M):
    C=chords(s);b=60/s['bpm'];B=s['beats'];n=len(C)
    T=lambda bar,beat:bar*B*b+when(dict(s,grid=2),round(beat*2))      # swung eighths
    for i,c in enumerate(C):
        two=len(c)>1;c0=c[0];c1=c[-1];nx=C[(i+1)%n][0]
        if name=='sill':                             # thumb on 1 and 3, fingers around them, a two-bar pattern
            for beat,m in ((0,low(c0[0])),(1.5,low(c0[0]) if two else low(c0[0])+7),(2,low(c1[0]) if two else low(c0[0])+7),(3.5,low(nx[0]) )):
                M.add(T(i,beat)+j(),bass(m,(1.4 if beat in (0,2) else .42)*b),v(.42 if beat in (0,2) else .27),0,.05)
            for beat in ([0,1,2.5,3.5] if i%2==0 else [.5,1.5,2,3]):
                ch=chord_at(C,s,i,beat+.01) if beat<3.5 else nx;roll=0
                for m in voicing(*ch):M.add(T(i,beat)+roll+j(.003),guitar(m,.55*b if beat%1 else .8*b),v(.155),-.35,.25);roll+=.006
            for k in range(8):M.add(T(i,k/2)+j(.003),shake(),v(.060 if k%2 else .036),.45,.15)
            for beat in ([0,1.5,3] if i%2==0 else [1,2.5]):M.add(T(i,beat)+j(.003),rim(),v(.085),.25,.3)
            for beat in (0,1.5,2,3.5):M.add(T(i,beat),kick(),.17 if beat in (0,2) else .09,0,.03)
            if 16<=i<24:
                for m in voicing(*c0,60)[-3:]:M.add(i*B*b,hum(m,(2 if two else 4)*b),.05,.3,.5)
                if two:
                    for m in voicing(*c1,60)[-3:]:M.add((i*B+2)*b,hum(m,2*b),.05,.3,.5)
        elif name=='paws':
            soft=8<=i<12
            for beat,p in ((0,0),(1.75,0),(2.5,7),(3.5,12) if i%4==3 else (3.25,0)):
                r=low((c1 if two and beat>=2 else c0)[0]);M.add(i*B*b+when(s,round(beat*4))+j(.007),bass(r+(p if not two else 0),.6*b),v(.46),0,.04)
            for beat in ((0,2.5) if i%2==0 else (.5,2)):
                ch=chord_at(C,s,i,beat+.01)
                for q,m in enumerate(voicing(*ch)):M.add(i*B*b+when(s,round(beat*4))+.012+q*.004+j(.004),rhodes(m,1.35*b),v(.10),-.25+q*.12,.35)
            for beat in ((0,2.5) if i%2==0 else (0,.75,2.5)):M.add(i*B*b+when(s,round(beat*4)),kick(44),v(.34 if not soft else .2),0,.04)
            for beat in (1,3):M.add(i*B*b+beat*b+.014,snare() if not soft else snap(),v(.19 if not soft else .12),.05,.3)
            for k in range(8):M.add(i*B*b+when(s,k*2)+j(.004),hat(.04),v(.06 if k%2 else .04),.35,.1)
            if i%4==3:M.add(i*B*b+when(s,15),hat(.03),.04,.35,.1)
            if soft or i>=16:
                for k,m in enumerate(voicing(*c0,57)):M.add(i*B*b+when(s,4+k*2)+j(),guitar(m+0,.6*b,1500),v(.085),.4,.35)
        elif name=='nap':
            M.add(T(i,0)+j(),bass(low(c0[0]),1.9*b),v(.40),0,.06)
            if two:M.add(T(i,2)+j(),bass(low(c1[0]),.8*b),v(.32),0,.06)
            for beat in (1,2):
                ch=c1 if two and beat==2 else c0
                for q,m in enumerate(voicing(*ch)):M.add(T(i,beat)+q*.007+j(.006),rhodes(m,.85*b),v(.085 if beat==1 else .070),-.2+q*.1,.4)
            if i>=16:
                for k,m in enumerate((voicing(*c0,57)*2)[:6]):M.add(T(i,k/2)+j(.006),guitar(m,.7*b,1300),v(.080),.35,.4)
                for m in voicing(*c0,60)[-2:]:M.add(i*B*b,hum(m,(2 if two else 3)*b),.05,-.35,.6)
            M.add(T(i,0)+j(.006),brush(.30),v(.045),.2,.3)
            for beat in (1,2):M.add(T(i,beat)+j(.006),brush(.14),v(.055),.25,.3)
        elif name=='wait':
            lift=16<=i<24;bare=i<4 or i>=30             # it starts and ends with hardly anything but the thumbs and the rain
            S16=lambda k:(i*B+k/4+(.035 if k%2 else 0))*b
            for h,ch in enumerate(c):
                at=(i*B+h*2)*b;d=(2 if two else 4)*b
                for q,m in enumerate(voicing(*ch,51)):M.add(at,warm(m,d*.97),(.19 if lift else .15) if not bare else .10,(-.5,.5,0,.25)[q%4],.5)
                if not bare:
                    r=low(ch[0],41)
                    for k,ln,g_ in ([(0,1.35,.50),(6,.42,.30),(8,1.1,.46)] if not two else [(0,1.3,.50)]) if not lift else [(0,.9,.50),(3,.2,.24),(6,.4,.36),(8,.9,.46),(14,.4,.34)] if not two else [(0,.9,.50),(6,.4,.34)]:M.add(at+k/4*b+j(.003),deep(r+(12 if k==14 else 0),ln*b),v(g_*.72),0,.03)
            # the thumbs: one pattern that never quite sits on the beat, three over four
            for k in ((0,3,6,10,12) if i%2==0 else (0,3,6,9,12,14)):
                ch=chord_at(C,s,i,k/4+.01);V=voicing(*ch,64);m=V[(k*2//3+i)%len(V)]+(12 if k in (6,14) else 0);M.add(S16(k)+j(.006),thumb(m),v(.16 if k else .20),-.38 if k%4 else -.2,.42)
            if not bare:
                for k in ((0,7,10) if i%2==0 else (0,10,13)):M.add(S16(k)+j(.004),thud(),v(.30 if k in (0,10) else .18),0,.03)
                for k in (4,12):M.add(S16(k)+.016+j(.003),clap(),v(.17),.06,.4)     # a little late, like someone half asleep
                for k in range(0,16,2 if not lift else 1):M.add(S16(k)+j(.004),tick(),v(.075 if k%4==2 else .045 if k%2==0 else .026),.4,.12)
            if lift or i in (7,15,29):                                               # the small console answers when the cat lets go of a note
                V=voicing(*c1,72)
                for q,(k,ln) in enumerate(((10,.4),(12,.4),(14,.7)) if i%2 else ((14,.45),)):
                    for e_ in range(3):M.add(S16(k)+e_*.75*b,pulse(V[(q+i)%len(V)],ln*b),.075*.42**e_,(.55,-.5,.3)[e_],.5)
        else:                                        # tiptoes: short strings and finger snaps
            walk=low(c0[0]);third=walk+(3 if c0[1][0]=='m' and c0[1][:2]!='ma' else 4);w2=low(c1[0]) if two else walk+7
            line=[walk,third,w2,low(nx[0])+(1 if i%2 else -1)] if 16<=i<24 else [walk,None,w2,None]
            for k,m in enumerate(line):
                if m:M.add(T(i,k)+j(),bass(m,.75*b if 16<=i<24 else .35*b),v(.44),0,.06)
            for beat in ((1,3) if not 16<=i<24 else (1.5,3)):
                ch=chord_at(C,s,i,beat)
                for q,m in enumerate(voicing(*ch,57)):M.add(T(i,beat)+j(.003),pizz(m),v(.17),-.4+q*.1,.3)
            if 16<=i<24:
                for m in voicing(*c0,55):M.add(i*B*b,hum(m,3.6*b),.045,.3,.5)
            for beat in (1,3):M.add(T(i,beat)+j(.003),snap(),v(.12),.35,.4)
            for beat in (0,1,1.5,2,3,3.5):M.add(T(i,beat)+j(.004),brush(.11),v(.055 if beat%1==0 else .035),.15,.2)
            for beat in (0,2):M.add(T(i,beat),kick(),.13,0,.03)
def room(x,sec=.9,seed=3):                           # a small warm room, going round with the loop
    q=np.random.default_rng(seed);n=x.shape[1];t=np.arange(int(sec*2.2*R))/R;out=[]
    for c in (0,1):h=filt(q.standard_normal(len(t)),180,3800,2)*np.exp(-t/sec*4.6);h[:int(.012*R)]=0;h/=np.sqrt((h**2).sum());out.append(np.fft.irfft(np.fft.rfft(x[c])*np.fft.rfft(h,n),n))
    return np.array(out)
def loud(x):                                         # BS.1770, gated
    from numpy.fft import rfft,irfft,rfftfreq
    f=rfftfreq(x.shape[1],1/R);z=np.exp(2j*np.pi*f/R)**-1
    def bi(b,a):return (b[0]+b[1]*z+b[2]*z*z)/(a[0]+a[1]*z+a[2]*z*z)
    H=bi([1.5308412,-2.6509800,1.1690790],[1,-1.6636551,.7125954])*bi([1,-2,1],[1,-1.9891696,.9891990]);y=irfft(rfft(x)*H,x.shape[1])
    w=int(.4*R);p=np.array([(y[:,i:i+w]**2).mean(1).sum() for i in range(0,y.shape[1]-w,w//4)]);L=-.691+10*np.log10(p+1e-12);p=p[L>-70];L=L[L>-70];p=p[L>-.691+10*np.log10(p.mean())-10];return -.691+10*np.log10(p.mean())
CAT_DB=-3.0        # the cats against the band, in loudness. 0 = as loud as everybody else together
LEVEL=-17.          # LUFS of a finished song
def mix(d,out,only=None):
    import av;os.makedirs(out,exist_ok=True)
    for name,s in SONGS.items():
        if only and name!=only:continue
        sec=len(chords(s))*s['beats']*60/s['bpm'];M=Mix(sec);band(name,s,M);cats=Mix(sec)
        for i,(pan,vol,rm) in enumerate(((-.12,1.,.24),(.42,.72,.34)),1):
            x=np.fromfile(os.path.join(d,'%s_%d.f32'%(name,i)),'f4')[:M.n].astype('f8')
            if len(x)<M.n:x=np.pad(x,(0,M.n-len(x)))
            cats.add(0,x,vol,pan,rm)
        play=M.dry+room(M.wet);sing=cats.dry+room(cats.wet);sing*=10**((loud(play)+CAT_DB-loud(sing))/20)
        if name=='wait':play=play+rain(M.n)*np.sqrt((play**2).mean())*10**(-19/20)
        x=play+sing;x=np.array([filt(c,32,15000,1) for c in x])
        if name in ('paws','wait'):                           # an old tape: very slightly unsteady, the top worn off
            t=np.arange(M.n);w=2*np.pi/M.n;off=9*np.sin(w*round(sec*.55)*t)+3*np.sin(w*round(sec*3.1)*t+1);x=np.array([np.interp(t+off,np.arange(-64,M.n+64),np.concatenate([c[-64:],c,c[:64]])) for c in x]);x=np.array([filt(c,0,8500,1) for c in x])
        x*=10**((LEVEL-loud(x))/20);pk=np.abs(x).max()
        if pk>.8:x=np.where(np.abs(x)>.6,np.sign(x)*(.6+.25*np.tanh((np.abs(x)-.6)/.25)),x)
        p=os.path.join(out,name+'.ogg');q=av.open(p,'w');st=q.add_stream('libvorbis' if 'libvorbis' in av.codecs_available else 'vorbis',rate=R,layout='stereo');st.bit_rate=112000
        st.options={'strict':'experimental'};y=x.astype('f4');step=1024
        for i in range(0,y.shape[1],step):
            fr=av.AudioFrame.from_ndarray(np.ascontiguousarray(y[:,i:i+step]),format='fltp',layout='stereo');fr.sample_rate=R;fr.pts=i
            for pkt in st.encode(fr):q.mux(pkt)
        for pkt in st.encode(None):q.mux(pkt)
        q.close();print('%-6s %.2f s  %.1f LUFS, peak %.2f, %d kB'%(name,M.n/R,loud(x),np.abs(x).max(),os.path.getsize(p)//1024));np.save(os.path.join(d,name+'_mix.npy'),y);np.save(os.path.join(d,name+'_parts.npy'),np.array([play,sing],dtype='f4'))
if __name__=='__main__':
    if sys.argv[1]=='score':score(sys.argv[2])
    else:mix(sys.argv[2],sys.argv[3] if len(sys.argv)>3 else os.path.join(HERE,'..','game','audio','meow'),*sys.argv[4:5])
