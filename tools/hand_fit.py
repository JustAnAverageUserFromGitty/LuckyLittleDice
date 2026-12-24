"""The finger angles of game/scripts/rooms/grips.gd. For every grip it looks for the bends of all fifteen joints with which each pad lies
flat on the thing, the thumb presses against the fingers from the other side, and no finger goes through another or through the thing.
    python tools/hand_fit.py pads | edge | side | wrap
It prints what it found, size by size, and takes a few minutes. The tables in grips.gd were written from that and then looked at
(game/tests/grip_bench.gd draws them). It changes no file. The skeleton is tools/hand_rest.json, printed by tools/hand_rest.gd:
    godot --headless --path game -s ../tools/hand_rest.gd"""
import json, os, sys, numpy as np
J=json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'hand_rest.json')))
def M(q): m=np.eye(4); m[:3,0]=q[0:3]; m[:3,1]=q[3:6]; m[:3,2]=q[6:9]; m[:3,3]=q[9:12]; return m
HAND=M(J['hand']); REST=[[M(k) for k in f] for f in J['rest']]
PAD=[.0095,.0080,.0070]; TIP=.021
def R(ax,a):
    c,s=np.cos(a),np.sin(a); m=np.eye(4)
    if ax==0: m[1:3,1:3]=[[c,-s],[s,c]]
    elif ax==1: m[0,0]=c;m[0,2]=s;m[2,0]=-s;m[2,2]=c
    else: m[0:2,0:2]=[[c,-s],[s,c]]
    return m
def chain(f,b,out=0.,rnd=0.):
    at=HAND.copy(); P=[];N=[]
    for k in range(3):
        at=at@REST[f][k]
        if k==0 and rnd: at=at@R(1,rnd)
        if k==0 and out: at=at@R(2,out)
        at=at@R(0,-b[k]); P.append(at[:3,3].copy()); n=-at[:3,2]; N.append(n/np.linalg.norm(n))
    y=at[:3,1]/np.linalg.norm(at[:3,1]); P.append(P[2]+y*TIP); return P,N
def pad(f,b,out=0.,rnd=0.,u=.62):
    P,N=chain(f,b,out,rnd); return P[2]+(P[3]-P[2])*u+N[2]*PAD[2],N[2],P,N
unit=lambda v:v/(np.linalg.norm(v)+1e-9)
def segd(a,b,c,d,n=7):
    s=np.linspace(0,1,n)[:,None]; A=a+(b-a)*s; B=c+(d-c)*s; return np.sqrt(((A[:,None]-B[None])**2).sum(2)).min()
def over(x,lo,hi): return max(0,lo-x)**2+max(0,x-hi)**2
def evolve(f,x0,sig,lo,hi,rng,it=260,lam=26):
    m=np.array(x0,float); s=np.array(sig,float); best=(f(m),m.copy())
    for g in range(it):
        X=np.clip(m+rng.normal(size=(lam,len(m)))*s,lo,hi); F=np.array([f(x) for x in X]); o=np.argsort(F)[:7]; E=X[o]
        w=np.log(7.5)-np.log(np.arange(1,8)); w/=w.sum(); new=(E*w[:,None]).sum(0)
        s=.82*s+.18*np.sqrt((w[:,None]*(E-m)**2).sum(0))*1.25+1e-5; m=new
        if F[o[0]]<best[0]: best=(F[o[0]],X[o[0]].copy())
    return best
# x: i0 i1 m0 m1 r0 r1 l0 l1 dip | tout tround t0 t1 t2
LO=np.array([-.25,.0]*4+[-.25, -1.0,-.9,-.1,-.25,-.35]); HI=np.array([1.35,1.5]*4+[.25, 1.0,1.1,.35,.8,1.0])
def unpack(x): return [[x[2*i],x[2*i+1],.55*x[2*i+1]+x[8]] for i in range(4)],x[9:11],x[11:14]
def posture(x):
    c=0
    for i in range(4): c+=.02*(x[2*i]-.55)**2+.02*(x[2*i+1]-.55)**2+(.3*(x[2*i]-x[2*i-2])**2+.3*(x[2*i+1]-x[2*i-1])**2 if i else 0)
    return c+.03*x[9]**2+.02*x[10]**2+.05*x[11]**2+.03*(x[12]-.25)**2+.03*(x[13]-.25)**2+.05*x[8]**2
def crash(F,T,skip=True):
    c=0
    for P in F:
        for k in range(3):
            for j in range(3):
                if skip and k==2 and j==2: continue
                c+=max(0,.0165-segd(P[k],P[k+1],T[j],T[j+1]))**2*2e4
    return c
