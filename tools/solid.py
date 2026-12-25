"""What hangs in the air, and what goes through something else, in a scene that tests/scene_dump.gd has written down.
  python tools/solid.py FOLDER [float] [clip] [gap .012] [deep .012] [skip word,word]
FOLDER holds faces.bin and scene.jsonl. Nothing here decides anything: it makes a list, and somebody looks at the place."""
import sys,json,os,time
spent={}; MOMENTS=1000; PART=0; OF=1
import numpy as np
A=sys.argv[1:]
def opt(n,d): return type(d)(A[A.index(n)+1]) if n in A else d
GAP=opt('gap',.012); DEEP=opt('deep',.016); SKIP=[w for w in opt('skip','').split(',') if w]
want_float='float' in A or 'clip' not in A; want_clip='clip' in A or 'float' not in A
D=A[0]
F=np.memmap(os.path.join(D,'faces.bin'),dtype=np.float32,mode='r').reshape(-1,3,3)      # read as needed: four of these run at once
meshes={}; moments=[]
for l in open(os.path.join(D,'scene.jsonl'),encoding='utf-8'):
    j=json.loads(l)
    if 'mesh' in j: meshes[j['mesh']]=(j['from'],j['n'])
    else: moments.append(j)

def groups(f):
    """triangles that share a corner belong together"""
    v=np.round(f.reshape(-1,3)*4000).astype(np.int64)
    _,ix=np.unique(v,axis=0,return_inverse=True); ix=ix.reshape(-1,3)
    n=ix.max()+1; lab=np.arange(n)
    e=np.concatenate([ix[:,[0,1]],ix[:,[1,2]]])
    while True:
        m=np.minimum(lab[e[:,0]],lab[e[:,1]]); new=lab.copy()
        np.minimum.at(new,e[:,0],m); np.minimum.at(new,e[:,1],m)
        new=new[new]; new=new[new]
        if (new==lab).all(): break
        lab=new
    t=lab[ix[:,0]]
    u,inv=np.unique(t,return_inverse=True)
    if len(u)>30: return [np.arange(len(f))]          # a heap of blades or leaves: one thing
    o=np.argsort(inv,kind='stable'); c=np.bincount(inv)
    return np.split(o,np.cumsum(c)[:-1])
_parts={}
def parts(mesh,whole):
    if mesh not in _parts:
        a,n=meshes[mesh]; f=np.array(F[a:a+n])
        if n: 
            ar=np.linalg.norm(np.cross(f[:,1]-f[:,0],f[:,2]-f[:,0]),axis=1); f=f[ar>1e-12]
        _parts[mesh]=[] if len(f)==0 else [f] if whole else [f[g] for g in groups(f)]
    return _parts[mesh]

class P:
    __slots__=('id','path','flag','f','lo','hi','ver','node','n','tlo','thi')
    def boxes(s):
        if s.tlo is None: s.tlo=s.f.min(1); s.thi=s.f.max(1)
        return s.tlo,s.thi
def coarse(w,g=.005):
    """a very fine skin, on a grid of 5 mm: the faults looked for are more than twice that"""
    q=np.round(w/g).astype(np.int64); a,b,c=q[:,0],q[:,1],q[:,2]
    ok=(a!=b).any(1)&(b!=c).any(1)&(a!=c).any(1); q=q[ok]
    if len(q)==0: return w
    _,i=np.unique(q.reshape(-1,9),axis=0,return_index=True)
    return q[i].astype(np.float64)*g
def swarm(nodes,ver):
    """leaves, blades, needles: hundreds of the same make one thing"""
    x=np.array([n[4] for n in nodes],dtype=np.float64).reshape(-1,4,3); out=[]
    for mesh in {n[2] for n in nodes}:
        f=[q for q in parts(mesh,True)]
        if not f: continue
        y=x[[n[2]==mesh for n in nodes]]; v=f[0].reshape(-1,3).astype(np.float64)
        out.append((np.einsum('vi,nij->nvj',v,y[:,:3])+y[:,3][:,None]).reshape(-1,3,3))
    if not out: return []
    w=np.concatenate(out); p=P(); p.id=(nodes[0][0],0); p.path=nodes[0][1].split('#')[0]+'#all'; p.flag=nodes[0][3]; p.f=w
    p.lo=w.min((0,1)); p.hi=w.max((0,1)); p.ver=ver; p.node=nodes[0][0]; p.n=len(w); p.tlo=None
    return [p]
