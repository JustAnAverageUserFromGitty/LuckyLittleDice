"""F013: what holds you lets go. python -I tools/heights_sounds.py   (starts from tools/sources/cc0_metal, see SOURCES.md there)
Writes game/audio/shock/gives{,_b}.wav (the railing tears out: the loud one) and game/audio/gantry/{nut,plate_hangs,plate_off,plate_lands,loose}.wav.
Real metal on real metal, and what the game has already (all CC0). The blow is built like the ones in tools/scare_sound.py: at once, low and rough,
then metal that goes on tearing, then nothing but air."""
import os,wave,av,numpy as np
SR=32000; H=os.path.dirname(os.path.abspath(__file__)); S=os.path.join(H,'sources','cc0_metal'); G=os.path.join(H,'..','game','audio')
T=lambda s:np.arange(int(s*SR))/SR
def load(p):
    c=av.open(p); r=av.AudioResampler(format='flt',layout='mono',rate=SR); x=np.concatenate([q.to_ndarray().ravel() for f in c.decode(c.streams.audio[0]) for q in r.resample(f)]); return x/(np.abs(x).max()+1e-9)
cc=lambda n:load(os.path.join(S,n+'.ogg')); own=lambda n:load(os.path.join(G,n+'.wav'))
def band(x,lo,hi): f=np.fft.rfftfreq(len(x),1/SR)+1e-9; return np.fft.irfft(np.fft.rfft(x)/np.sqrt((1+(lo/f)**6)*(1+(f/hi)**6)),len(x))
norm=lambda x:x/(np.abs(x).max()+1e-9)
def slow(x,k): return np.interp(np.arange(0,len(x)-1,k),np.arange(len(x)),x)
def start(x,k=.2): return x[max(0,int(np.argmax(np.abs(x)>k))-40):]
def at(x,late,s): n=int(s*SR); x=np.concatenate([np.zeros(int(late*SR)),x])[:n]; return np.pad(x,(0,n-len(x)))
def drop(s,a,b,d): t=T(s); f=b+(a-b)*np.exp(-t/.06); return np.sin(2*np.pi*np.cumsum(f)/SR)*np.exp(-t/d)
def far(x,s,hi,size,seed=1):
    n=int(s*SR); r=np.random.default_rng(seed); ir=band(r.standard_normal(n),80,hi)*np.exp(-T(s)[:n]/size); ir/=np.sqrt((ir**2).sum()); y=band(at(x,0,s),50,hi)
    return y+.5*np.fft.irfft(np.fft.rfft(y,2*n)*np.fft.rfft(ir,2*n))[:n]
def save(n,x,peak,out=.06):
    x=np.atleast_2d(x); x=x/np.abs(x).max()*peak; k=int(out*SR); x[:,-k:]*=np.linspace(1,0,k)
    with wave.open(os.path.join(G,n+'.wav'),'wb') as w: w.setnchannels(len(x)); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x.T.reshape(-1)*32767).astype('<i2').tobytes())
    m=x.mean(0); h=int(.4*SR); print(f'{n:20s} {x.shape[1]/SR:.2f}s loudest .4s {20*np.log10(max(np.sqrt((m[i:i+h]**2).mean()) for i in range(0,max(1,len(m)-h),h//4))+1e-9):.1f} dB')
def gives(blows,tear,speed,low,seed):
    s=1.9; t=T(s); r=np.random.default_rng(seed)
    b=sum(g*at(start(slow(cc(n),k)),late,s) for n,k,g,late in blows)
    b=np.tanh(norm(b)*3.6)*np.where(t<.30,1.,np.exp(-(t-.30)/.32))
    c=np.concatenate([slow(own(n),speed) for n in tear]); c=band(at(norm(c),.015,s),240,6000); c=np.tanh(norm(c)*5.)*np.clip(t/.03,0,1)*np.where(t<.62,1.,np.exp(-(t-.62)/.10))
    shake=.45+.55*(.5+.5*np.sin(2*np.pi*np.cumsum(np.interp(t,np.arange(0,s+.05,.05),r.uniform(48,88,len(np.arange(0,s+.05,.05)))))/SR)); c*=np.where(t<.03,1.,shake)
    air=band(r.standard_normal(len(t)),260,2400); air=norm(air)*np.clip((t-.35)/.75,0,1)**1.6*np.clip((s-t)/.25,0,1)
    out=[]
    for e in (0,1): out.append(np.tanh((.75*np.tanh(2.6*drop(s,150,low,.34))+1.0*np.roll(b,e*13)+.85*np.roll(c,(1-e)*19)+.55*np.roll(air,e*700))*1.9))
    return np.array(out)
save('shock/gives',gives([('metal_slam_01',.72,1.,0),('metal_hit_03',.6,.8,.0),('metal_falling_01',.8,.7,.16)],['gantry/creak2','gantry/creak0'],2.1,36,3),.97)
save('shock/gives_b',gives([('metal_slam_01',.6,1.,0),('metal_hit_05',.55,.8,.0),('metal_falling_02',.8,.7,.14)],['gantry/creak4','gantry/creak3'],1.9,40,8),.97)
save('gantry/nut',at(start(slow(cc('metal_hit_01'),1.7)),0,.5)*np.exp(-T(.5)/.09),.4)
save('gantry/plate_hangs',.9*at(start(slow(cc('metal_slam_01'),.85)),0,2.4)*np.exp(-T(2.4)/.5)+.6*at(norm(slow(own('gantry/creak1'),.9)),.10,2.4)+.35*at(norm(slow(own('gantry/creak4'),1.1)),1.15,2.4),.9)
save('gantry/plate_off',at(start(slow(cc('metal_spring_01'),1.1)),0,.9)*np.exp(-T(.9)/.14)+.5*at(norm(slow(own('gantry/creak3'),1.7)),0,.9)*np.exp(-T(.9)/.2),.6)
save('gantry/plate_lands',far(start(slow(cc('metal_sheet_01'),.8))+at(start(slow(cc('metal_falling_02'),.9)),.22,len(start(slow(cc('metal_sheet_01'),.8)))/SR)*.7,3.6,1500,.7),.8,.8)
save('gantry/loose',at(norm(own('shaft/whip')),0,1.2)+.4*at(norm(own('gantry/open0')),0,1.2),.7)
