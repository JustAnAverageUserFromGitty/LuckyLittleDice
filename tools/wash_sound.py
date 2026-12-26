"""Cuts the sounds of F007 (the laundry cellar) out of CC0 recordings from Freesound. Which recording is which: tools/sources/cc0_freesound/SOURCES.md.
   python -I tools/wash_sound.py FOLDER        FOLDER/<number>/<number>.ogg
The knock in the drum ("tock") is made here from nothing: a knuckle, and the notes a steel drum rings with."""
import sys,os,numpy as np
here=os.path.dirname(os.path.abspath(__file__)); src=open(os.path.join(here,'honey_sound.py'),encoding='utf8').read()
exec(src[:src.index("save('hives'")].replace("'audio','honey'","'audio','wash'"))
rng=np.random.default_rng(7)
norm=lambda x:x/max(1e-9,np.abs(x).max())
def swell(x,k): return x*np.linspace(0,1,len(x))**k
def fall(x,k): return x*np.exp(-np.arange(len(x))/SR*k)
def glide(x,a,b):                                  # speed from a to b
    k=np.linspace(a,b,int(len(x)*2/(a+b))); return np.interp(np.minimum(np.cumsum(k),len(x)-1),np.arange(len(x)),x)
def drum(secs,base=1.,ring=9.,hard=1.):
    n=int(secs*SR); T=np.arange(n)/SR; x=np.zeros(n)
    for f,a,d in ((118,1.,.8),(174,.8,1.),(263,.55,1.3),(411,.42,1.7),(589,.30,2.2),(842,.2,3.),(1193,.13,4.2),(1710,.07,6.)): x+=a*np.sin(2*np.pi*f*base*(1+rng.uniform(-.01,.01))*T+rng.uniform(0,6))*np.exp(-T*ring*d)
    k=band(rng.normal(0,1,n),500,5200)*np.exp(-T*230)
    return norm(x)+hard*.7*norm(k)
for i,(b,h) in enumerate(((1.,1.),(.965,.8),(1.03,1.1),(.985,.9))): save('tock%d'%i,drum(.62,b,9.,h),-2.,(.0005,.2))
save('room',loop(level(cut(151666,1,26),-20.)),-9.,(0,0))
save('wash',loop(level(cut(702856,11,19),-20.)),-7.,(0,0))
save('spin',loop(cut(423267,1,15)),-5.,(0,0))
save('stops',glide(cut(423267,1,11),1.,.22)*np.linspace(1,0,len(glide(cut(423267,1,11),1.,.22)))**.7,-6.,(.05,.6))
up=glide(cut(423267,1,9),.35,1.75); save('howl',swell(up,.8),-2.,(.05,.02))
save('door0',cut(517063,0,1.),-4.,(.001,.3)); save('door1',cut(616287,.30,1.2),-5.,(.001,.3)); save('opens',cut(616287,1.28,1.95),-6.,(.002,.2))
for i,(n,p) in enumerate(((131364,1.),(131357,1.1),(131364,.86))): x=pace(cut(n,0,1.3),p); save('bang%d'%i,np.tanh(1.6*norm(x[:SR])),-1.5,(.001,.35))
save('walks',np.tanh(1.5*norm(np.concatenate([pace(cut(131364,0,.42),q) for q in (.9,1.,.95,1.08,1.,1.15,1.1,1.25)]))),-2.,(.002,.1))
for i,(a,b) in enumerate(((1.15,2.5),(3.85,5.3),(5.3,6.9))): x=cut(518474,a,b); save('wring%d'%i,np.tanh(3.4*x/np.percentile(np.abs(x),97)*.55),-2.,(.01,.3))          # driven: the drops are loud, the cloth is not
save('thwack',cut(679391,.34,1.),-2.,(.0005,.3))
save('gurgle',level(cut(184304,10.8,19.5),-19.),-3.,(.05,.5)); save('glug',cut(529300,1.1,1.8),-4.,(.01,.2))
save('fills',loop(level(cut(608715,2,20),-20.)),-6.,(0,0))
n=int(1.4*SR); T=np.arange(n)/SR
boom=sum(np.sin(2*np.pi*np.cumsum(f*np.exp(-T*2.6)+20)/SR)*np.exp(-T*d) for f,d in ((92,3.4),(150,5.5)))
click=band(rng.normal(0,1,n),250,3800)*np.exp(-T*42)
save('main',norm(boom)*.8+norm(click)+.35*drum(1.4,.5,5.,0.),-2.,(.001,.6))                    # the big switch, one room further
cage=sum(np.pad(fall(band(rng.normal(0,1,int(.12*SR)),1700,7600),40),(int(q*SR),n-int(q*SR)-int(.12*SR)))*a for q,a in zip(np.cumsum(rng.uniform(.012,.07,16)),np.linspace(1,.25,16)))
save('cage',norm(cage)+.4*norm(np.tanh(3*drum(1.4,1.9,12.,.5))),-3.,(.001,.5))
x=np.concatenate([cut(518474,2.6,3.8),cut(518474,.4,1.2)]); save('drags',np.tanh(1.7*x/np.percentile(np.abs(x),97)),-3.,(.1,.4))
# The hit: a drum somebody is thrown into. Steel, a wet weight, and the lock.
OUT=os.path.join(here,'..','game','audio','shock')
m=int(2.4*SR); fit=lambda x:np.pad(x,(0,max(0,m-len(x))))[:m]
for i,p in enumerate((1.,.88,1.1)):
    x=1.2*norm(fit(boom))+1.1*norm(fit(drum(2.4,.62*p,3.2,1.2)))+.9*norm(fit(pace(cut(131364,0,1.36),p)))+.7*norm(fit(pace(cut(679391,.34,1.3),p*.8)))+.35*norm(fit(fall(pace(cut(423267,2,7),1.5*p),2.6)))
    save('drum'+('','_b','_c')[i],np.tanh(2.1*norm(x)),-.5,(.0005,1.1))
print()
