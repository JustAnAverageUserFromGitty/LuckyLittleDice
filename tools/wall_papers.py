"""What hangs on the walls: old posters, prints, paper patterns, a plan. Everything is drawn here, nothing is copied.
  python tools/wall_papers.py PROJECT        -> game/assets/walls/*.jpg|png        fonts: the project's own (assets/fonts)
F094 the theatre: three bills. F065 the bedroom: a choir (mouths open, mouths shut), a bell, an ear.
F031 the shop: tailor's patterns of a person, and a wall where the figures are measured. F051 the stairs: the way out."""
import sys,os,math
import numpy as np
from PIL import Image,ImageDraw,ImageFont,ImageFilter,ImageChops
P=sys.argv[1]; OUT=os.path.join(P,'game','assets','walls'); F=os.path.join(P,'game','assets','fonts')
rng=np.random.default_rng(94)
def font(n,s): return ImageFont.truetype(os.path.join(F,n),s)
SERIF='DroidSerif-Bold.ttf'; PLAIN='DroidSerif-Regular.ttf'
def cloud(w,h,cells,seed):
    r=np.random.default_rng(seed); a=np.zeros((h,w)); k=1.
    for i in range(4):
        n=max(2,cells*2**i); g=(r.random((max(2,n*h//w+1),n+1))*255).astype('uint8')
        a+=np.asarray(Image.fromarray(g).resize((w,h),Image.BICUBIC),float)/255*k; k*=.55
    a-=a.min(); return a/a.max()
def aged(im,seed,yellow=.55,stain=.5,fade=.12):
    """old paper: yellow toward the edges, a tide mark, folds, and the ink no longer quite black"""
    a=np.asarray(im.convert('RGB'),float)/255; h,w=a.shape[:2]
    y,x=np.mgrid[0:h,0:w]; edge=np.minimum(np.minimum(x,w-1-x)/w,np.minimum(y,h-1-y)/h)
    a=a*(1-fade)+fade*np.array([.52,.44,.33])
    n=cloud(w,h,3,seed); m=cloud(w,h,14,seed+1)
    k=np.clip(1-edge*7,0,1)*yellow*(.5+.8*n)
    a=a*(1-k[...,None]*(1-np.array([.72,.56,.36])))
    tide=np.exp(-((n-.56)/.018)**2)*stain*.55+np.clip(n-.56,0,1)*stain*.55
    a=a*(1-tide[...,None]*(1-np.array([.68,.52,.34])))
    a*=(.93+.10*m)[...,None]
    for f in (h//2,):
        d=np.abs(y-f-2*np.sin(x/31.)); a*=(1-.22*np.exp(-(d/1.6)**2)-.05*np.exp(-(d/9.)**2))[...,None]
    d=np.abs(x-w//2-2*np.sin(y/27.)); a*=(1-.15*np.exp(-(d/1.6)**2))[...,None]
    return Image.fromarray((np.clip(a,0,1)*255).astype('uint8'))
def worn_ink(im,ink,seed,amount=.35):
    """wood type never takes the ink evenly"""
    w,h=im.size; m=np.asarray(im,float)/255; n=cloud(w,h,60,seed)*.6+rng.random((h,w))*.4
    m*=1-amount*(n>.60)*(n-.35)
    return Image.fromarray((np.clip(m,0,1)*255).astype('uint8'))
def bill(name,paper,ink,red,lines,seed,strip=''):
    w,h=560,820; back=Image.new('RGB',(w,h),paper); a=Image.new('L',(w,h),0); b=Image.new('L',(w,h),0)
    da,db=ImageDraw.Draw(a),ImageDraw.Draw(b); y=34
    da.rectangle([16,16,w-17,h-17],outline=255,width=5); da.rectangle([26,26,w-27,h-27],outline=255,width=1)
    for text,size,col,gap in lines:
        if text=='-':
            da.line([70,y+8,w-70,y+8],fill=255,width=3); da.ellipse([w//2-6,y+2,w//2+6,y+14],fill=255); y+=22+gap; continue
        f=font(SERIF,size); box=f.getbbox(text); tw,th=box[2]-box[0],box[3]-box[1]
        t=Image.new('L',(tw+4,th+4),0); ImageDraw.Draw(t).text((2-box[0],2-box[1]),text,font=f,fill=255)
        wide=min(1.,(w-84)/tw); t=t.resize((max(1,int(t.width*wide)),int(t.height*1.22)),Image.LANCZOS)      # condensed, like wood type
        (b if col else a).paste(t,((w-t.width)//2,y),t); y+=t.height+gap
    a=worn_ink(a,ink,seed); b=worn_ink(b,red,seed+5)
    back.paste(Image.new('RGB',(w,h),red),(0,0),b); back.paste(Image.new('RGB',(w,h),ink),(0,0),a)
    if strip:                                                                      # pasted across it afterwards, a little askew
        s=Image.new('RGBA',(620,74),(206,196,170,255)); d=ImageDraw.Draw(s); f=font(SERIF,46); q=f.getbbox(strip)
        d.text(((620-q[2])//2,8),strip,font=f,fill=(120,20,16,255)); s=s.rotate(9,expand=True,resample=Image.BICUBIC); back.paste(s,(-34,h//2-20),s)
    aged(back,seed).save(os.path.join(OUT,name),quality=90)
def frame_noise(a,seed,k=.05):
    r=np.random.default_rng(seed); return np.clip(a+r.normal(0,k,a.shape[:2])[...,None],0,1)
def choir(name,shut):
    """An old group photograph: four rows of them in black gowns, a long time exposed. No faces, only what a choir does."""
    r=np.random.default_rng(6); S=3; w,h=420*S,540*S; im=Image.new('L',(w,h),150); d=ImageDraw.Draw(im)
    for y in range(h): d.line([0,y,w,y],fill=int(168-70*(y/h)))
    for row in range(5):
        n=7-(row%2); y=int((120+66*row)*S)
        for i in range(n):
            x=int(w*(i+.5+r.uniform(-.06,.06))/n); yy=y+int(r.uniform(-7,7)*S); k=S*r.uniform(.94,1.06)
            d.ellipse([x-46*k,yy+30*k,x+46*k,yy+190*k],fill=int(26+5*row)); d.rectangle([x-46*k,yy+95*k,x+46*k,yy+420*k],fill=int(26+5*row))
            d.polygon([(x-13*k,yy+24*k),(x+13*k,yy+24*k),(x+9*k,yy+52*k),(x,yy+60*k),(x-9*k,yy+52*k)],fill=205)
            tilt=r.uniform(-3,3)*S; d.ellipse([x-17*k+tilt,yy-24*k,x+17*k+tilt,yy+26*k],fill=198)
            d.chord([x-19*k+tilt,yy-29*k,x+19*k+tilt,yy+10*k],188,352,fill=40)
            for e in (-1,1): d.ellipse([x+e*7*k-3.6*k+tilt,yy-3*k,x+e*7*k+3.6*k+tilt,yy+2.6*k],fill=120)
            if shut: d.line([x-5*k+tilt,yy+13*k,x+5*k+tilt,yy+13*k],fill=88,width=int(1.6*S))
            else: d.ellipse([x-6.2*k+tilt,yy+6*k,x+6.2*k+tilt,yy+23*k],fill=8)
    im=im.filter(ImageFilter.GaussianBlur(1.5*S)).resize((420,540),Image.LANCZOS)
    a=np.asarray(im,float)/255; y,x=np.mgrid[0:540,0:420]; v=1-.55*np.clip(np.hypot((x-210)/290,(y-270)/370)-.35,0,1)*1.6
    a=np.clip(a*v,0,1); c=np.stack([a*1.02+.05,a*.90+.035,a*.70+.02],-1); c=frame_noise(c,3,.03)
    c=c*(1-.16)+.16*np.array([.72,.62,.46]); Image.fromarray((np.clip(c,0,1)*255).astype('uint8')).save(os.path.join(OUT,name),quality=90)
def etched(size,draw,name,seed,label):
    """a plate out of an old book: thin lines, and a number"""
    S=4; w,h=size; im=Image.new('L',(w*S,h*S),0); draw(ImageDraw.Draw(im),w*S,h*S,S); im=im.resize((w,h),Image.LANCZOS)
    back=Image.new('RGB',(w,h),(203,190,160)); back.paste(Image.new('RGB',(w,h),(46,38,34)),(0,0),im)
    d=ImageDraw.Draw(back); f=font(PLAIN,15); q=f.getbbox(label); d.text(((w-q[2])//2,h-34),label,font=f,fill=(70,58,48)); aged(back,seed,.4,.35,.06).save(os.path.join(OUT,name),quality=90)
def bell(d,w,h,S):
    cx,top,low=w/2,h*.20,h*.70
    def r(t): return w*(.10+.055*t+.16*t**5+.035*math.sin(t*3.))
    for i in range(90):
        t=i/89; y=top+(low-top)*t; R=r(t)
        for k in range(46):                                                     # hatching, closer on the dark side
            u=-1+2*(k+.5)/46
            if math.sin(k*12.9+i*3.1)*.5+.5<.18+.75*max(0,u+.15): d.line([cx+u*R,y,cx+u*R+S*2.2,y+S*1.1],fill=255,width=S)
    L=[(cx-r(i/60),top+(low-top)*i/60) for i in range(61)]; d.line(L,fill=255,width=2*S); d.line([(2*cx-x,y) for x,y in L],fill=255,width=2*S)
    d.ellipse([cx-r(1),low-h*.022,cx+r(1),low+h*.022],outline=255,width=2*S); d.line([L[0],(2*cx-L[0][0],top)],fill=255,width=2*S)
    d.arc([cx-w*.05,top-h*.085,cx+w*.05,top+h*.015],150,390,fill=255,width=3*S)
    for s in (-1,1): d.line([cx+s*w*.03,top-h*.02,cx+s*w*.05,top],fill=255,width=2*S)
    # and the clapper is wrapped in cloth, tied round
    d.line([cx,low,cx,low+h*.05],fill=255,width=2*S); d.ellipse([cx-w*.05,low+h*.035,cx+w*.05,low+h*.115],outline=255,width=2*S)
    for i in range(7): y=low+h*(.047+.0095*i); d.line([cx-w*.045,y,cx+w*.045,y+h*.006],fill=255,width=S)
def ear(d,w,h,S):
    def path(pts,wd):
        out=[]
        n=len(pts)
        for i in range(n-1):
            p0,p1,p2,p3=pts[max(0,i-1)],pts[i],pts[i+1],pts[min(n-1,i+2)]
            for k in range(14):
                t=k/14; out.append(tuple(.5*((2*p1[j])+(-p0[j]+p2[j])*t+(2*p0[j]-5*p1[j]+4*p2[j]-p3[j])*t*t+(-p0[j]+3*p1[j]-3*p2[j]+p3[j])*t**3)*(w if j==0 else h) for j in (0,1)))
        d.line(out+[(pts[-1][0]*w,pts[-1][1]*h)],fill=255,width=wd,joint='curve'); return out
    o=path([(.36,.42),(.31,.28),(.40,.15),(.58,.12),(.72,.22),(.74,.38),(.66,.52),(.60,.62),(.52,.74),(.42,.76),(.38,.68),(.40,.60)],3*S)
    path([(.41,.40),(.39,.29),(.46,.21),(.58,.19),(.66,.27),(.66,.39),(.59,.50),(.54,.58)],2*S)
    path([(.44,.33),(.52,.27),(.58,.32),(.55,.42),(.50,.50),(.53,.57),(.47,.61),(.41,.57),(.40,.50)],2*S)
    path([(.38,.45),(.43,.47),(.42,.53),(.38,.56)],2*S)
    for i,(x,y) in enumerate(o[::3]):
        d.line([x,y,x+(w*.5-x)*.10,y+(h*.42-y)*.10],fill=255,width=S)
    d.ellipse([w*.435,h*.455,w*.485,h*.525],fill=255)
    for i,(x,y) in enumerate([(.74,.24),(.66,.45),(.485,.49),(.50,.74)]): d.line([x*w,y*h,.88*w,(y+.02)*h],fill=255,width=S); d.text((.90*w,(y)*h),str(i+1),font=font(PLAIN,15*S),fill=255)
def pattern(name,kind,seed):
    """tailor's paper: dashed seams, a grain line, small notes. Cut for somebody who has been measured very exactly."""
    S=2; w,h=460*S,640*S; back=Image.new('RGB',(w,h),(186,160,116)); d=ImageDraw.Draw(back); ink=(52,40,34)
    r=np.random.default_rng(seed)
    def dashed(pts,wd=2*S):
        a=0.
        for p,q in zip(pts,pts[1:]):
            L=math.dist(p,q); n=max(1,int(L/(4*S)))
            for k in range(n):
                if int((a+k*4)/9)%3!=2: d.line([p[0]+(q[0]-p[0])*k/n,p[1]+(q[1]-p[1])*k/n,p[0]+(q[0]-p[0])*(k+1)/n,p[1]+(q[1]-p[1])*(k+1)/n],fill=ink,width=wd)
            a+=n*4
    def smooth(pts): 
        out=[]; n=len(pts)
        for i in range(n-1):
            p0,p1,p2,p3=pts[max(0,i-1)],pts[i],pts[i+1],pts[min(n-1,i+2)]
            for k in range(16):
                t=k/16; out.append(tuple(.5*((2*p1[j])+(-p0[j]+p2[j])*t+(2*p0[j]-5*p1[j]+4*p2[j]-p3[j])*t*t+(-p0[j]+3*p1[j]-3*p2[j]+p3[j])*t**3)*(w if j==0 else h) for j in (0,1)))
        return out+[(pts[-1][0]*w,pts[-1][1]*h)]
    if kind=='back': half=[(.5,.10),(.42,.105),(.36,.15),(.22,.19),(.20,.30),(.25,.40),(.245,.55),(.21,.72),(.22,.90),(.5,.90)]
    if kind=='arm': half=[(.5,.08),(.34,.17),(.29,.27),(.33,.48),(.36,.66),(.39,.90),(.5,.90)]
    if kind=='hand': half=None
    if half:
        L=smooth(half); R=[(w-x,y) for x,y in L]
        for q in (L,R): d.line(q,fill=ink,width=2*S); dashed([(w/2+(x-w/2)*.93,y*.985+h*.007) for x,y in q],S)
    else:
        for x0,y0,x1,y1 in [(.30,.44,.23,.20),(.415,.40,.39,.11),(.53,.40,.545,.09),(.64,.44,.69,.15)]:         # four fingers, taken apart, with their joints
            a=math.atan2((y1-y0)*h,(x1-x0)*w); L=math.dist((x0*w,y0*h),(x1*w,y1*h)); nx,ny=-math.sin(a),math.cos(a); wd=.040*w
            pts=[(x0*w+nx*wd,y0*h+ny*wd),(x1*w+nx*wd*.8,y1*h+ny*wd*.8)]+[(x1*w+math.cos(a+math.pi/2-math.pi*k/8)*wd*.8,y1*h+math.sin(a+math.pi/2-math.pi*k/8)*wd*.8) for k in range(9)]+[(x0*w-nx*wd,y0*h-ny*wd)]
            d.line(pts,fill=ink,width=2*S)
            for t in (.30,.62): p=(x0*w+(x1-x0)*w*t,y0*h+(y1-y0)*h*t); dashed([(p[0]+nx*wd,p[1]+ny*wd),(p[0]-nx*wd,p[1]-ny*wd)],S)
        palm=smooth([(.25,.47),(.27,.62),(.36,.76),(.38,.90),(.60,.90),(.62,.76),(.70,.64),(.69,.47),(.47,.43),(.25,.47)]); d.line(palm,fill=ink,width=2*S)
        d.line(smooth([(.70,.68),(.80,.60),(.88,.48),(.835,.455),(.77,.53),(.70,.57)]),fill=ink,width=2*S)
    d.line([w*.5,h*.30,w*.5,h*.80],fill=ink,width=S); d.polygon([(w*.5,h*.285),(w*.49,h*.31),(w*.51,h*.31)],fill=ink)
    f=font(PLAIN,17*S); g=font(PLAIN,12*S)
    head,sub={'back':('BACK','cut 1 on fold'),'arm':('ARM, LEFT','cut 2. She has two.'),'hand':('HAND','leave room for the wire')}[kind]
    d.text((w*.53,h*.50),head,font=f,fill=ink); d.text((w*.53,h*.50+22*S),sub,font=g,fill=ink); d.text((w*.06,h*.945),'No. 7',font=f,fill=ink)
    im=back.resize((w//S,h//S),Image.LANCZOS); a=np.asarray(im,float)/255; n=cloud(w//S,h//S,5,seed); m=cloud(w//S,h//S,40,seed+3)
    a*=(.86+.16*n+.08*m)[...,None]; Image.fromarray((np.clip(a,0,1)*255).astype('uint8')).save(os.path.join(OUT,name),quality=88)
def heights():
    """pencil on plaster: how tall each of them is. Only the wall itself is missing, so this one has holes"""
    S=2; w,h=300*S,700*S; im=Image.new('L',(w,h),0); d=ImageDraw.Draw(im); f=font(PLAIN,19*S); r=np.random.default_rng(3)
    # y is 2.0 m at the top and 1.0 m at the bottom
    def at(m): return h*(2.0-m)/1.0
    for m,t in [(1.12,'4'),(1.55,'2'),(1.63,'5'),(1.68,'1'),(1.745,'3')]:
        y=at(m); d.line([w*.10,y+r.uniform(-2,2)*S,w*.52,y+r.uniform(-2,2)*S],fill=150,width=2*S); d.text((w*.56,y-14*S),'No. %s'%t,font=f,fill=150)
    for m,t in [(1.795,'7'),(1.805,'7'),(1.822,'7'),(1.845,'7'),(1.880,'7')]:
        y=at(m); d.line([w*.10,y+r.uniform(-1,1)*S,w*.60+20*S*(m-1.79)*8,y+r.uniform(-1,1)*S],fill=205,width=2*S)
    d.text((w*.66,at(1.795)-3*S),'No. 7',font=f,fill=190); d.text((w*.74,at(1.880)-24*S),'No. 7',font=f,fill=235)
    im=im.filter(ImageFilter.GaussianBlur(.8*S)).resize((w//S,h//S),Image.LANCZOS); a=np.asarray(im,float); a*=.55+.75*r.random(a.shape)
    q=np.zeros(a.shape+(4,),'uint8'); q[...,:3]=(44,40,42); q[...,3]=np.clip(a,0,255); Image.fromarray(q,'RGBA').save(os.path.join(OUT,'heights.png'))
def way_out():
    """The plan beside every plate. It has been drawn by somebody who walked it."""
    S=3; w,h=420*S,560*S; im=Image.new('RGB',(w,h),(196,190,168)); d=ImageDraw.Draw(im); ink=(38,44,42); red=(150,26,18)
    f=font(SERIF,38*S); g=font(PLAIN,17*S)
    d.rectangle([0,0,w,74*S],fill=(40,92,62)); q=f.getbbox('WAY OUT'); d.text(((w-q[2])/2,12*S),'WAY OUT',font=f,fill=(214,210,190))
    # a staircase seen from above: square, inward, and smaller each time
    x0,y0,x1,y1=46*S,112*S,374*S,440*S; c=.84; i=0
    while x1-x0>5*S:
        lw=max(1,int(2.4*S*(x1-x0)/(328*S)+.6)); t=(x1-x0)*.13
        d.rectangle([x0,y0,x1,y1],outline=ink,width=lw)
        for k in range(1,10):
            u=k/10; X=x0+t+(x1-x0-2*t)*u; Y=y0+t+(y1-y0-2*t)*u
            d.line([X,y0,X,y0+t],fill=ink,width=max(1,lw//2)); d.line([X,y1-t,X,y1],fill=ink,width=max(1,lw//2)); d.line([x0,Y,x0+t,Y],fill=ink,width=max(1,lw//2)); d.line([x1-t,Y,x1,Y],fill=ink,width=max(1,lw//2))
        x0+=t; y0+=t; x1-=t; y1-=t; i+=1
    cx,cy=(x0+x1)/2,(y0+y1)/2; d.ellipse([cx-7*S,cy-7*S,cx+7*S,cy+7*S],fill=red)
    t='YOU ARE HERE'; q=g.getbbox(t); d.ellipse([40*S,472*S,54*S,486*S],fill=red); d.text((64*S,466*S),t,font=g,fill=ink); d.text((64*S,494*S),'04',font=g,fill=ink)
    for x in range(150,372,22): d.line([x*S,506*S,(x+11)*S,506*S],fill=red,width=2*S)
    im=im.resize((420,560),Image.LANCZOS); aged(im,21,.5,.7,.10).save(os.path.join(OUT,'way_out.jpg'),quality=90)
os.makedirs(OUT,exist_ok=True)
bill('bill_waiting.jpg',(214,198,158),(34,28,28),(142,30,22),[('TWICE NIGHTLY',40,0,16),('-',0,0,4),('THE MAN',118,0,10),('WHO KNEW IT',74,1,10),('WAS COMING',88,1,22),('-',0,0,8),('IN ONE LONG PAUSE',38,0,16),('NOBODY WILL BE SEATED',34,0,10),('AFTER THE BELL',34,0,26),('-',0,0,10),('DOORS AT EIGHT',44,1,14),('ENDS WHEN HE LOOKS',36,0,8)],11)
bill('bill_yet.jpg',(196,186,158),(30,32,40),(150,40,24),[('POSITIVELY THE LAST TIME',32,0,18),('-',0,0,10),('NOT',190,1,18),('YET',220,1,26),('-',0,0,10),('A FRIGHT IN THREE COUNTS',34,0,14),('THREE   TWO',46,0,26),('-',0,0,10),('THE HOUSE LIGHTS',34,0,8),('WILL BE LEFT ON',34,0,8)],23,'HELD OVER')
bill('bill_nothing.jpg',(206,190,150),(28,26,24),(134,28,24),[('BY POPULAR DEMAND',36,0,14),('-',0,0,6),('NOTHING',112,0,10),('HAPPENS',112,0,18),('-',0,0,8),('AND THEN',64,1,24),('THE HOUSE IS ADVISED',32,0,8),('TO KEEP ITS EYES OPEN',32,0,24),('-',0,0,10),('NO REFUNDS',48,1,8)],37)
choir('choir_open.jpg',False); choir('choir_shut.jpg',True)
etched((250,310),bell,'bell.jpg',41,'Fig. 9.  At rest')
etched((290,370),ear,'ear.jpg',43,'Fig. 2.  The left')
pattern('pattern_back.jpg','back',51); pattern('pattern_arm.jpg','arm',52); pattern('pattern_hand.jpg','hand',53); heights(); way_out()
print(sorted(os.listdir(OUT)))
