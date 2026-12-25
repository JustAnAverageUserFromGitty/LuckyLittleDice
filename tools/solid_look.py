"""Circles what tools/solid.py has found, in the pictures tests/scene_dump.gd took at those moments.
  python tools/solid_look.py FOLDER OUT.jpg [deep .02] [from 0]
Only what lies in the picture and near enough to be seen. Prints the numbers that stand in the circles."""
import sys,os,json,glob
import numpy as np
from PIL import Image,ImageDraw
A=sys.argv[1:]; D=A[0]
opt=lambda n,d:type(d)(A[A.index(n)+1]) if n in A else d
DEEP=opt('deep',.02); FROM=opt('from',0)
mo=[j for j in map(json.loads,open(os.path.join(D,'scene.jsonl'),encoding='utf-8')) if 'moment' in j]
best={}
for p in glob.glob(os.path.join(D,'found_*.json')):
    for e in json.load(open(p)):
        k=(e['kind'],)+tuple(sorted((e['name'],e['other']))) if e['kind']=='through' else (e['kind'],e['name'])
        if k not in best or e['d']>best[k]['d']: best[k]=e
def where(e):
    m=mo[e['k']]; b=np.array(m['basis']).reshape(4,3); p=np.linalg.solve(b[:3].T,np.array(e['at'])-b[3])
    if p[2]>-.08: return None
    f=1/np.tan(np.radians(m['fov'])/2); x=p[0]/-p[2]*f*9/16; y=p[1]/-p[2]*f
    return ((x+1)/2,(1-y)/2,-p[2]) if abs(x)<1.02 and abs(y)<1.02 else None
rows=[]; unseen=0
for e in best.values():
    if e['kind']=='through' and e['d']<DEEP or e['kind']=='hangs' and e['d']<.012: continue
    w=where(e)
    if w is None or w[2]>9.: unseen+=1; continue
    rows.append((e,w))
rows.sort(key=lambda r:-r[0]['d']/max(.6,r[1][2]))
print('%d in the picture, %d not'%(len(rows),unseen))
W,H=640,360; tiles=[]
for i,(e,w) in enumerate(rows[FROM:FROM+20]):
    im=Image.open(os.path.join(D,'m%03d.jpg'%e['k'])).convert('RGB').resize((W,H)); d=ImageDraw.Draw(im); x,y=w[0]*W,w[1]*H; r=max(9,min(60,e['d']/w[2]*H))
    d.ellipse((x-r,y-r,x+r,y+r),outline=(255,40,40),width=2); d.rectangle((0,0,40,15),fill=(0,0,0)); d.text((3,2),str(i+FROM),fill=(255,255,0)); tiles.append(im)
    print('%2d %-7s %.3f m  %s  |  %s  n %d  at (%s)  %.1f s %s  %.1f m away%s'%(i+FROM,e['kind'],e['d'],e['name'][-44:],e['other'][-44:],e['n'],' '.join('%.2f'%q for q in e['at']),e['t'],e['phase'],w[2],'  HIS' if e['his'] else ''))
if tiles:
    c=4; s=Image.new('RGB',(W*c,H*((len(tiles)+c-1)//c)))
    for i,t in enumerate(tiles): s.paste(t,(i%c*W,i//c*H))
    s.save(A[1],quality=84)
