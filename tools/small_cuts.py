"""New sounds out of sounds that are already in the game (CC0 or our own, docs/audio-sources.md), nothing from outside.
   python tools/small_cuts.py
place/bark      one bark out of place/dog0 (our own, tools/place_sound.py), so that it can be given a rhythm (F065)
shop/topple     a dummy that falls flat: hollow plastic (shop/joint*, CC0), under it the thump of a trunk on boards (theatre/trunk)
shop/hand_drops a plastic hand that falls off, hits the boards, turns over and lies still (shop/joint*)"""
import os,wave,numpy as np
A=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','game','audio')
SR=44100
def load(n):
    with wave.open(os.path.join(A,n+'.wav')) as w:
        x=np.frombuffer(w.readframes(w.getnframes()),'<i2').astype(float)/32768; c,f=w.getnchannels(),w.getframerate()
    x=x.reshape(-1,c).mean(1); return np.interp(np.arange(0,len(x)-1,f/SR),np.arange(len(x)),x)
def pace(x,k): return np.interp(np.arange(0,len(x)-1,k),np.arange(len(x)),x)
def band(x,lo=0.,hi=0.):
    f=np.fft.rfft(x); w=np.fft.rfftfreq(len(x),1/SR); g=np.ones_like(w)
    if lo: g*=1/(1+(lo/np.maximum(w,1e-3))**6)**.5
    if hi: g*=1/(1+(w/hi)**6)**.5
    return np.fft.irfft(f*g,len(x))
def lay(out,x,at,db):
    a=int(at*SR); x=x[:len(out)-a]; out[a:a+len(x)]+=x*10**(db/20)
def one(x): return x/max(1e-9,np.abs(x).max())
def save(n,x,peak,fade=.05):
    x=x-x.mean(); a,b=int(.003*SR),int(fade*SR); x[:a]*=np.linspace(0,1,a); x[-b:]*=np.linspace(1,0,b)**1.5; x=one(x)*10**(peak/20)
    with wave.open(os.path.join(A,n+'.wav'),'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x*32767).astype('<i2').tobytes())
    print(n,f'{len(x)/SR:.2f}s')
save('place/bark',load('place/dog0')[int(.345*SR):int(1.10*SR)],-4.,.3)
r=np.random.default_rng(5)
j=[one(load(f'shop/joint{i}')) for i in range(6)]
out=np.zeros(int(1.5*SR))
t=load('theatre/trunk'); lay(out,one(band(t[int(1.84*SR):int(2.54*SR)],0,900)),0.,0.)
lay(out,one(band(pace(load('theatre/slam1'),.9),45,500)),0.,-7.)
for at,k,p,db in [(0.,0,.52,-2.),(.012,3,.70,-5.),(.055,1,.62,-6.),(.10,4,.80,-9.),(.19,2,.66,-10.),(.27,5,.95,-14.),(.36,0,.85,-17.),(.41,3,1.05,-21.)]: lay(out,pace(j[k],p),at,db)
save('shop/topple',np.tanh(out*1.3),-2.,.3)
out=np.zeros(int(1.6*SR))
for i,(at,p,db) in enumerate([(0.,.80,0.),(.21,.95,-5.),(.33,1.05,-9.),(.40,1.0,-13.),(.72,.88,-15.),(.80,.92,-19.)]): lay(out,pace(j[i%6],p),at,db)
save('shop/hand_drops',out,-5.,.2)
