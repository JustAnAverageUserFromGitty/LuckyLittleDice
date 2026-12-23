"""Sounds nobody recorded, put together from the user's own recordings instead of computed (the user, 22 Dec 2026: "use the audios that I provided to make a combo").
python -I tools/real_combos.py RAW_FOLDER [GAME_AUDIO_FOLDER]      Uses the helpers of real_takes.py. Same names, lengths and levels as the computed ones they replace,
so nothing in the game had to change. Do not run the older makers (rage, neighbour, email, rooms, ear, wipe, place, goodbye, hospital, shaft) over them again."""
import os
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'real_takes.py'),encoding='utf8').read().split('# ------------------------------------------------ his voice')[0])
z=np.random.default_rng(31); S=lambda s:int(round(s*R))
def lay(secs,parts):
    """A bench to put pieces on: (when, piece, how loud)."""
    y=np.zeros(S(secs))
    for at,x,v in parts:
        i=S(at); n=min(len(x),len(y)-i)
        if n>0:y[i:i+n]+=x[:n]*v
    return y
def one(x):return x/(np.abs(x).max()+1e-9)
def even(x):return x/(np.sqrt((x**2).mean())+1e-9)
def fit(name,x,secs,rms,top,loop=False):
    x=np.concatenate([x,np.zeros(max(0,S(secs)-len(x)))])[:S(secs)]
    if not loop:n=min(S(.06),len(x)//6);x[-n:]*=np.cos(np.linspace(0,np.pi/2,n))**2
    want=rms
    for _ in range(4):y=level(x,want,top); want+=min(1.,rms-10*np.log10((y**2).mean()))      # the soft ceiling takes some away: give it back
    save(name,y)
def mix(*p):n=min(len(x) for x,_ in p);return sum(x[:n]*v for x,v in p)
def swell(x,up,down):                                                    # give a piece a new shape: up and down in seconds
    n=len(x);t=np.arange(n)/R;return x*np.clip(t/up,0,1)**.8*np.clip((n/R-t)/down,0,1)**1.3
b=quiet('Breathing',12,6,110); o=quiet('Open breathing',12,6,120); d=quiet('Creepy doors',16); k=quiet('Cracking knuckles',18,20,150); s=quiet('Light switch',18,20)
f=quiet('Barefoot walking',12,6,30); bl=quiet('Blinders',14,10,90); ch=quiet('Office chair',12,6,60); yell=band(take('Pull the line + scream'),90,7500); call=band(take('Pull the line 1'),90,7500)
def clear(x,turn,lo):
    """Close to a microphone a breath is mostly wind on it. Take that away and lift the air itself, up to `turn` Hz."""
    x=band(x,lo); n=len(x); X=np.fft.rfft(x,2*n); q=np.fft.rfftfreq(2*n,1/R); return band(np.fft.irfft(X*(np.clip(q,150,turn)/turn)**1.05,2*n)[:n],0,6500)
# ------------------------------------------------ his breath. Taken in, let go: real ones, only quicker
IN=[(16.55,17.65),(20.35,21.2),(25.95,27.0)]; UT=[(18.65,19.75),(22.3,23.3),(27.75,28.85)]
def breath(kind,n,secs,up=None,down=None):
    x=cut(b,*(IN if kind=='in' else UT)[n%3],.02,.06); x=speed(x,1.) if secs<=0 else speed(x,min(1.9,max(.6,len(x)/R/secs)))[:S(secs)]
    x=swell(x,up or secs*(.55 if kind=='in' else .18),down or secs*(.2 if kind=='in' else .7)); return one(clear(x,*((1900,420) if kind=='in' else (1200,250))))
def pants(secs,step,n0,hard):
    p=[];t=.01;n=n0
    while t<secs-.2:
        i=step*z.uniform(.88,1.1); u=step*z.uniform(.95,1.15)
        p+=[(t,breath('in',n,i),.62*z.uniform(.85,1.1)),(t+i,breath('out',n+1,u),z.uniform(.85,1.1))]; t+=i+u; n+=1
    return band(np.tanh(lay(secs,p)*hard)/hard,160,7000)
fit('scopo/pant0',pants(1.9,.45,0,1.4),1.9,-25.7,-7.5); fit('scopo/pant1',pants(1.9,.43,1,2.),1.9,-23.4,-7.5)
fit('scopo/gasp',lay(1.32,[(0,breath('in',1,.42,.12,.05),1.),(.72,breath('out',0,.6),.45)]),1.32,-25.6,-6.)
fit('email/gasp',breath('in',2,.5,.10,.06),.5,-22.5,-8.9); fit('email/pant',pants(3.6,.44,2,1.5),3.6,-26.5,-10.5)
fit('shock/ear_sniff',band(lay(2.,[(0,breath('in',0,.22,.05,.04),.7),(.30,breath('in',1,.2,.04,.04),.55),(.62,breath('in',2,.88,.5,.06),1.)]),500,5200),2.,-23.5,-4.2)
for v,q in enumerate([.75,.62,.9]):fit(f'archive/in{v}',breath('in',v,q),q,-19.6,-5.2)
for v,q in enumerate([1.9,2.2]):fit(f'archive/out{v}',breath('out',v,q,.12,q*.8),q,-21.2,-6.)
fit('shaft/wince0',band(lay(1.5,[(0,breath('in',1,.36,.03,.05),1.),(.52,breath('out',0,.5),.4)]),900,9000),1.5,-27.1,-7.5)
fit('shaft/wince1',lay(3.4,[(0,breath('in',2,.45,.05,.05),1.),(.6,breath('out',1,.8),.55),(1.55,breath('in',0,.5),.6),(2.15,breath('out',2,1.1),.6)]),3.4,-25.8,-8.4)
# ------------------------------------------------ effort: the one time his voice slips out while he breathes
hah=even(cut(o,22.74,23.16,.02,.08)); grunt=lambda p:speed(hah,p)
for v,(p,q) in enumerate([(.80,.75),(.66,.95),(.92,.6)]):
    x=grunt(p); fit(f'email/effort{v}',lay(q,[(.02,x,1.),(.02+len(x)/R*.8,even(breath('out',v,max(.2,q-len(x)/R*.8))),.32)]),q,[-19.,-20.,-19.][v],-8.)
# ------------------------------------------------ the man who runs. His own scream, torn: once as it is, once an octave below and out of step, and a hinge screaming along
def torn(src,a,e,p,secs,second=.503,hinge=0.,low=.8,push=2.2,at=3.6):
    x=speed(cut(src,a,e,.02,.12),p); n=len(x); w=speed(cut(src,a+.06,e,.03,.1),p*second)[:n]; w=np.pad(w,(0,n-len(w)))
    y=even(x)+low*even(w)
    if hinge:h=speed(cut(d,at,at+1.8,.05,.1),.85*p); y+=hinge*even(band(np.resize(h,n),0,2600))
    y=np.tanh(band(y,140,5200)*push/2.2)*np.clip(np.arange(n)/S(.03),0,1); y[-S(.14):]*=np.linspace(1,0,S(.14))
    return hall(band(y,150,4600),.55,.38,3200)
for name,secs,rms,a in [('scopo/yell0',.9,-8.8,(yell,5.5,6.2,.95,.9)),('scopo/yell1',1.05,-8.7,(yell,6.4,7.2,.86,1.)),('scopo/yell2',.83,-8.3,(yell,7.2,7.9,1.04,.83)),
    ('scopo/scream0',2.1,-7.4,(yell,5.42,7.3,1.06,2.1)),('scopo/scream1',2.7,-6.7,(yell,5.42,8.3,1.17,2.7)),
    ('scopo/screech0',1.9,-5.8,(yell,5.9,8.1,1.38,1.9,.75,.55,.55)),('scopo/screech1',2.45,-6.,(yell,5.42,8.45,1.42,2.45,.71,.6,.6,2.6,16.6)),('scopo/screech2',1.5,-5.8,(yell,6.6,8.4,1.46,1.5,.63,.6,.6,2.6,23.6))]:fit(name,torn(*a),secs,rms,-.8)
# Far below in the shaft it is the same throat, slower.
for name,secs,rms,a in [('shaft/scream0',0,0,(yell,5.42,7.4,.90,0,.5,.3,.7)),('shaft/scream1',0,0,(yell,6.,8.4,.98,0,.66,.4,.6)),('shaft/scream2',0,0,(yell,5.42,8.4,.82,0,.5,.25,.8))]:
    w=wave.open(HERE+'/game/audio/'+name+'.wav'); n=w.getnframes()/w.getframerate(); q=np.frombuffer(w.readframes(10**9),np.int16)/32768; fit(name,far(torn(*a),2100,.35,3.4,.9),n,min(-8.,10*np.log10((q**2).mean())),20*np.log10(np.abs(q).max()))
# Through his teeth, pulling: the grunt an octave down, held, let go, and the board he pulls at.
p=[]
for i,t in enumerate([.02,.50,.98,1.44]):x=speed(hah,.60+.035*i);p+=[(t,x*np.clip(1-np.arange(len(x))/S(.5),0,1)**.4,[.8,.9,1.,.85][i]),(t+.02,even(speed(cut(d,25.0+.1*i,25.3+.1*i,.02,.1),.45)),.35)]
fit('scopo/strain',np.tanh(mix((band(lay(1.9,p),90,3800),1.),(band(lay(1.9,p),420,3800),2.2))*1.2),1.9,-14.8,-1.4)
# ------------------------------------------------ in his throat, and with his nails
pops=[(2.94,3.12),(6.46,6.60),(7.52,7.66),(15.56,15.70),(17.08,17.22),(19.70,19.86),(21.54,21.70)]
pop=lambda i,p:one(speed(cut(k,*pops[i%7],.002,.05),p))
def clicks(secs,a,c,p):
    y=[];t=.01;i=0
    while t<secs:u=t/secs;y.append((t,pop(int(z.integers(7)),p*z.uniform(.88,1.12)),z.uniform(.6,1.)));t+=1/(a+(c-a)*u)*z.uniform(.85,1.2);i+=1
    x=band(lay(secs+.3,y),160,3000); n=len(x); return x+.9*band(x,lo:=520*p,lo*1.7)+.5*band(x,lo*2.2,lo*3.)     # the hollow of a mouth
fit('shock/ear_clicks',clicks(1.,27,9,.62),1.3,-20.7,-2.6); fit('shock/ear_clicks2',clicks(1.5,19,4,.48),1.8,-20.2,-2.2)
p=[(0,even(speed(cut(ch,8.2,10.2,.1,.4),1.35)),.5),(.12,even(speed(cut(bl,2.7,4.4,.1,.3),1.2)),.8)]+[(z.uniform(.1,1.15),pop(i,z.uniform(.55,.85)),z.uniform(1.2,2.6)) for i in range(9)]
fit('scopo/claw',band(lay(1.5,p),420,2300)*np.interp(np.arange(S(1.5))/R,[0,.5,1.,1.5],[.5,1,1,.1]),1.5,-17.5,-3.1)
for v,(a,e) in enumerate([(6.9,7.8),(11.6,12.5),(18.0,18.9)]):fit(f'archive/scrape{v}',swell(band(mix((even(speed(cut(bl,a,e,.05,.1),.95)),1.),(even(cut(ch,5+v,5.95+v,.05,.1)),.6)),420,2400)[:S(.7)],.18,.3),.7,-21.3,-6.9)
# ------------------------------------------------ hearts: a bare heel on the floor, half as fast
def beat(i,p=.5):x=band(cut(f,[5.63,7.11,9.96][i%3]-.05,[5.63,7.11,9.96][i%3]+.22,.01,.12),30,210);j=np.abs(x).argmax();return one(speed(swell(x[max(0,j-S(.03)):],.004,.13),p))
fit('place/heart',band(lay(1.58,[(.005+.395*i,beat(i),[1.,.72][i%2]) for i in range(4)]),28,170),1.58,-17.6,-4.4,True)
fit('archive/heart',band(lay(1.,[(.01,beat(0),1.),(.30,beat(1),.72)]),30,220),1.,-16.8,-1.9); fit('wipe/heart',band(lay(1.,[(.01,beat(2,.46),1.),(.30,beat(0,.44),.7)]),28,170),1.,-16.6,-1.4)
# ------------------------------------------------ relays, a latch, a breaker: his light switch, slowed until it is heavy, with a heel under it
off=cut(s,1.70,2.02,.002,.1); on=cut(s,5.60,5.95,.002,.1); foot=lambda p:beat(1,p)
fit('goodbye/relay',lay(.6,[(0,one(speed(off,.8)),1.),(.0,foot(1.),.35)]),.6,-32.5,-10.)
fit('archive/relay',lay(.8,[(0,one(speed(on,.45)),.9),(.0,foot(.7),1.)]),.8,-21.1,-2.5)
fit('shaft/relay',hall(lay(.4,[(0,one(speed(off,.55)),1.),(.01,foot(.8),.6)]),1.,.5,1600),1.25,-28.9,-6.)
fit('goodbye/latch',hall(lay(.6,[(0,one(speed(on,.7)),.8),(.16,one(speed(off,.6)),.6),(.17,foot(.9),.7)]),.5,.25,1800),1.3,-29.1,-9.)
fit('trypano/stop',lay(.45,[(0,one(speed(off,.7)),1.),(.03,pop(2,.6),.25),(0,foot(1.1),.4)]),.45,-29.5,-6.9)
fit('trypano/breaker',hall(lay(.6,[(0,one(speed(on,.38)),.9),(0,foot(.55),1.),(.05,one(speed(cut(bl,27.02,27.3,.004,.1),.7)),.35)]),1.3,.45,1500),1.8,-27.6,-1.9)
# ------------------------------------------------ wood and iron that give: his door, slowed, and his chair
for v,(a,p) in enumerate([(3.5,.44),(16.7,.38)]):x=speed(cut(d,a,a+1.2,.08,.2),p);y=x[:S(2.6)];fit(f'archive/groan{v}',band(mix((even(y),1.),(even(speed(cut(ch,5,6.6,.1,.2),.55)),.5)),50,900),2.6,-22.,-4.4)
for v,a in enumerate([10.3,17.1,24.2]):fit(f'email/creak{v}',swell(band(speed(cut(d,a,a+.55,.05,.1),.42),110,1100)[:S(1.05)],.12,.5),1.1,-29.7,-9.9)
for v,(a,p) in enumerate([(3.6,.9),(4.1,.97),(17.2,.85),(24.0,.92)]):
    fit(f'place/seesaw{v}',hall(lay(1.05,[(.02,even(swell(band(speed(cut(d,a,a+.32,.03,.08),.5*p),150,1500),.1,.25)),.5),(.66+.03*v,foot(1.),2.3),(.665+.03*v,pop(v,.7),.5)]),.35,.2,2600),1.25,-22.,-5.2)
fit('scopo/swing',band(lay(5.2,[(.18+1.3*i,even(swell(speed(cut(d,a,a+.62,.05,.1),p*.62),.12,.4)[:S(.75)]),v) for i,(a,p,v) in enumerate([(3.7,1.25,1.),(17.3,1.12,.7),(3.75,1.21,.9),(17.35,1.15,.75)])]),260,2600),5.2,-31.9,-12.4,True)
# ------------------------------------------------ wheels: the office chair, rolling
fit('trypano/trolley',ring(cut(ch,4.3,11.3,.001,.001)[:S(6.7)],.7),6.,-27.,-9.4,True)
fit('goodbye/roll',swell(cut(ch,8.6,10.4,.1,.3),.25,.35),1.9,-32.8,-14.)
# ------------------------------------------------ moving air: his vents, opening and closing
va=take('Vents again'); vw=take('Vent weak'); sway=lambda n,hz:np.interp(np.arange(n)/R*hz,np.arange(int(n/R*hz)+3),z.normal(size=int(n/R*hz)+3))
n=S(11); t=np.arange(n)/R; wind=lambda x,lo,hi:even(band(x,lo,hi)); w1=wind(va[S(1):S(1)+n],90,380); w2=wind(va[S(6):S(6)+n],300,1100); e=np.exp(-((t-5)/2.1)**2)
fit('place/gust',(w1*e+.55*w2*e**1.8)*(1+.22*sway(n,2.)),11.,-27.4,-8.)
m=S(12.); x=wind(vw[S(1.):S(1.)+m],50,300)*(1+.18*sway(m,.8))+.4*wind(va[S(4):S(4)+m],200,700)*(1+.3*sway(m,.6)); fit('goodbye/draft',ring(x,1.),11.,-32.1,-14.,True)
# ------------------------------------------------ his palm along a wall: a bare foot that slides, without its weight, higher and longer
for v,(a,p) in enumerate([(4.92,.80),(7.11,.74),(9.28,.86),(11.40,.70)]):
    y=np.concatenate([cut(f,a+.06,a+.34,.05,.08)]*1); y=band(speed(y,p),700,5200); hiss=z.normal(size=S(.62)); grain=band(hiss,900,4200)*(.55+.45*np.clip(sway(S(.62),9.),-1,1))
    fit(f'hands/brush{v}',lay(.62,[(0,even(swell(grain,.16,.34)),.55),(.05,even(swell(y,.05,.16)),.8)]),.62,-30.,-12.)
# ------------------------------------------------ his fist on a door (recorded later the same evening: "the audio is kinda peaking". Only the very tips are cut)
kn=band(take('Door knocking'),28,14000)
def hit(when,secs,before=.004):                                          # from the moment it lands
    i=S(when-.05); j=i+int(np.abs(kn[i:i+S(.16)]).argmax()); a=j
    while a>j-S(.03) and np.abs(kn[a-S(.002):a]).max()>.08*np.abs(kn[j]):a-=S(.001)
    x=kn[a-S(before):a-S(before)+S(secs)].copy(); x[:S(before)]*=np.linspace(0,1,S(before)); m=S(secs*.35); x[-m:]*=np.linspace(1,0,m)**1.5; return x
deep=[one(hit(w,.20)) for w in (22.98,23.57,18.88)]
for v,w in enumerate([25.54,25.84,26.19,20.46,20.75,21.09,5.30,13.96]):   # the man at the door. Under each, the lowest of them, for his weight
    y=lay(.55,[(0,one(hit(w,.24)),1.),(0,speed(deep[v%3],.80),.55),(.024+.004*(v%3),one(hit(w,.12))*.5,.35)]); fit(f'scopo/bang{v}',hall(y,.45,.14,3000),.75,-10.,-1.2)
for v,w in enumerate([16.10,16.33,16.55,2.35]):fit(f'shock/knuckle{v}',hit(w,.20),.5,-19.7,-1.9)
for v,w in enumerate([7.73,7.95,8.15,5.09]):fit(f'shock/answer{v}',hall(band(lay(.5,[(0,speed(one(hit(w,.22)),.84),1.)]),40,520),.5,.35,480),.9,-18.2,-1.4)
save('ambience/real_knock',peak(cut(kn,16.0,17.1,.01,.25),-4.),22050)
