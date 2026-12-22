"""Mix the trailer's dedicated stereo stems. All times in seconds."""
from pathlib import Path
import numpy as np, av, wave
D=Path('.wipe-check/core/trailer')
SR=48000
rng=np.random.default_rng(488)
def samples(t):return round(t*SR)
def time(s):return np.arange(samples(s))/SR
def source(p):
    with av.open(str(p)) as c:
        res=av.AudioResampler(format='fltp',layout='stereo',rate=SR)
        frames=[q.to_ndarray() for f in c.decode(audio=0) for q in res.resample(f)]
        frames.extend(q.to_ndarray() for q in res.resample(None))
    return np.concatenate(frames,axis=1).T
def speed(x,v):
    if v==1:return x
    return np.stack([np.interp(np.arange(0,len(x)-1,v),np.arange(len(x)),a) for a in x.T],axis=1)
def stereo(x):
    return np.stack([x,x],axis=1) if x.ndim==1 else x
mix=np.zeros((SR*90,2))
def add(start,x,db,duration=100,rate=1,attack=.006,tail=.06,pan=0,track=mix):
    k=samples(start)
    x=speed(stereo(x),rate)[:min(len(track)-k,samples(duration))]
    t=np.arange(len(x))/SR
    env=np.clip(t/attack,0,1)*np.clip((len(x)/SR-t)/tail,0,1)
    y=x*env[:,None]
    y*=10**(db/20)/max(.0001,np.max(abs(y)))
    track[k:k+len(y)]+=y*np.sqrt([1-pan,1+pan])
def kit(name,t,db=-20,rate=1):add(t,source('game/audio/kit/'+name+'.wav'),db,.95,rate)
def metal(name,t,db,dur=10,rate=1,pan=0):
    add(t,source('game/audio/shaft/'+name+'.wav'),db,min(80-t,dur),rate,.03,.16,pan)
def filterband(x,lo,hi):
    f=np.fft.rfftfreq(len(x),1/SR)
    return np.fft.irfft(np.fft.rfft(x)*np.minimum(1,(f/lo)**2)*np.minimum(1,(hi/(1+f))**4),n=len(x))
def spoken(i,start,rate,db=-9):
    x=speed(source(D/('v%d.wav'%i)),rate).mean(axis=1)
    x=x[np.where(abs(x)>.012)[0][0]:]
    add(start,x,db,attack=.003)
    if i==1:add(start+.08,x,-24,rate=.96,pan=-.4)
    k=samples(start)
    duck[k:k+len(x)]=.49
def waveout(p,x,sr=SR):
    with wave.open(str(p),'wb') as w:
        w.setparams((x.shape[1],2,sr,len(x),'NONE','NONE'))
        w.writeframes((x.clip(-1,1)*32767).astype('<i2').tobytes())
# Jazz stays at the original 132 BPM. End with a single stopped downbeat.
cat=source('docs/core/cats/original_loops/table_with_cat.wav')
music=np.zeros_like(mix)
duck=np.ones(len(mix))
for i,t,r in [(0,1.04,1.02),(1,3.27,1.38),(2,6.49,1.02),(3,8.2,1.01),(4,10.2,1.23),(5,12.22,1.06),(7,16.25,1.18),(8,18.19,1.03)]:spoken(i,t,r)
# Two short pitched, breathy yips for Biscuit.
for start,f0 in [(14.42,368),(14.81,423)]:
    t=time(.31)
    ph=np.cumsum(f0*(1+.35*np.sin(21*t)-.78*t))*2*np.pi/SR
    bark=np.tanh(sum(np.sin(k*ph)*np.exp(-k/4) for k in range(1,11))+rng.normal(0,.14,len(t)))
    add(start,filterband(bark,470,3200)*np.exp(-t*9),-14,attack=.047,tail=.1)
for j in range(5):kit("button_click_01",8.18+2*j,-24,1+j*.095)
for t,name,v in [(3.17,"pickup_02",1.3),(18.17,"achievement",1.12),(21.4,"unlock",1.18),(22.83,"achievement",1.3),(24.75,"pickup_02",1),(26.58,"button_click_01",1),(27.4,"pickup_02",1.12),(32.7,"victory",1.4),(33.87,"button_click_01",1),(36.28,"back_click",1)]:kit(name,t,-19,v)
for j in range(4):kit('voting_countdown_tick',28.43+j*.235,-21,1.+.12*j)
for t in [20.,31.18]:
    for j in range(6):kit('button_click_01',t+.09*j,-22-j*.8,rng.uniform(.65,1.2))
