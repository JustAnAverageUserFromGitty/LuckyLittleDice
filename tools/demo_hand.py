"""The hand that shows the way in the demo: python tools/demo_hand.py game. Drawn dot by dot in Pip's colours and light, pointing up and to the left. With two more words (a preview file and 'down') it points down instead."""
import sys,numpy as np
from PIL import Image
from logo import TONES,INK
n=32; down=len(sys.argv)>3; T=np.radians(26)
y,x=np.mgrid[0:n,0:n]; X=(x+.5)/n*2.1-.66; Y=1.18-(y+.5)/n*2.1; Y=Y[::-1] if down else Y; u=X*np.cos(T)+Y*np.sin(T); v=-X*np.sin(T)+Y*np.cos(T)
def cap(a,b,ra,rb):
    a,b=np.array(a),np.array(b); w=b-a; k=np.clip(((u-a[0])*w[0]+(v-a[1])*w[1])/(w@w),0,1); return np.hypot(u-a[0]-k*w[0],v-a[1]-k*w[1]),ra+(rb-ra)*k
#       from        to         thick      how far forward
parts=[((.27,-.50),(.27,-.42),.45,.43,.00),                                  # the back of the hand
       ((.62,-.10),(.60,-.34),.135,.13,.10),((.41,.00),(.39,-.28),.15,.14,.14),((.18,.04),(.17,-.24),.155,.15,.18),   # little, ring, middle: folded in
       ((-.06,-.18),(-.065,.66),.17,.145,.24),                              # the one that points
       ((-.17,-.62),(.16,-.30),.17,.125,.34)]                               # the thumb, laid over them
z=np.full((n,n),-9.); who=np.full((n,n),-1)
for i,(a,b,ra,rb,up) in enumerate(parts):
    d,r=cap(a,b,ra,rb); h=np.where(d<r,np.sqrt(np.maximum(r*r-d*d,0))*(1. if i else .5)+up,-9.); m=h>z; z[m]=h[m]; who[m]=i
on=who>=0; gy,gx=np.gradient(np.where(on,z,0.)); s=2.1/n
o=np.zeros((n,n,4),np.uint8); lam=np.zeros((n,n))
for i,(a,b,ra,rb,up) in enumerate(parts):
    f=.004; d0,r0=cap(a,b,ra,rb); hh=lambda: np.sqrt(np.maximum(r0*r0-d0*d0,1e-4)); g=np.gradient(hh()); N=np.stack([-g[1]/s,g[0]/s,np.ones((n,n))],-1); N/=np.linalg.norm(N,axis=-1,keepdims=True)
    L=np.array([-.5,.6,.62]); lam=np.where(who==i,N@(L/np.linalg.norm(L)),lam)
o[...,:3]=TONES[np.clip(np.floor((lam+.15)*3.7),0,4).astype(int)]; o[...,3]=255*on
line=np.zeros((n,n),bool)                                                     # where one finger lies on another
for dy,dx in [(0,1),(1,0),(0,-1),(-1,0)]:
    w2=np.roll(who,(dy,dx),(0,1)); z2=np.roll(z,(dy,dx),(0,1)); line|=on&(w2>=0)&(w2!=who)&(z2>z+.02)&~((who==0)&(w2==4)&(v<-.25))
o[line]=(176,84,124,255)
nail,nr=cap((-.075,.67),(-.072,.60),.07,.07); o[(nail<nr)&(who==4)]=(255,240,246,255)
g=np.zeros_like(on)
for dy,dx in [(0,1),(1,0),(0,-1),(-1,0)]: g|=np.roll(on,(dy,dx),(0,1))
o[g&~on]=(*INK,255); im=Image.fromarray(o); im.save(sys.argv[1]+'/assets/demo_hand%s.png'%('_down' if down else '')); a=o[...,3]>0; ys,xs=np.where(a); print(im.size,xs.min(),xs.max(),ys.min(),ys.max(),'tip',xs[ys==ys.min()].mean(),ys.min())
if len(sys.argv)>2: c=Image.new('RGB',(480,400),(251,238,222)); q=im.resize((384,384),0); c.paste(q,(0,8),q); q=im.resize((64,64),0); c.paste(q,(400,20),q); c.save(sys.argv[2])
