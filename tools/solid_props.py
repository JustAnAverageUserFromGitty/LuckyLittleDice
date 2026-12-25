"""Furniture and props that stand inside one another, in a recorded play (tests/scene_dump.gd).
python tools/solid_props.py FOLDER [deep .02]   solid.py looks at what moves; this looks at what only stands there."""
import sys,json,os,time,numpy as np
D=sys.argv[1]; DEEP=float(sys.argv[sys.argv.index('deep')+1]) if 'deep' in sys.argv else .02
F=np.memmap(os.path.join(D,'faces.bin'),dtype=np.float32,mode='r').reshape(-1,3,3); M={}; mo=[]
for l in open(os.path.join(D,'scene.jsonl'),encoding='utf-8'):
    j=json.loads(l)
    if 'mesh' in j: M[j['mesh']]=(j['from'],j['n'])
    else: mo.append(j)
want={0,len(mo)//2,len(mo)-1}; al={}; cut={}; found={}; done=set(); T0=time.time(); R=np.random.default_rng(1)
def local(m):
    if m not in cut:
        a,c=M[m]; f=np.array(F[a:a+c],dtype=np.float64)
        if len(f)>5000:                                         # as coarse as needed: corners on a grid, what has no area left is dropped
            s=(f.max((0,1))-f.min((0,1))).max(); g=s/90
            f=np.round(f/g)*g; f=f[(np.linalg.norm(np.cross(f[:,1]-f[:,0],f[:,2]-f[:,0]),axis=1)>1e-9)]; f=np.unique(f.reshape(-1,9),axis=0).reshape(-1,3,3)
        cut[m]=f
    return cut[m]
def inside(p,t):
    votes=np.zeros(len(p),int)
    for ax in range(3):
        u,v=(ax+1)%3,(ax+2)%3; n=np.zeros(len(p),int)
        a,b,c=t[:,0],t[:,1],t[:,2]; d=(b[:,u]-a[:,u])*(c[:,v]-a[:,v])-(b[:,v]-a[:,v])*(c[:,u]-a[:,u]); k=np.abs(d)>1e-12; a,b,c,d=a[k],b[k],c[k],d[k]
        for i in range(0,len(p),60):
            q=p[i:i+60,None,:]+1.7e-5
            w1=((q[...,u]-a[:,u])*(c[:,v]-a[:,v])-(q[...,v]-a[:,v])*(c[:,u]-a[:,u]))/d; w2=((b[:,u]-a[:,u])*(q[...,v]-a[:,v])-(b[:,v]-a[:,v])*(q[...,u]-a[:,u]))/d
            h=a[:,ax]+w1*(b[:,ax]-a[:,ax])+w2*(c[:,ax]-a[:,ax]); n[i:i+60]=((w1>=0)&(w2>=0)&(w1+w2<=1)&(h>q[...,ax])).sum(1)
        votes+=n%2
    return votes>=2
top=lambda path: path.rsplit('/',1)[0]
for k,m in enumerate(mo):
    g=set(m['gone'])
    if g:
        for q in [q for q in al if (str(int(q)//16) if int(q)>0 else str(-int(q)//4096)) in g]: del al[q]
    for n in m['nodes']: al[n[0]]=n
    if k not in want: continue
    ps=[]
    for n in al.values():
        if n[3]&(8|16|32|64) or not ('.gltf' in n[1] or '.glb' in n[1]): continue
        x=np.array(n[4],float).reshape(4,3); f=local(n[2])
        if not len(f): continue
        w=(f.reshape(-1,3)@x[:3]+x[3]).reshape(-1,3,3); ps.append((n[1],w,w.min((0,1)),w.max((0,1)),tuple(np.round(x.ravel(),3)),n[2]))
    lo=np.array([p[2] for p in ps]); hi=np.array([p[3] for p in ps])
    for i,p in enumerate(ps):
        for j in np.nonzero((np.minimum(hi,p[3])-np.maximum(lo,p[2])).min(1)>DEEP*.5)[0]:
            q=ps[j]
            if j==i or top(p[0])==top(q[0]): continue
            key=(p[5],p[4],q[5],q[4])
            if key in done: continue
            done.add(key)
            c=p[1].reshape(-1,3); c=c[((c>q[2])&(c<q[3])).all(1)]
            if not len(c): continue
            if len(c)>240: c=c[R.choice(len(c),240,False)]
            s=c[inside(c,q[1])]
            if not len(s): continue
            e=q[1].reshape(-1,3); e=np.concatenate([e,q[1].mean(1)])
            d=np.array([np.linalg.norm(e-z,axis=1).min() for z in s]); b=int(d.argmax())
            if d[b]<DEEP: continue
            name=(p[0][-60:],q[0][-60:]); o=found.get(name)
            if o is None or d[b]>o[0]: found[name]=(float(d[b]),s[b],m['t'],len(s),len(c))
print("PROPS %d inside one another, %.0f s"%(len(found),time.time()-T0))
for n,e in sorted(found.items(),key=lambda e:-e[1][0]): print("  %.3f m  %-60s in %-60s at (%s)  %.0f s  %d of %d"%(e[0],n[0],n[1]," ".join("%.2f"%v for v in e[1]),e[2],e[3],e[4]))