def build(node,ver):
    id_,path,mesh,flag,x=node
    if flag&(8|32) or any(w in path for w in SKIP): return []
    x=np.array(x,dtype=np.float64).reshape(4,3)
    out=[]
    for i,f in enumerate(parts(mesh,bool(flag&1))):
        w=(f.reshape(-1,3).astype(np.float64)@x[:3]+x[3]).reshape(-1,3,3)
        if len(w)>6000: w=coarse(w)
        if np.linalg.det(x[:3])>0: w=w[:,::-1]            # Godot's front is clockwise: now cross(b-a,c-a) points outwards
        c=w.mean((0,1)); vol=((w[:,0]-c)*np.cross(w[:,1]-c,w[:,2]-c)).sum()/6
        if vol<0 and (w.max((0,1))-w.min((0,1))).max()<3. and -vol>2e-7: w=w[:,::-1]
        p=P(); p.id=(id_,i); p.path=path; p.flag=flag; p.f=w; p.lo=w.min((0,1)); p.hi=w.max((0,1)); p.ver=ver; p.node=id_; p.n=len(w); p.tlo=None
        if (p.hi-p.lo).max()<.012: continue
        out.append(p)
    return out

def seg_seg(p1,q1,p2,q2):
    d1=q1-p1; d2=q2-p2; r=p1-p2
    a=(d1*d1).sum(-1)+1e-18; e=(d2*d2).sum(-1)+1e-18; f=(d2*r).sum(-1); c=(d1*r).sum(-1); b=(d1*d2).sum(-1)
    den=a*e-b*b
    s=np.where(den>1e-14,np.clip((b*f-c*e)/np.where(den>1e-14,den,1),0,1),0.)
    t=np.clip((b*s+f)/e,0,1); s=np.clip((b*t-c)/a,0,1)
    return ((p1+d1*s[...,None]-p2-d2*t[...,None])**2).sum(-1)
def pt_tri(p,t):
    """squared distance of points to triangles, row by row (Ericson)"""
    a,b,c=t[...,0,:],t[...,1,:],t[...,2,:]
    n=np.cross(b-a,c-a); nn=(n*n).sum(-1)+1e-24
    d=((p-a)*n).sum(-1)
    q=p-n*(d/nn)[...,None]
    def side(u,v): return (np.cross(v-u,q-u)*n).sum(-1)>=0
    inside=side(a,b)&side(b,c)&side(c,a)
    def seg(u,v):
        w=v-u; s=np.clip(((p-u)*w).sum(-1)/((w*w).sum(-1)+1e-18),0,1); return ((p-u-w*s[...,None])**2).sum(-1)
    return np.where(inside,d*d/nn,np.minimum(np.minimum(seg(a,b),seg(b,c)),seg(c,a))),inside,d/np.sqrt(nn)
def pierce(s,e,t):
    """do the lines s-e go through the triangles t? where"""
    a=t[:,0]; e1=t[:,1]-a; e2=t[:,2]-a; d=e-s
    h=np.cross(d,e2); k=(e1*h).sum(-1); ok=np.abs(k)>1e-14; g=1/np.where(ok,k,1)
    q=s-a; u=g*(q*h).sum(-1); z=np.cross(q,e1); v=g*(d*z).sum(-1); w=g*(e2*z).sum(-1)
    return ok&(u>=0)&(v>=0)&(u+v<=1)&(w>=0)&(w<=1),s+d*w[:,None]
