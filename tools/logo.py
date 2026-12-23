"""The logo, the program icon and the picture while it starts: python tools/logo.py game
One rounded die with Pip's colours, light and face, drawn dot by dot like Pip in scripts/art.gd. No image model, only this file and the game's font."""
import sys,numpy as np
from PIL import Image,ImageDraw,ImageFont
G=sys.argv[1]; INK=(90,58,94); TXT=(61,42,64); PINK=(224,90,135)
TONES=np.array([[199,103,140],[227,137,173],[247,168,196],[255,198,218],[255,227,238]],float)
def rot(ax,a):
    c,s=np.cos(a),np.sin(a); return np.array({'x':[[1,0,0],[0,c,-s],[0,s,c]],'y':[[c,0,s],[0,1,0],[-s,0,c]],'z':[[c,-s,0],[s,c,0],[0,0,1]]}[ax])
def die(n,turn=-.42,nod=.40,tip=-.09,B=.62,rd=.23,s=.92,k=1.):
    """n x n dots. A rounded cube seen from a little above, found by walking along each ray."""
    M=rot('z',tip)@rot('x',nod)@rot('y',turn)
    y,x=np.mgrid[0:n,0:n]; P=np.stack([(x+.5-n/2)/(n/2)*s,-(y+.5-n/2)/(n/2)*s,np.full((n,n),3.)],-1).astype(float); D=np.array([0,0,-1.])@M; P=P@M
    def f(p):
        q=np.abs(p)-(B-rd); return np.sqrt((np.maximum(q,0)**2).sum(-1))+np.minimum(q.max(-1),0)-rd
    t=np.zeros((n,n)); near=np.full((n,n),9.)
    for _ in range(90): d=f(P+D*t[...,None]); near=np.minimum(near,d); t+=np.clip(d,0,.3)
    H=P+D*t[...,None]; hit=f(H)<.004; e=1e-3
    N=np.stack([f(H+np.eye(3)[k]*e)-f(H-np.eye(3)[k]*e) for k in range(3)],-1)/(2*e); V=N@M.T
    L=np.array([-.45,.72,.53]); L/=np.linalg.norm(L); lam=V@L
    out=np.zeros((n,n,4),np.uint8); band=np.clip(np.floor((lam+.28)*3.6),0,4).astype(int); out[...,:3]=TONES[band]; out[...,3]=255*hit
    big=np.abs(H)>B-.03
    def dots(axis,sign,spots,r):
        a,b=[(1,2),(0,2),(0,1)][axis]; on=hit&big[...,axis]&(np.sign(H[...,axis])==sign)
        for u,v in spots:
            d=np.hypot(H[...,a]-u,H[...,b]-v); out[on&(d<r)]=(*INK,255)
    o=.27; dots(1,1,[(-o,-o),(o,o),(0,0),(-o,o),(o,-o)],.115)                  # five on top
    dots(0,-1,[(-o,-o),(o,o)],.125); dots(0,1,[(-o,-o),(o,o)],.125)
    # the face, on the side that looks at you
    on=hit&big[...,2]&(H[...,2]>0); u,v=H[...,0]/k,(H[...,1]-.02)/k
    def put(m,c): out[on&m]=(*c,255)
    for sx in (-1,1):
        put(((u-sx*.385)/.105)**2+((v+.13)/.065)**2<1,(240,120,160))              # cheeks
        put(((u-sx*.225)/.112)**2+((v-.10)/.175)**2<1,TXT)                      # eyes
        put(np.hypot(u-sx*.225+.032,v-.175)<.058,(255,255,255)); put(np.hypot(u-sx*.225-.040,v-.02)<.030,(255,198,218))
    r=np.hypot(u/.145,(v+.10)/.17); put((v<-.105)&(r<1),TXT); put((v<-.15)&((u/.095)**2+((v+.25)/.07)**2<1)&(r<.88),(255,127,158))
    # one dark line round it
    a=out[...,3]>0; g=np.zeros_like(a)
    for dy,dx in [(0,1),(0,-1),(1,0),(-1,0)]: g|=np.roll(a,(dy,dx),(0,1))
    out[g&~a]=(*INK,255); return Image.fromarray(out)
