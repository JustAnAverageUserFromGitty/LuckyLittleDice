"""Two sounds that had to be replaced, because every sound in the game is CC0 or the user's own (the user, 23 Dec 2026):
  place/nextdoor   people in the next room of the hospital: a real waiting room, rthijs, CC0, https://freesound.org/people/rthijs/sounds/614805/
                   (tools/sources/cc0_freesound), with the user's own vent. It was a Pixabay recording.
  knock/own0-2     somebody at the player's own door: the user's own knuckles, knock for knock as they fell. It was a recording nobody could trace.
python -I tools/clean_sounds.py RAW_FOLDER [GAME_AUDIO_FOLDER]"""
import os,sys
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'real_takes.py'),encoding='utf8').read().split('# ------------------------------------------------ his v')[0])
even=lambda x:x/(np.sqrt((x**2).mean())+1e-9)
# Only the voices' lower half comes through a wall, and nobody can be understood. The lamps' hum stays in their room.
c=av.open(HERE+'/tools/sources/cc0_freesound/614805.ogg'); rs=av.AudioResampler('flt','mono',R)
talk=np.concatenate([r.to_ndarray().ravel() for f in c.decode(audio=0) for r in rs.resample(f)]).astype(np.float64)
talk=band(band(talk,190,760),190,900)[int(94*R):int(115.8*R)]
t=np.arange(len(talk))/R; loud=np.sqrt(np.convolve(talk**2,np.ones(R)/R,'same'))+1e-6; talk=talk*(loud.mean()/loud)**.6          # nobody comes closer
vent=band(take('Vents again'),45,500)[int(.5*R):]; vent=np.concatenate([vent,vent])[:len(talk)]
save('place/nextdoor',level(ring(hall(even(talk)+.30*even(vent),.6,.3,700)[:len(talk)],2.),-24.,-6.))
# Behind him and to one side, outside the headphones: the far ear later, softer and duller, a door in between, and a real room round it in both ears.
own=quiet('Door knocking',12.)
def door(name,a,b,side,far):
    x=cut(own,a,b,.01,.35); x=np.concatenate([x,np.zeros(int(.9*R))]); body=band(x,55,2600)+.25*band(x,2600,6500)
    late=int(.00042*R*far*2); near=body; other_=np.concatenate([np.zeros(late),band(body,45,1900)])[:len(x)]*10**(-3.2*far/20)
    def room(k,seed):
        n=int(.55*R); q=np.random.default_rng(seed); ir=np.zeros(n)
        for d,v in zip(q.uniform(.004,.034,7),q.uniform(.10,.34,7)):ir[int(d*R)]+=v*q.choice([-1,1])
        tail=band(q.normal(size=n),140,2300)*np.exp(-6.9*np.arange(n)/(.42*R)); tail[:int(.018*R)]=0; ir+=tail/np.sqrt((tail**2).sum())*.42
        m=len(k)+n; return k+np.fft.irfft(np.fft.rfft(k,m)*np.fft.rfft(ir,m),m)[:len(k)]
    y=np.stack([room(near,7),room(other_,8)] if side<0 else [room(other_,9),room(near,10)],1); y*=.48/np.abs(y).max()
    w=wave.open(f'{OUT}/{name}.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(R); w.writeframes((y*32767).astype('<i2').tobytes()); w.close()
    print(name,round(len(y)/R,2),'s stereo')
door('knock/own0',2.25,6.35,1,1.)            # three, a breath, three
door('knock/own1',13.64,19.55,-1,.8)         # three times three, softer in the middle
door('knock/own2',20.36,24.02,1,.7)          # slow, one at a time. It isn't a friend
