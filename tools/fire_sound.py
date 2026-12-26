"""Cuts the sounds of F081 (fire) out of CC0 recordings from Freesound. Which recording is which: docs/audio-sources.md.
   python -I tools/fire_sound.py FOLDER        FOLDER/<number>/<number>.ogg"""
import sys,os,numpy as np
here=os.path.dirname(os.path.abspath(__file__)); src=open(os.path.join(here,'honey_sound.py'),encoding='utf8').read()
exec(src[:src.index("save('hives'")].replace("'audio','honey'","'audio','fire'"))
rng=np.random.default_rng(81)
def swell(x,k): return x*np.linspace(0,1,len(x))**k
def fall(x,k): return x*np.exp(-np.arange(len(x))/SR*k)
save('chirp',cut(369848,0,.24),-7.,(.002,.03))
save('alarm',cut(369848,0,16),-5.,(0,0))
save('roar',loop(level(cut(196619,3,16))),-3.,(0,0))
save('crackle',loop(level(cut(483313,2,14))),-6.,(0,0))
save('machine',loop(level(cut(412192,.2,4.6)),.5),-9.,(0,0))
save('ice',cut(384406,0,5.2),-5.,(.02,.4)); save('ice_falls',cut(320722,.2,2.6),-5.,(.01,.8))
roar=level(cut(196619,8,14)); n=len(roar); T=np.arange(n)/SR
boom=sum(np.sin(2*np.pi*np.cumsum(f*np.exp(-T*2.2)+18)/SR)*np.exp(-T*d) for f,d in ((85,3.2),(140,5.)))
crack=band(rng.normal(0,1,n),300,9000)*np.exp(-T*14)
norm=lambda x:x/np.abs(x).max()
save('burst',np.tanh(1.7*(norm(boom)+.8*norm(crack)+.9*norm(fall(band(roar,60,9000),1.1)))),-1.,(.001,.8))
# Air that is drawn in: the roar backwards and thin
save('draws',swell(band(roar[::-1][:int(3.4*SR)],180,2600),1.6),-6.,(.2,.05))
save('sizzle',band(rng.normal(0,1,int(.7*SR)),2500,11000)*np.exp(-np.arange(int(.7*SR))/SR*6),-13.,(.01,.2))
save('door',mix(1.2,(boom[:int(.5*SR)],0,1.),(pace(cut(482766,.5,1.2),.6),.04,.7)),-4.,(.002,.4))
OUT=os.path.join(here,'..','game','audio','shock')
for i,(p,k) in enumerate(((1.,1.),(.9,.7),(1.1,1.3))):
    r=pace(level(cut(196619,6+3*i,10.5+3*i)),p); m=len(r); fit=lambda x:x[:m] if m<=n else np.pad(x,(0,m-n))
    x=norm(r*(1+k*np.exp(-np.arange(m)/SR*3)))+1.1*norm(fit(boom))+.6*norm(fit(crack))
    save('draft'+('','_b','_c')[i],np.concatenate([swell(norm(band(r[::-1][:int(.12*SR)],200,5000)),2)*.4,np.tanh(2.2*x)]),-.5,(.002,1.4))
print()
