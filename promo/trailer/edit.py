"""Run from the project root after capture and score. Source clocks are in seconds."""
import sys,math,functools,time,wave
from fractions import Fraction
from pathlib import Path
from PIL import Image, ImageFont, ImageDraw, ImageOps, ImageFilter
import numpy as np
import av
D=Path('.wipe-check/core/trailer')
O=Path('promo/trailer/Lucky Little Dice - Trailer v2.mp4')
W,H=1920,1080
S=(W,H)
P='#3b263e';MILK='#fff8ee';BERRY='#dc4b79';GOLD='#ffd056'
sin,pi=math.sin,math.pi
cache=functools.lru_cache
def sat(t):return max(0,min(t,1))
def ease(t):
    t=sat(t);return t*t*(3-2*t)
@cache(36)
def font(px,face='Bold'):
    return ImageFont.truetype('game/assets/fonts/'+('DotGothic16-Regular' if face=='pixel' else 'DroidSerif-'+face)+'.ttf',px)
def label(d,xy,txt,sz,color=P,face='Bold',anchor='mm'):
    d.text(xy,txt,color,font(sz,face),anchor=anchor)
def star(d,x,y,r,c):
    d.polygon([(x,y-r),(x+r*.24,y-r*.22),(x+r*.76,y),(x+r*.24,y+r*.22),(x,y+r),(x-r*.24,y+r*.22),(x-r*.76,y),(x-r*.24,y-r*.22)],c)
def stamp(im,layer,x,y):
    x,y=int(x-layer.width/2),int(y-layer.height/2)
    im.paste(layer,(x,y),layer)
def zoom(im,z=1,x=.5,y=.5):
    if z<=1 and im.size==S:return im
    w,h=im.size
    left=min(w-w/z,max(0,x*w-w/z/2))
    top=min(h-h/z,max(0,y*h-h/z/2))
    return im.resize(S,Image.Resampling.BILINEAR,box=(left,top,min(w,left+w/z),min(h,top+h/z)))
@cache(4)
def jpg(k,i):
    return Image.open(D/f'{k}{i:04d}.jpg').convert('RGB')
def cap(k,i,z=1,x=.5,y=.5):
    a=jpg(k,int(i))
    return a.copy() if z==1 else zoom(a,z,x,y)
class Reel:
    def __init__(self):self.name=None
    def play(self,name,t,z=1,x=.5,y=.5):
        n=int(t*30+.00001)
        if self.name!=name or n<self.n or n-self.n>25:
            if self.name:self.c.close()
            self.name=name
            self.c=av.open(str(next(Path('docs').rglob(name+'.mp4'))))
            v=self.c.streams.video[0]
            v.thread_type='AUTO'
            self.c.seek(int(t/v.time_base),stream=v)
            self.it=self.c.decode(v)
            self.n=-1
        while self.n<n:
            a=next(self.it)
            self.n=round(a.time*30)
            if self.n>=n:self.frame=a.to_image()
        return zoom(self.frame,z,x,y)
reel=Reel()
@cache(18)
def ribbon(txt):
    sz=70
    while font(sz).getlength(txt)>1570:sz-=2
    w=round(font(sz).getlength(txt))+202
    a=Image.new('RGBA',(w,151));d=ImageDraw.Draw(a)
    d.rounded_rectangle((0,9,w-1,149),radius=19,fill=P)
    d.rounded_rectangle((0,0,w-1,138),radius=19,fill=MILK,outline=P,width=8)
    for x in (52,w-52):star(d,x,68,34,BERRY)
    label(d,(w/2,67),txt,sz)
    return a
def callout(a,t,txt,y=939):
    u=sat(t/.22)
    stamp(a,ribbon(txt),960,y+220*(1-u)**3-12*sin(pi*u))
    return a