add(0,np.tile(cat,(2,1)),-8,38.636,tail=.005,track=music)
env=np.interp(np.arange(len(duck)),np.arange(0,len(duck),480),duck[::480])
for j in [4800,2400,1200,600]:env=(env+np.roll(env,j)+np.roll(env,-j))/3
assert not np.any(music[samples(38.64):])
mix+=music*env[:,None]
# Out of tune by a breath. A low C, a falling semitone and a response a fifth away.
notes={p.stem.split('_')[1]:source(p) for p in [*D.glob('susvib*.wav'),*D.glob('trem*.wav')]}
for t,key,r,l,g,pan in [(40.05,'C1',1,7,-11,-.14),(45.3,'B1',.5,7,-13,.2),(49.8,'D2',.665,6,-15,-.35),(52,'C1',.994,6.8,-12,0),(56.45,'A2',.5,5.3,-16,.2),(60.9,'B1',.5,6,-12,.15),(63.5,'C1',1,6,-12,-.3),(66,'D2',.5,8,-12,.18),(68.33,'G1',1,7,-19,-.3),(71.8,'C1',1,8.2,-10,.1),(73.3,'F2',.94,6.7,-16,.4),(75.35,'G1',.7,4.65,-15,-.2)]:
    add(t,notes[key],g,l,r,.6,.82,pan)
for event in [('air',42.9,-25,6),('deep0',44.94,-18,6),('wince0',49.3,-20),('grab',50.76,-21),('strain',55,-24,4),('shout',59.7,-17,.47,1.38),('air',65.8,-24,14),('mech0',66.7,-18,6),('motor',69,-20),('taut',70.3,-17),('line',71.45,-17),('brake',72.2,-15),('strain',73,-17),('grab',74.6,-13),('rise',74.8,-16),('grab',76,-14),('whip',78.9,-15)]:metal(*event)
# Let the three in-game paper cues cut through as Pip's hand closes.
for t,r in [(58.9,.98),(59.05,.92),(59.31,.79)]:
    add(t,source(D/'paper_tick.wav'),-20,rate=r,pan=-.18)
add(59.69,source(D/'paper_peel.wav'),-16,.72,.8,.018,.035)
add(60.365,source(D/'paper_snap.wav'),-11,.085,.98,.002,.012)
mix[samples(60.45):samples(60.92)]=0
# Same call and spacing as f014._tighten. The return comes from far below.
call=source('game/audio/shaft/shout.wav').mean(axis=1)
deep=filterband(call,65,1120)
mix[SR*74:SR*80]*=np.interp(time(6),[0,.36,.52,1.9,2.6,3.55,4.9,5.7,5.98,6],
                            [1,.66,.22,.25,.09,.12,.16,.45,.68,0])[:,None]
add(74.55,call,-8,4,pan=-.08)
add(74.83,deep,-20,2.85,.69,.04,.61,.55)
add(75.26,deep,-24,2.35,.49,.15,.7,-.52)
add(76.68,deep[:samples(.89)][::-1],-23,1.02,.84,.6,.04,.32)
add(77.70,call,-8,2.3,.94,.006,.055,.08)
add(77.76,deep,-15,2.24,.68,.04,.07,-.24)
add(78.21,deep,-22,1.79,.48,.19,.025,.52)
mix[samples(80):]=0
laugh=source(D/'laugh.wav')
for delay,db,rate,pan,dur in [(0,-10,.746,0,6.5),(.085,-19,.56,.28,6.3),(.28,-21,.741,-.44,6.6),(.53,-24,.739,.55,6.85),(.83,-27,.74,-.6,6.9),(1.2,-30,.745,.45,7.1),(1.58,-34,.735,-.4,7.1)]:
    add(81.08+delay,laugh,db,dur,rate,.05,1.28,pan)
mix=np.tanh(mix*1.32)*.93
assert not np.any(mix[SR*80:SR*81]) and not np.any(mix[samples(38.64):samples(40)])
print('peak dBFS',20*np.log10(abs(mix).max()),'RMS dBFS',10*np.log10(np.mean(mix**2)))
waveout(D/'mix-v2.wav',mix)
for j,(a,b) in enumerate([(58,62),(73,81),(75,89)]):
    waveout(D/('check%d.wav'%j),mix[SR*a:SR*b:4].mean(axis=1)[:,None],12000)
