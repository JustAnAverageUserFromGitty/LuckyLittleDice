"""Two songs from OpenGameArt, CC0, in place of two that were free but not CC0 (the user, 23 Dec 2026: "if you made them or use CC0 then keep them").
  since_2_am     "Since 2 A.M." by TAD             https://opengameart.org/content/since-2-am       the shop from round 4
                 84 bars of exactly 3 s. Its last echo is folded back into the first bar, so it goes round without a seam.
  covert_action  "Covert Action" by congusbongus   https://opengameart.org/content/covert-action    rounds 8 and 9
                 made to loop: the original file, unchanged. Its project (BambooTracker) is in tools/sources/cc0_music.
python -I tools/found_music.py since_2_a.m.wav [OUT.ogg]        the original is too big for Git (51 MB)"""
import sys,os,av,numpy as np
R=44100; HERE=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); OUT=sys.argv[2] if len(sys.argv)>2 else HERE+'/game/audio/action/since_2_am.ogg'
c=av.open(sys.argv[1]); x=np.concatenate([a.to_ndarray().reshape(-1,2) for f in c.decode(audio=0) for a in av.AudioResampler('flt','stereo',R).resample(f)]).astype('f8')
on=np.where(np.abs(x).max(1)>1e-3)[0]; a=max(0,on[0]-int(.02*R)); n=252*R          # from just before the first sound
y=x[a:a+n].copy(); assert len(y)==n; tail=x[a+n:on[-1]+1]; tail=tail*np.linspace(1,0,len(tail))[:,None]**.5 if len(tail) else tail; y[:len(tail)]+=tail
y=np.roll(y,int(.1*R),0)                                # the seam a tenth of a second before the first beat, or the format smears that beat over it
m=-(-n//64)*64; y=np.stack([np.interp(np.arange(m)*n/m,np.arange(n+1),np.append(c_,c_[0])) for c_ in y.T],1); n=m      # Vorbis ends on a multiple of 64 samples and fills up with silence: a click
pk=np.abs(y).max(); y=y/max(1.,pk/.95); print('%.2f s, tail %.2f s, peak %.2f, %.1f dB, seam %.4f'%(n/R,len(tail)/R,pk,20*np.log10(np.sqrt((y**2).mean())),np.abs(y[0]-y[-1]).max()))
q=av.open(OUT,'w'); name='libvorbis' if 'libvorbis' in av.codecs_available else 'vorbis'; st=q.add_stream(name,rate=R,layout='stereo'); st.bit_rate=128000; st.options={'strict':'experimental'}; y=y.T.astype('f4')
for i in range(0,y.shape[1],1024):
    fr=av.AudioFrame.from_ndarray(np.ascontiguousarray(y[:,i:i+1024]),format='fltp',layout='stereo'); fr.sample_rate=R; fr.pts=i
    for p in st.encode(fr): q.mux(p)
for p in st.encode(None): q.mux(p)
q.close(); print(name,os.path.getsize(OUT)//1024,'kB')
