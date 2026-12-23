"""Cuts the sounds of F031 (the shop at night) out of CC0 recordings from Freesound. Which recording is which: docs/audio-sources.md.
   python -I tools/shop_sounds.py FOLDER        FOLDER/<number>.ogg, or FOLDER/<number>/<number>.ogg
The clerk has no voice. What it screams with is a roll of packing tape, pulled off fast, and its own motor, both slowed down."""
import sys,os,wave,av,numpy as np
SR=44100
SRC=sys.argv[1]
OUT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','game','audio','shop')
os.makedirs(OUT,exist_ok=True)
kept={}
def load(n):
    if n not in kept:
        p=os.path.join(SRC,f'{n}.ogg'); p=p if os.path.exists(p) else os.path.join(SRC,str(n),f'{n}.ogg')
        c=av.open(p); r=av.AudioResampler('flt','mono',SR); out=[]
        for f in c.decode(audio=0):
            for g in r.resample(f): out.append(g.to_ndarray()[0])
        kept[n]=np.concatenate(out)
    return kept[n]
def band(x,lo=0.,hi=0.):
    f=np.fft.rfft(x); w=np.fft.rfftfreq(len(x),1/SR); g=np.ones_like(w)
    if lo: g*=1/(1+(lo/np.maximum(w,1e-3))**6)**.5
    if hi: g*=1/(1+(w/hi)**6)**.5
    return np.fft.irfft(f*g,len(x))
def cut(n,a,b): return load(n)[int(a*SR):int(b*SR)].copy()
def pace(x,k): return np.interp(np.arange(0,len(x)-1,k),np.arange(len(x)),x)          # k<1: slower and deeper
def loop(x,over=.6):
    k=int(over*SR); u=np.linspace(0,1,k); y=x[k:].copy(); y[-k:]=y[-k:]*np.sqrt(1-u)+x[:k]*np.sqrt(u); return y
def level(x,to=-20.):
    k=int(.35*SR); e=np.sqrt(np.convolve(x**2,np.ones(k)/k,'same'))+1e-5; return x*(10**(to/20)/e)**.7
def save(name,x,peak=-3.,fade=(.004,.05)):
    x=x-x.mean(); a,b=int(fade[0]*SR),int(fade[1]*SR)
    if a: x[:a]*=np.linspace(0,1,a)
    if b: x[-b:]*=np.linspace(1,0,b)**1.5
    x=x/max(1e-9,np.abs(x).max())*10**(peak/20)
    with wave.open(os.path.join(OUT,name+'.wav'),'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x*32767).astype('<i2').tobytes())
    print(name,f'{len(x)/SR:.2f}s',end=' ')
def hits(n,many,apart,lo=0.,step=.01):     # the clearest knocks in a recording, well apart from each other
    x=band(load(n),lo) if lo else load(n); h=int(step*SR); e=np.abs(x[:len(x)//h*h]).reshape(-1,h).max(1); out=[]
    for k in np.argsort(-e):
        if all(abs(k-j)*step>apart for j in out): out.append(k)
        if len(out)==many: break
    return sorted(k*step for k in out)
# its motor: one short turn for every movement, and a long one
for i,(a,b) in enumerate([(.24,.52),(1.0,1.24),(4.23,4.62),(5.05,5.32),(8.22,8.46),(12.22,12.60)]): save(f'servo{i}',pace(cut(160719,a,b),.86),-5.,(.012,.07))
save('servo_long',pace(cut(160719,2.25,3.35),.72),-5.,(.05,.25))
save('hum',loop(level(band(cut(520514,.3,12.),90.,3600.)),1.),-12.,(0,0))
# joints: plastic on plastic
for i,a in enumerate(hits(514587,6,1.2,300.)): save(f'joint{i}',cut(514587,a-.05,a+.42),-6.,(.008,.12))
for i,(a,b) in enumerate([(.20,.86),(1.68,2.42),(3.05,3.84)]): save(f'wind{i}',cut(171233,a,b),-4.,(.01,.05))
save('unwinds',cut(376195,2.0,6.6),-6.,(.01,.4))
x=cut(376195,2.0,8.0); k=np.linspace(1.,.28,len(x)); at=np.cumsum(k); save('runs_down',np.interp(at[at<len(x)-1],np.arange(len(x)),x),-7.,(.05,.2))
save('ratchet',pace(cut(376195,.8,2.3),1.5),-3.,(.004,.05))
# the parcel
for i,(a,b) in enumerate([(.10,1.05),(1.62,2.6),(4.05,4.95)]): save(f'paper{i}',cut(344433,a,b),-6.,(.02,.2))
save('card0',cut(364740,.12,.60),-6.); save('card1',cut(459447,.05,.75),-6.); save('card2',cut(364740,.34,.95),-8.); save('card3',cut(459447,.55,1.6),-9.)
save('tape0',cut(383869,2.2,3.0),-5.,(.01,.15)); save('tape1',cut(383869,3.1,3.9),-5.,(.01,.2)); save('tape2',cut(383869,3.92,4.75),-3.,(.004,.2))
for i,a in enumerate(hits(577888,4,2.)): save(f'hanger{i}',cut(577888,a-.06,a+.8),-5.,(.006,.3))
save('bell',cut(57743,0.,4.2),-6.,(.002,1.6))
save('shutter',cut(617980,1.0,6.0),-4.,(.2,.3)); save('slam',cut(617980,8.05,9.3),-1.5,(.004,.5)); save('slam_far',band(cut(617980,11.2,12.4),0,1800.),-5.,(.004,.4))
# the scream: tape at a third of its pace, over the motor at a half, over the tape itself
a=pace(cut(383869,3.92,4.75),.36); b=pace(cut(160719,2.25,3.35),.42); c=pace(cut(383869,3.92,4.95),.62); L=max(len(a),len(b),len(c)); mix=np.zeros(L)
for y,g in [(a,1.),(b,.7),(c,.8)]: mix[:len(y)]+=g*y/np.abs(y).max()
save('scream',np.tanh(mix*1.9),-1.5,(.003,.5))
a=pace(cut(383869,2.85,3.75),.5); b=pace(cut(160719,4.2,5.3),.5); L=max(len(a),len(b)); mix=np.zeros(L)
for y,g in [(a,1.),(b,.8)]: mix[:len(y)]+=g*y/np.abs(y).max()
save('scream2',np.tanh(mix*1.8),-2.,(.004,.4))
# hard feet: one flat knock of its shoe, one click of the joint above it
for i,(a,b) in enumerate(zip(hits(577888,8,1.)[:5],hits(514587,6,1.2,300.)[:5])):
    n=int(.22*SR); x=band(pace(cut(364740,.17,.45),[.62,.66,.58,.70,.64][i]),0,1500.)[:n]; y=band(cut(514587,b-.01,b+.21),900.)[:n]; z=np.zeros(n); z[:len(x)]+=x/np.abs(x).max(); d=int(.035*SR); z[d:d+len(y)-d]+=.30*y[:len(y)-d]/np.abs(y).max()
    save(f'step{i}',z,-4.,(.002,.09))
print()