def words(t,size,fill,edge,w=2,space=0):
    f=ImageFont.truetype(G+'/assets/fonts/DotGothic16-Regular.ttf',size); x=w+1; im=Image.new('L',(size*len(t)+40,size+16)); d=ImageDraw.Draw(im); d.fontmode='1'
    for c in t: d.text((x,2),c,255,font=f); d.text((x+1,2),c,255,font=f); x+=int(f.getlength(c))+1+space
    a=np.array(im)>0; b=a.copy()
    for dy in range(-w,w+1):
        for dx in range(-w,w+1):
            if abs(dy)+abs(dx)<=w+1: b|=np.roll(a,(dy,dx),(0,1))
    b|=np.roll(b,1,0); o=np.zeros((*a.shape,4),np.uint8); o[b]=(*edge,255); o[a]=(*fill,255); i=Image.fromarray(o); return i.crop(i.getbbox())
TILES=[((255,214,102),(214,160,52),(255,238,176)),((160,214,180),(98,158,128),(212,242,222)),((168,200,240),(108,140,196),(214,230,252)),((214,184,240),(154,122,190),(238,222,252))]
def tile(c,q,col):
    """A die lying flat with a letter where its dots would be."""
    body,low,top=col; im=Image.new('RGBA',(q,q+5)); d=ImageDraw.Draw(im); d.rounded_rectangle((0,0,q-1,q+4),7,INK); d.rounded_rectangle((2,2,q-3,q+2),5,low); d.rounded_rectangle((2,2,q-3,q-3),5,body)
    d.line((6,3,q-7,3),fill=top); d.line((5,4,q-6,4),fill=top); d.line((3,6,3,q-9),fill=top)
    f=ImageFont.truetype(G+'/assets/fonts/DotGothic16-Regular.ttf',32); g=Image.new('L',(60,60)); e=ImageDraw.Draw(g); e.fontmode='1'
    for k in range(3): e.text((10+k,8),c,255,font=f)
    g=np.array(g)>0; g|=np.roll(g,1,0); y,x=np.where(g); g=g[y.min():y.max()+1,x.min():x.max()+1]; h,w=g.shape; oy,ox=(q-h)//2,(q-w)//2
    a=np.array(im); lit=np.zeros(a.shape[:2],bool); lit[oy+1:oy+1+h,ox:ox+w]=g; a[lit]=(*top,255); on=np.zeros_like(lit); on[oy:oy+h,ox:ox+w]=g; a[on]=(*INK,255); return Image.fromarray(a)
def logo():
    im=Image.new('RGBA',(200,150)); im.alpha_composite(die(84),(58,0)); a=words('Lucky Little',16,PINK,(255,255,255),1); im.alpha_composite(a,(100-a.width//2,84))
    q=38; x=100-(4*q+3*3)//2
    for i,c in enumerate('DICE'): im.alpha_composite(tile(c,q,TILES[i]),(x+i*(q+3),104+[1,-1,2,0][i]))
    return im
N=Image.Resampling.NEAREST
if __name__=='__main__':
    l=logo(); l=l.crop((0,0,200,150)); l.save(G+'/assets/logo.png'); 
    sp=Image.new('RGBA',(640,360)); sp.alpha_composite(l.resize((400,300),N),(120,30)); sp.resize((1280,720),N).save(G+'/assets/start.png',optimize=True)
    sizes=[16,24,32,48,64,128,256]; ims=[]
    for s in sizes:
        k={16:16,24:24,32:32,48:48,64:64,128:64,256:64}[s]; ims.append((die(k) if k>40 else die(k,-.20,.30,0.,k=1.22 if k>16 else 1.35,rd=.26,s=.76)).resize((s,s),N))
    ims[-1].save(G+'/icon.png'); ims[-1].save(G+'/icon.ico',sizes=[(s,s) for s in sizes],append_images=ims[:-1])
    if len(sys.argv)>2:
        c=Image.new('RGB',(1400,760),(251,238,222)); c.paste(l.resize((800,600),N),(0,60),l.resize((800,600),N)); x=820
        for i in ims[::-1]: c.paste(i,(x,40) if i.width==256 else (x,340),i); x=820 if i.width==256 else x+i.width+16
        c.paste((28,28,34),(820,520,1390,740)); y=830
        for i in ims[::-1][1:]: c.paste(i,(y,540),i); y+=i.width+16
        c.save(sys.argv[2])