names=['Bo','Tilly','Mags','Biscuit','Nib']
words=[['Slow and steady,','everyone.'],["Let’s beat our","high score!"],['Everything in its','right place!'],['Woof! Woof!'],['I’ll try my best!']]
tints=['#95dfc9','#ffca79','#accff3','#ffc5ac','#c7bdec']
@cache(5)
def card(j):
    a=Image.new('RGB',S,tints[j]);d=ImageDraw.Draw(a)
    for x in range(-1200,2000,112):
        d.polygon([(x,0),(x+55,0),(x+1135,H),(x+1080,H)],tuple(int(k*.85+255*.15) for k in a.getpixel((0,1079))))
    d.rounded_rectangle((98,100,1822,993),radius=68,fill=P)
    d.rounded_rectangle((98,82,1822,967),radius=68,fill=MILK,outline=P,width=11)
    for x in range(144,1780,36):
        d.line((x,137,x+17,137),'#e1c9ba',5)
        d.line((x,911,x+17,911),'#e1c9ba',5)
    d.ellipse((203,209,833,839),fill=tints[j])
    d.ellipse((334,736,702,783),fill=tuple(int(k*.79) for k in a.getpixel((518,500))))
    for i in range(5):
        x=959+i*67
        d.ellipse((x,234,x+36,270),[tints[i],'#ff6891'][i==j],outline=P,width=4)
    label(d,(948,439),names[j],185,P,'Bold','lm')
    d.line((959,570,1673,570),P,6)
    for i,w in enumerate(words[j]):label(d,(954,666+i*91),w,72,P,'Regular','lm')
    return a
@cache(5)
def sprite(j):return Image.open(D/f'friend{j}.png').convert('RGBA')
def portrait(j,t):
    a=card(j).copy();d=ImageDraw.Draw(a)
    u=ease(t/.26)
    for k,(x,y,r) in enumerate([(294,297,56),(760,628,55),(236,642,28),(715,276,32),(815,469,23)]):
        star(d,x,y,r*(.85+.24*sin(t*6+k*1.6)),MILK if k in [2,3] else BERRY)
    ang=[sin(t*4)*6,sin(t*9)*11,7*(1-ease(t/.43)),sin(t*22)*8,sin(t*5)*4][j]
    h=[14*sin(4*t),90*abs(sin(6*t)),25*math.exp(-t*4),64*abs(sin(8*t)),16*sin(4*t)][j]
    sz=round(388*(.81+.19*u+.023*sin(t*5)))
    b=sprite(j).resize((sz,sz),Image.Resampling.NEAREST).rotate(ang,expand=True)
    stamp(a,b,517+([0,0,0,12,4][j]*sin(11*t)),522-h+82*(1-u))
    return a
# Letter skeletons in a tall 80 x 400 em, individually drawn for the end card.
glyphs={'L':[[(5,0),(5,400),(77,400)]],'U':[[(4,0),(4,370),(8,387),(18,397),(40,400),(62,397),(72,387),(76,370),(76,0)]],
'C':[[(76,82),(76,30),(71,13),(61,3),(40,0),(18,3),(8,13),(4,30),(4,370),(8,387),(18,397),(40,400),(62,397),(72,387),(76,370),(76,317)]],
'K':[[(5,0),(5,400)],[(79,0),(6,219),(78,400)]],'Y':[[(3,0),(40,193),(77,0)],[(40,192),(40,400)]],
'I':[[(13,0),(13,400)]],'T':[[(0,0),(82,0)],[(41,0),(41,400)]],
'E':[[(76,0),(5,0),(5,400),(76,400)],[(4,191),(64,191)]],
'D':[[(5,400),(5,0),(45,0),(63,5),(73,16),(77,37),(77,363),(73,384),(63,395),(45,400),(5,400)]]}
@cache(1)
def mark():
    a=Image.new('L',(2048*3,450*3));d=ImageDraw.Draw(a)
    x=20
    for ch in "LUCKY LITTLE DICE":
        if ch==' ':x+=77;continue
        for path in glyphs[ch]:
            d.line([((xx+x)*3,(y+24)*3) for xx,y in path],255,45,joint='curve')
        x+=66 if ch=='I' else 122
    return a.crop(a.getbbox()).resize((1580,422),Image.Resampling.LANCZOS)