def pads(w):
    def f(x):
        b,(to,tr),tb=unpack(x); q=[pad(i,b[i]) for i in range(4)]; tp,tn,TP,_=pad(4,tb,to,tr)
        c=(q[0][0]+q[1][0])/2; a=unit(c-tp); v=np.dot(c-tp,a)
        # thumb opposite the gap between the first and the middle finger
        N=unit(q[0][1]+q[1][1]); cost=((v-w)*400)**2*.02 if w>.004 else ((v-w)*400)**2*.02
        cost+=1.5*(1-np.dot(-N,a))+1.5*(1-np.dot(tn,a))
        for i,k in ((0,1.),(1,1.),(2,.6),(3,.35)): cost+=k*(np.dot(q[i][0]-c,a)*250)**2*.01+.12*k*(1-np.dot(-q[i][1],a))
        return cost+posture(x)+crash([z[2] for z in q],TP)
    return f
def edge(h):
    # a wall with its outside e1, a top e2: pads of the fingers on the wall, the thumb over the edge on the top, everything else outside
    def f(x):
        b,(to,tr),tb=unpack(x); q=[pad(i,b[i]) for i in range(4)]; tp,tn,TP,_=pad(4,tb,to,tr)
        e1=np.array([0,np.cos(x[14]),-np.sin(x[14])]); e2=unit(-tn-e1*np.dot(-tn,e1)); c=(q[0][0]+q[1][0]+q[2][0])/3; d=tp-c; e3=np.cross(e1,e2)
        cost=3*(1-np.dot(-tn,e2))+((np.dot(d,e1)+.018)*200)**2*.03+((np.dot(d,e2)-h)*300)**2*.02+(max(0,abs(np.dot(d,e3))-.045)*200)**2*.02
        for i in range(4):
            cost+=(np.dot(q[i][0]-c,e1)*250)**2*.012+.25*(1-np.dot(-q[i][1],e1))
            for P in q[i][2][:3]: cost+=(max(0,.009-np.dot(P-c,e1))*300)**2*.05
            for P in q[i][2]: cost+=(max(0,np.dot(P-tp,e2)+.0)*200)**2*.01
        for P,m in ((np.array([-.025,-.02,-.01]),.004),(np.array([.025,-.02,-.01]),.004),(np.array([0,-.02,.03]),.004),(np.array([0,0,.06]),.03),(TP[0],.008)): cost+=(max(0,m-np.dot(P-c,e1))*300)**2*.05
        # the thumb crosses the edge above it, not through the corner
        for u in np.linspace(0,1,7):
            for j in (0,1,2):
                P=TP[j]+(TP[j+1]-TP[j])*u; cost+=(max(0,min((.012,.0095,.0085)[j]-np.dot(P-c,e1),h+(.012,.0095,.0075)[j]-np.dot(P-c,e2)))*300)**2*.12
        return cost+.4*posture(x)+crash([z[2] for z in q],TP)
    return f
def ang(r):
    # bar: through (0,-y0,z0), along u
    def make(y0,z0,qq=.20):
        return np.array([0,-y0,z0]),unit(np.array([np.cos(qq),0,np.sin(qq)]))
    return make
def linedist(a,b,c,u,n=9):
    s=np.linspace(0,1,n)[:,None]; A=a+(b-a)*s-c; A=A-np.outer(A@u,u); return np.sqrt((A**2).sum(1)).min()
def wrap(r,rng,mx=(1.45,1.80,1.15)):
    best=None
    for z0 in (-.024,-.030,-.036):
        y0=.0215+r; c,u=np.array([0,-y0,z0]),unit(np.array([np.cos(.2),0,np.sin(.2)]))
        B=[]
        for i in range(4):
            b=[-.2,0.,0.]
            for k in range(3):
                lo=b[k]
                for v in np.arange(lo,mx[k],.02):
                    t=b.copy(); t[k]=v
                    if k<1: t[1]=.12; t[2]=.05
                    if k==1: t[2]=.05
                    P,N=chain(i,t); hitb=linedist(P[k],P[k+1],c,u)<r+PAD[k]-.0004
                    hitp=k>0 and P[k+1][1]>-.030 and P[k+1][2]>-.045
                    if hitb or hitp: break
                    b[k]=v
            B.append(b)
        F=[chain(i,B[i])[0] for i in range(4)]
        def f(x):
            tp,tn,TP,_=pad(4,x[2:5],x[0],x[1]); d=tp-c; d=d-u*np.dot(d,u); dist=np.linalg.norm(d); inw=-unit(d)
            cost=1.0*(1-np.dot(tn,inw))
            for j in range(3): cost+=(max(0,r+PAD[j]-linedist(TP[j],TP[j+1],c,u))*400)**2
            for P in F:
                for k in range(3):
                    for j in range(3): cost+=(max(0,.0160-segd(P[k],P[k+1],TP[j],TP[j+1]))*400)**2
            gap=min(dist-r-PAD[2], min(segd(P[k],P[k+1],TP[2],TP[3]) for P in F[:2] for k in range(3))-.0160)
            return cost+(max(0,gap)*300)**2*.05+.05*x[0]**2+.04*x[1]**2+.05*x[2]**2+.05*(x[3]-.3)**2+.05*(x[4]-.35)**2+ (np.dot(tp-c,u)+.02)**2*40
        s=min((evolve(f,x0,[.3,.3,.1,.2,.2],[-1,-.9,-.1,-.25,-.35],[1,1.1,.35,.9,1.],rng,120,20) for x0 in ([0,.5,.1,.3,.3],[-.5,.8,.1,.2,.2],[.3,.2,.1,.5,.4])),key=lambda q:q[0])
        reach=sum(1 for i in range(4) if B[i][2]<mx[2]-.03)
        if best is None or s[0]-reach*.3<best[0]: best=(s[0]-reach*.3,s[1],B,y0,z0,s[0])
    return best