def near_pairs(p,q,tol,most=400000):
    pl,ph=p.boxes(); ql,qh=q.boxes()
    a=np.nonzero(((ph>=q.lo-tol)&(pl<=q.hi+tol)).all(1))[0]; b=np.nonzero(((qh>=p.lo-tol)&(ql<=p.hi+tol)).all(1))[0]
    if len(a)==0 or len(b)==0: return a[:0],b[:0]
    ia=[];ib=[];n=0
    step=max(1,int(4e6//max(1,len(b))))
    for k in range(0,len(a),step):
        aa=a[k:k+step]
        m=((ph[aa][:,None]>=ql[b][None]-tol)&(pl[aa][:,None]<=qh[b][None]+tol)).all(2)
        i,j=np.nonzero(m); ia.append(aa[i]); ib.append(b[j]); n+=len(i)
        if n>most: break
    return np.concatenate(ia),np.concatenate(ib)
def touch(p,q,tol=GAP):
    ia,ib=near_pairs(p,q,tol)
    for k in range(0,len(ia),4000):
        s=p.f[ia[k:k+4000]]; t=q.f[ib[k:k+4000]]
        for i in range(3):
            if (pt_tri(s[:,i],t)[0]<tol*tol).any() or (pt_tri(t[:,i],s)[0]<tol*tol).any(): return True
            if pierce(s[:,i],s[:,(i+1)%3],t)[0].any() or pierce(t[:,i],t[:,(i+1)%3],s)[0].any(): return True
        for i in range(3):
            for j in range(3):
                if (seg_seg(s[:,i],s[:,(i+1)%3],t[:,j],t[:,(j+1)%3])<tol*tol).any(): return True
    return False
def crossing(p,q):
    """points where the skins of the two go through each other"""
    ia,ib=near_pairs(p,q,0.,most=250000)
    pts=[];ta=[];tb=[]
    for k in range(0,len(ia),20000):
        a=ia[k:k+20000]; b=ib[k:k+20000]; s=p.f[a]; t=q.f[b]
        for i in range(3):
            for (x,y,z) in ((s,t,0),(t,s,1)):
                h,w=pierce(x[:,i],x[:,(i+1)%3],y)
                if h.any(): pts.append(w[h]); ta.append(a[h]); tb.append(b[h])
    if not pts: return None
    return np.concatenate(pts),np.concatenate(ta),np.concatenate(tb)
def sunk(p,q,pts,tq):
    """how far corners of p lie behind the skin of q, near where they cross"""
    v=p.f.reshape(-1,3); lo=pts.min(0)-.12; hi=pts.max(0)+.12
    v=v[((v>=lo)&(v<=hi)).all(1)]
    if len(v)==0: return 0.,None
    v=np.unique(np.round(v,4),axis=0)
    rng=np.random.default_rng(1)
    if len(v)>420: v=v[rng.choice(len(v),420,replace=False)]
    if len(pts)>150: pts=pts[rng.choice(len(pts),150,replace=False)]
    near=(((v[:,None]-pts[None])**2).sum(2).min(1)<.12**2); v=v[near]
    if len(v)==0: return 0.,None
    ql,qh=q.boxes(); c=np.nonzero(((qh>=v.min(0)-.12)&(ql<=v.max(0)+.12)).all(1))[0]
    if len(c)>900:                                     # roughly, with some of its skin; and then the deepest corners with all of it
        s=q.f[rng.choice(c,900,replace=False)]
        d2,_,sd=pt_tri(np.repeat(v[:,None],900,1),np.repeat(s[None],len(v),0)); i=d2.argmin(1); r=np.arange(len(v))
        v=v[np.argsort(-np.where(sd[r,i]<0,np.sqrt(d2[r,i]),0.))[:40]]
        c=np.nonzero(((qh>=v.min(0)-.12)&(ql<=v.max(0)+.12)).all(1))[0]
        if len(c)>9000: c=rng.choice(c,9000,replace=False)
    best=np.zeros(len(v))
    t=q.f[c]
    # Boards: for each side that is really pierced, how far he sticks out behind it. The least of them is what it goes through.
    pierced=np.nonzero(np.isin(c,tq))[0]
    nrm=np.cross(t[:,1]-t[:,0],t[:,2]-t[:,0]); nrm/=np.linalg.norm(nrm,axis=1)[:,None]+1e-12
    sides={}
    for i in pierced[:400]: sides.setdefault(tuple(np.round(nrm[i]*3).astype(int)),[]).append(i)
    for k in range(0,len(v),max(1,int(1e6//len(c)))):
        vv=v[k:k+max(1,int(1e6//len(c)))]
        d2,ins,sd=pt_tri(np.repeat(vv[:,None],len(c),1),np.repeat(t[None],len(vv),0))
        i=d2.argmin(1); r=np.arange(len(vv))
        dist=np.sqrt(d2[r,i]); behind=sd[r,i]<-1e-6
        a=np.where(behind,dist,0.)
        best[k:k+len(vv)]=a
    i=best.argmax(); d,at=float(best[i]),v[i]
    least=9.;where=None
    for g in sides.values():
        tt=t[g]; far=0.;w=None
        for x in np.array_split(np.arange(len(v)),max(1,len(v)*len(g)//400000)):
            if len(x)==0: continue
            _,ins,sd=pt_tri(np.repeat(v[x][:,None],len(g),1),np.repeat(tt[None],len(x),0))
            b=np.where(ins&(sd<0)&(sd>-.12),-sd,0.).max(1); j=b.argmax()
            if b[j]>far: far=float(b[j]);w=v[x][j]
        if far<least: least=far;where=w
    if least<9. and least>d: d,at=least,where
    return d,at

def real(g,others):
    """the distance itself"""
    v=np.concatenate([p.f.reshape(-1,3) for p in g]); v=np.unique(np.round(v,3),axis=0); rng=np.random.default_rng(1)
    if len(v)>200: v=v[rng.choice(len(v),200,replace=False)]
    least=9.
    for q in others:
        a,b=q.boxes(); c=np.nonzero(((b>=v.min(0)-.6)&(a<=v.max(0)+.6)).all(1))[0]
        if len(c)==0: continue
        if len(c)>1500: c=rng.choice(c,1500,replace=False)
        for x in np.array_split(v,max(1,len(v)*len(c)//200000)): least=min(least,float(np.sqrt(pt_tri(np.repeat(x[:,None],len(c),1),np.repeat(q.f[c][None],len(x),0))[0].min())))
    return least
def fig(path): return path.split('|')[1] if '|' in path else ''
def kin(path):
    """parts of one lamp, one door, one plant: what they share, if it is more than the room"""
    a=path.split(' (')[0].split('|')[0].split('#')[0].split('/')
    return '/'.join(a[:-1]) if len(a)>2 else ''
def short(path): return path.split('|')[0]
turn=0; looked={}; allp={}; hang={}; clip={}; cache={}; moving=set()
for k,m in enumerate(moments):
    for n in m['nodes']:
        if n[3]&3: moving.add(n[0])
if 'only' in A: MOMENTS=opt('only',1000)
moments=moments[:MOMENTS]
if 'part' in A: PART,OF=[int(x) for x in A[A.index('part')+1].split('/')]
for k,m in enumerate(moments):
    gone=set(m['gone'])
    if gone:
        for id_ in list(allp):
            i=int(id_); base=str(i//16) if i>0 else str((-i)//4096)
            if base in gone: del allp[id_]
    fresh=set()
    many={}
    for n in m['nodes']:
        if n[3]&4: many.setdefault(n[1].split('#')[0]+str((-int(n[0]))//4096),[]).append(n)
        else: allp[n[0]]=build(n,k); fresh.add(n[0])
    for g in many.values():
        if len(g)>40: allp[g[0][0]]=[] if g[0][3]&(8|32) else swarm(g,k)
        else:
            for n in g: allp[n[0]]=build(n,k)
    ps=[p for l in allp.values() for p in l]
    if not ps: continue
    lo=np.array([p.lo for p in ps]); hi=np.array([p.hi for p in ps]); size=(hi-lo).max(1)
    if want_float and (k%2==0 or k==len(moments)-1):
        ground=np.array([size[i]>3. or bool(p.flag&64) for i,p in enumerate(ps)])
        todo=list(np.nonzero(ground)[0]); left=~ground
        while todo:
            i=todo.pop(); p=ps[i]
            c=np.nonzero(left&((hi>=p.lo-GAP)&(lo<=p.hi+GAP)).all(1))[0]
            for j in c:
                q=ps[j]; key=(p.id,p.ver,q.id,q.ver)
                t=cache.get(key)
                if t is None: t=cache[key]=touch(q,p)
                if t: left[j]=False; todo.append(j)
        rest=np.nonzero(left)[0]
        # what hangs together hangs as one
        seen=set()
        for i in rest:
            if i in seen: continue
            grp=[i]; st=[i]; seen.add(i)
            while st:
                a=st.pop(); p=ps[a]
                for j in rest:
                    if j in seen or not ((hi[j]>=p.lo-GAP)&(lo[j]<=p.hi+GAP)).all(): continue
                    q=ps[j]; key=(p.id,p.ver,q.id,q.ver); t=cache.get(key)
                    if t is None: t=cache[key]=touch(q,p)
                    if t: seen.add(j); grp.append(j); st.append(j)
            g=[ps[j] for j in grp]
            if all(p.flag&16 for p in g): continue
            l=lo[grp].min(0); h=hi[grp].max(0)
            c=(l+h)/2
            d=np.maximum(np.maximum(lo-h,l-hi),0); d=np.sqrt((d*d).sum(1)); d[rest]=9.
            big=max(g,key=lambda p:float(np.prod(p.hi-p.lo+.01)))
            if short(big.path) not in hang: true_=real(g,[ps[j] for j in np.argsort(d)[:14] if d[j]<.6])
            name=short(big.path)
            key=name
            e=hang.setdefault(key,{'n':0,'first':m['t'],'phase':m['phase'],'at':c,'size':h-l,'k':k,'gap':true_,'to':short(ps[int(d.argmin())].path),'cam':float(np.linalg.norm(c-np.array(m['cam'][:3]))),'k':k,'parts':len(g),'spots':set(),'moves':big.node in moving})
            e['n']+=1; e['spots'].add(tuple(np.round(c,1)))
    # Every moment in which he takes hold of something, and every second of the others.
    turn+=int(m.get("why")=="grip" or k%2==0)
    if want_clip and (m.get("why")=="grip" or k%2==0) and turn%OF==PART:
        act=[i for i,p in enumerate(ps) if p.node in moving and (p.node in fresh or k==0)]
        for i in act:
            p=ps[i]
            c=np.nonzero(((hi>=p.lo)&(lo<=p.hi)).all(1))[0]
            for j in c:
                q=ps[j]
                if j==i or q.node==p.node or (q.node in moving and q.node in fresh and j<i): continue
                if p.flag&16 or q.flag&16: continue
                if fig(p.path) and fig(p.path)==fig(q.path): continue
                if kin(p.path)==kin(q.path)!='' or p.flag&q.flag&64 and ('Sleeve' in p.path+q.path and ('jumper' in p.path+q.path or 'Hand' in p.path+q.path)): continue
                key=(short(p.path),short(q.path)); looked[key]=looked.get(key,0)+1
                if looked[key]>14 and looked[key]%5: continue
                t0=time.time()
                x=crossing(p,q)
                spent[key]=spent.get(key,0.)+time.time()-t0
                if x is None: continue
                t0=time.time(); d1,a1=sunk(p,q,x[0],x[2]); d2,a2=sunk(q,p,x[0],x[1])
                d,at=(d1,a1) if d1>=d2 else (d2,a2)
                spent[key]+=time.time()-t0
                if d<DEEP: continue
                e=clip.setdefault(key,{'n':0,'d':0.})
                e['n']+=1
                if d>e['d']: e.update(d=d,at=at,t=m['t'],phase=m['phase'],k=k,cam=float(np.linalg.norm(at-np.array(m['cam'][:3]))),his=(p.flag|q.flag)&64)
print("SOLID %d moments, %.0f to %.0f s"%(len(moments),moments[0]['t'],moments[-1]['t']))
v=lambda a:"(%s)"%" ".join("%.2f"%x for x in a)
if want_float:
    r=sorted(hang.items(),key=lambda e:-e[1]['gap'])
    print("HANGS %d"%len(r))
    json.dump([dict(kind='hangs',name=n,d=e['gap'],at=list(map(float,e['at'])),k=e['k'],n=e['n'],t=e['first'],phase=e['phase'],other=e['to'],his=0) for n,e in r],open(os.path.join(D,'found_f.json'),'w'))
    for n,e in r: print("  gap %.3f  %-58s n %-3d %s size %s first %.1fs %s  from him %.1f m, nearest %s%s%s"%(e['gap'],n[-58:],e['n'],v(e['at']),v(e['size']),e['first'],e['phase'],e['cam'],e['to'][-40:],"  MOVES" if e['moves'] else "","  %d spots"%len(e['spots']) if len(e['spots'])>1 else ""))
if want_clip:
    r=sorted(clip.items(),key=lambda e:-e[1]['d'])
    print("THROUGH %d"%len(r))
    json.dump([dict(kind='through',name=n[0],other=n[1],d=e['d'],at=list(map(float,e['at'])),k=e['k'],n=e['n'],t=e['t'],phase=e['phase'],his=int(bool(e['his']))) for n,e in r],open(os.path.join(D,'found_c%d.json'%PART),'w'))
    for n,e in r: print("  %.3f m  %-46s in %-46s n %-3d at %s %.1fs %s  from him %.1f m%s"%(e['d'],n[0][-46:],n[1][-46:],e['n'],v(e['at']),e['t'],e['phase'],e['cam'],"  HIS" if e['his'] else ""))

if 'time' in A:
    for n,x in sorted(spent.items(),key=lambda e:-e[1])[:14]: print('TIME %.1f s  %s  |  %s  x%d'%(x,n[0][-50:],n[1][-50:],looked[n]))