@cache(8)
def grain(n):
    rng=np.random.default_rng(n)
    q=rng.normal(0,5,(422,1580))
    return Image.fromarray((np.asarray(mark())*(.92+q/255)).clip(0,255).astype('uint8'))
def endcard(t):
    a=Image.new('RGB',S)
    u=ease((t-.38)/3.4)*(1-ease((t-7.65)/1.24))
    if u>0:
        mask=grain(int(t*25)%8).point(lambda v:v*u)
        w=round(1520+63*ease(t/9))
        mask=mask.resize((w,round(w*.265)),Image.Resampling.BILINEAR)
        a.paste((253,251,245),((W-w)//2,(H-mask.height)//2,(W-w)//2+w,(H-mask.height)//2+mask.height),mask)
    return a
@cache(3)
def textcard(txt,size,sub):
    a=Image.new('RGBA',(1920,320));d=ImageDraw.Draw(a)
    label(d,(960,124),txt,size,MILK)
    if sub:label(d,(960,248),sub,58,MILK,'Regular')
    return a
def darktype(im,title,sub,brightness):
    a=Image.blend(Image.new('RGB',S),im,brightness)
    stamp(a,textcard(title,108 if len(title)<18 else 76,sub),960,534)
    return a
def pointer(a,t):
    if t<0 or t>1.36:return
    u=ease(t/.28)
    x,y=int(740-350*u),int(624-300*u+17*sin(ease((t-.28)/.18)*pi))
    d=ImageDraw.Draw(a)
    pts=[(x+i,y+j) for i,j in [(0,0),(0,73),(20,56),(36,86),(50,78),(33,49),(60,48),(0,0)]]
    d.polygon(pts,'white');d.line(pts,P,5)
def pull(i):
    # Preserve the game's catch, brief blackout and release, cut on the snap.
    n=round(np.interp(i,[3532,3558,3576,3585,3602,3626],[384,462,559,575,603,643]))
    with Image.open(D/f'pull{n:04d}.png') as take:
        part=take.convert('RGB').crop((0,12,248,282))
    # Feather away the conversation box, retain the pixel grid.
    u=np.arange(480)-240
    v=(np.arange(270)-135)[:,None]
    fade=np.clip((124-abs(u))/27,0,1)*np.clip((135-abs(v))/26,0,1)
    base=Image.new('RGB',(480,270),(14,11,14))
    base.paste(part,(116,0),Image.fromarray((255*fade[:,116:364]).astype('uint8')))
    return base.resize(S,Image.Resampling.NEAREST)
def frame(t):
    f=reel.play
    if t<2.73:return cap('hi',t*60)
    if t<6.36:return cap('wave',(t-2.73)*60,2.18+.25*ease((t-2.73)/3.63),.1,.1)
    if t<8.18:return cap('hi',405+(t-6.36)*60)
    if t<18.18:
        j=int((t-8.18)/2);return portrait(j,t-8.18-j*2)
    if t<20:return cap('pals',545+(t-18.18)*60)
    if t<21.364:
        s=t-20;return callout(cap('roll',s*45,1.47,.345,.578),s,'ROLL THE DICE!')
    if t<23.636:
        s=t-21.364;return callout(cap('roll',64+s*41,1.47,.345,.578),s,'DISCOVER COMBOS!')
    if t<26.364:
        s=t-23.636;return callout(cap('shop',7+s*54,1.46,.345,.90),s,'COLLECT POWERFUL CHARMS!',114)
    if t<28.182:
        s=t-26.364;return callout(cap('shop',153+s*60,1.46,.345,.83),s,'BUILD YOUR STRATEGY!',114)
    if t<30:
        s=t-28.182;return callout(cap('risk',s*59),s,'REACH HIGHER ROUNDS!',938)
    if t<33.636:
        s=t-30
        a=cap('risk',79+s*33,1.47,.345,.589) if s<1.18 else cap('finish',(s-1.18)*60,1.47,.345,.589)
        return callout(a,s,'RISK A REROLL FOR THAT PERFECT SIX!')
    if t<36:
        s=t-33.636;a=cap('odd',s*54,2.41,.1,.1)
        pointer(a,s);return callout(a,s,'INTERACT WITH PIP!')
    if t<38.636:return cap('odd',132+(t-36)*46,1.47,.345,.1)
    if t<40.7:return cap('odd',260+(t-38.636)*60,1.47,.345,.1)
    if t<43:return f('happier',21.48+t-40.7,1.56+.09*ease((t-40.7)/2.3),.5,.406)
    if t<44.92:return cap('night',214+(t-43)*33,1.07,.5,.5)
    if t<47.08:return cap('wreck',78+(t-44.92)*60)
    if t<49.1:return f('out-of-reach-deep',87.95+t-47.08)
    if t<50.75:return f('spectrophobia',93+t-49.1)
    if t<52:return f('Mannequin-walk',11.86+t-50.75,1.16,.53,.45)
    if t<55:return darktype(cap('pals',200+(t-52)*60,1.09,.38,.5),'EXPERIENCE DIFFERENT PHOBIAS','AS YOU PLAY.',.19)
    if t<56.1:return cap('hi',206+(t-55)*60,2.45,.11,.08)
    if t<58.24:return f('happier',20+t-56.1,1.57+.046*(t-56.1),.5,.406)
    if t<3532/60:return f('pip-three-designs',4.3+t-58.24,8.5,.069,.117)
    if t<3627/60:return pull(round(t*60))
    if t<60.92:return Image.new('RGB',S)
    if t<62.7:return f('like-the-others-touch',30.55+t-60.92,1.4+.08*(t-60.92),.5,.37)
    if t<64.15:return f('friends-left-behind',36.9+t-62.7,1.47,.345,.1)
    if t<66:return f('goodbyes',197.4+t-64.15,1.47,.345,.48).point(lambda v:min(255,int(v*2.6)))
    def shaft(at,z=1.18,x=.5,y=.4):return f('bathophobia',at,z,x,y)
    if t<68.42:return darktype(shaft(30+t-66),'BATHOPHOBIA','Fear of depths',.49)
    if t<69.87:return shaft(5.18+t-68.42,1.29)
    if t<71.53:return shaft(57.94+t-69.87,1.11)
    if t<72.75:return shaft(93.03+t-71.53,1.4,.45,.32)
    if t<74.4:return shaft(126.7+t-72.75,1.23)
    if t<75.54:return shaft(145.04+t-74.4,1.26)
    if t<76.64:return shaft(179.58+t-75.54,1.52,.37,.23)
    if t<78.96:return shaft(214.33+t-76.64,1.29)
    if t<80:return shaft(201+t-78.96,1.38,.5,.3)
    return endcard(t-81)
def render():
    start=time.time()
    with av.open(str(O),'w',options={'movflags':'+faststart'}) as out,wave.open(str(D/'mix-v2.wav')) as sound:
        v=out.add_stream('libx264',rate=60)
        v.width=W;v.height=H;v.pix_fmt='yuv420p'
        v.options={'crf':'16','preset':'veryfast','threads':'8','g':'120'}
        a=out.add_stream('aac',rate=48000);a.layout='stereo';a.bit_rate=256000
        for i in range(5400):
            im=frame(i/60)
            b=av.VideoFrame.from_image(im)
            b.pts=i;b.time_base=Fraction(1,60)
            for pkt in v.encode(b):out.mux(pkt)
            q=np.frombuffer(sound.readframes(800),dtype='<i2').reshape(1,-1)
            au=av.AudioFrame.from_ndarray(q,format='s16',layout='stereo')
            au.sample_rate=48000;au.pts=i*800;au.time_base=Fraction(1,48000)
            for pkt in a.encode(au):out.mux(pkt)
            if i%300==0:print(i/60,round(time.time()-start,1),flush=True)
        for stream in (v,a):
            for pkt in stream.encode():out.mux(pkt)
if __name__=='__main__':render()