# the way one holds a key: the thumb flat on the side of the bent first finger. x: i0 i1 | tout tround t0 t1 t2
SU=.70
def side_b(x):
    i0,i1=x[0],x[1]; return [[i0+d0,i1+d1,.55*(i1+d1)] for d0,d1 in ((0,0),(.10,.14),(.18,.24),(.24,.30))]
def side_at(P,N):
    bone=unit(P[2]-P[1]); e=unit(np.cross(bone,N[1])); e=e if e[0]<0 else -e; return P[1]+(P[2]-P[1])*SU+e*.0088,e,bone
def side(w):
    def f(x):
        b=side_b(x); F=[chain(i,b[i]) for i in range(4)]; S,e,bone=side_at(*F[0]); tp,tn,TP,_=pad(4,x[4:7],x[2],x[3]); d=tp-S
        cost=((np.dot(d,e)-w)*400)**2*.02+2.*(1-np.dot(tn,-e))+(np.linalg.norm(d-e*np.dot(d,e))*250)**2*.02
        cost+=.06*(x[0]-.62)**2+.06*(x[1]-1.0)**2+.03*x[2]**2+.02*x[3]**2+.08*x[4]**2+.05*(x[5]-.2)**2+.05*(x[6]-.25)**2
        for i in range(4):
            for k in range(3):
                for j in range(3):
                    m=.0165+(w-.003 if i==0 and j==2 else 0.); cost+=max(0,m-segd(F[i][0][k],F[i][0][k+1],TP[j],TP[j+1]))**2*2e4
        return cost
    return f
if __name__=='__main__':
    rng=np.random.default_rng(5); out={}
    x=np.array([.7,.6,.72,.62,.75,.65,.78,.68,0,-.3,.6,.05,.2,.2]); rows=[]
    what=sys.argv[1]
    if what=='pads':
        for w in (.05,.065,.08,.095):
            c,x1=min((evolve(pads(w),x0,[.25]*14,LO,HI,rng) for x0 in ([x]+([rows[-1][1]] if rows else [np.r_[x[:9],-.6,.9,0,.1,.1]]))),key=lambda q:q[0]); rows.append((w,x1)); print('pads %.3f cost %.3f'%(w,c),np.round(x1,2).tolist(),flush=True)
        x2=rows[0][1]
        for w in (.035,.022,.012,.005,.001):
            c,x2=min((evolve(pads(w),x0,[.25]*14,LO,HI,rng) for x0 in (x2,x)),key=lambda q:q[0]); print('pads %.3f cost %.3f'%(w,c),np.round(x2,2).tolist(),flush=True)
    elif what=='side':
        for w in (.003,.008,.014):
            c,x1=min((evolve(side(w),x0,[.3]*7,[.2,.4,-1.,-.9,-.1,-.25,-.35],[1.1,1.45,1.,1.1,.45,.9,1.],rng) for x0 in ([.6,1.,0,0,.1,.2,.2],[.6,1.,.4,-.3,.1,.3,.3],[.6,1.,-.4,.4,.1,.3,.3])),key=lambda q:q[0])
            b=side_b(x1); P,N=chain(0,b[0]); S,e,bone=side_at(P,N); tp,tn,_,_=pad(4,x1[4:7],x1[2],x1[3]); print('side %.3f cost %.3f'%(w,c),np.round(x1,2).tolist(),'gap %.1f mm slip %.1f mm facing %.2f'%(np.dot(tp-S,e)*1e3,np.linalg.norm((tp-S)-e*np.dot(tp-S,e))*1e3,-np.dot(tn,e)),'e',np.round(e,2),'bone',np.round(bone,2),flush=True)
    elif what=='edge':
        for h in (.03,.042,.055):
            c,x1=min((evolve(edge(h),np.r_[x0,.2],[.25]*15,np.r_[LO,-.3],np.r_[HI,.8],rng,200,24) for x0 in (np.r_[[.1,.15]*4,0,0,0,0,.1,.1],np.r_[[.2,.2]*4,0,-.4,.6,0,.1,.1],np.r_[[.0,.1]*4,.1,.3,-.3,0,.2,.2])),key=lambda q:q[0]); print('edge %.3f cost %.3f'%(h,c),np.round(x1,2).tolist(),flush=True)
    else:
        for r in (.004,.009,.014,.019,.025,.032,.040,.050):
            c,t,B,y0,z0,s=wrap(r,rng); print('wrap %.3f cost %.3f y %.4f z %.3f'%(r,s,y0,z0),np.round(B,2).tolist(),np.round(t,2).tolist(),flush=True)
