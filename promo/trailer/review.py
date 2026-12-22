"""Decode the complete master. Inspect a frame every half second alongside the audio envelope."""
from edit import *
with av.open(str(O)) as c:
    v=c.streams.video[0];v.thread_type='AUTO'
    print(v.width,v.height,v.average_rate,v.codec_context.name,c.streams.audio[0].codec_context.name)
    assert (v.width,v.height,v.average_rate)==(1920,1080,60)
    stamps=[];black=[];low=[];prev=None;still=0;longest=0
    for i,b in enumerate(c.decode(v)):
        assert abs(b.time-i/60)<.0001
        im=b.reformat(160,90,'rgb24').to_image()
        ar=np.asarray(im)
        if ar.max()<=3:black.append(i)
        if prev is not None and np.array_equal(prev,ar):still+=1
        else:still=0
        longest=max(still,longest);prev=ar
        if i%30==14:stamps.append(im)
    assert i==5399
print('Decoded',i+1,'longest identical frames',longest,'black frames',len(black))
assert all(3607<=i<=3656 or i>=4799 for i in black)
for j in range(3):
    sh=Image.new('RGB',(1200,1190))
    for k,a in enumerate(stamps[60*j:60*j+60]):
        x=k%6*200;y=k//6*119
        sh.paste(a.resize((200,112)),(x,y))
    sh.save(D/f'qa{j}.jpg',quality=92)
with av.open(str(O)) as c:
    audio=np.concatenate([frame.to_ndarray() for frame in c.decode(audio=0)],axis=1).T
print('audio frames',len(audio),'sample peak',round(20*np.log10(abs(audio).max()),2))
assert abs(len(audio)-48000*90)<1025 and abs(audio).max()<.99
for s,e in [(38.7,40),(60.5,60.85),(80.08,81),(89.84,89.99)]:
    peak=abs(audio[round(s*48000):round(e*48000)]).max()
    print(s,e,'max',peak)
    assert peak<.0001
for j in range(6):
    z=audio[720000*j:720000*(j+1)].mean(axis=1).reshape(-1,3).mean(axis=1)
    with wave.open(str(D/f'sound{j}.wav'),'wb') as w:
        w.setparams((1,2,16000,len(z),'NONE','NONE'))
        w.writeframes((z*32767).astype('<i2').tobytes())
