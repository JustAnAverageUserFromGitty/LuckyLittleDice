shader_type canvas_item;
// Never drawn by the game: tools/scare_face.gd renders it to pictures, a small tile at a time. Too heavy to run live.
// The thing in the picture, when it stops pretending (M041). It wears Pip's head: round, pink, two cheeks, a window
// in each eye. Under that is a jaw that comes off its hinge. One solid shape, marched, so it can come at the glass.
uniform float dist=7.;             // from the glass to the middle of the head. 1 is touching
uniform vec2 shift=vec2(0.);       // where the glass is, sideways and up
uniform vec3 turn=vec3(0.);        // pitch, yaw, roll
uniform float jaw=0.;              // 0 shut, 1 off the hinge
uniform float wide=0.;             // the eyes
uniform vec2 look_l=vec2(0.);
uniform vec2 look_r=vec2(0.);
uniform float lamp=1.;
uniform float clock=0.;
uniform float ratio=1.7778;
uniform vec4 tile=vec4(0.,0.,1.,1.);   // the part of the picture being drawn: corner and size
uniform vec2 nudge=vec2(0.);           // under a pixel, for smooth edges
float h1(float p){p=fract(p*.1031);p*=p+33.33;return fract(p*(p+p));}
float h3(vec3 p){p=fract(p*.1031);p+=dot(p,p.zyx+31.32);return fract((p.x+p.y)*p.z);}
float n3(vec3 p){vec3 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);
	return mix(mix(mix(h3(i),h3(i+vec3(1,0,0)),f.x),mix(h3(i+vec3(0,1,0)),h3(i+vec3(1,1,0)),f.x),f.y),
		mix(mix(h3(i+vec3(0,0,1)),h3(i+vec3(1,0,1)),f.x),mix(h3(i+vec3(0,1,1)),h3(i+vec3(1,1,1)),f.x),f.y),f.z);}
float fb(vec3 p){return .55*n3(p)+.29*n3(p*2.07+3.1)+.16*n3(p*4.3+7.7);}
float smin(float a,float b,float k){float h=max(k-abs(a-b),0.)/k;return min(a,b)-h*h*k*.25;}
float smax(float a,float b,float k){return -smin(-a,-b,k);}
float egg(vec3 p,vec3 r){float k=length(p/r);return k*(k-1.)/max(length(p/(r*r)),.0001);}
float rod(vec3 p,vec3 a,vec3 b,float r){vec3 q=p-a,c=b-a;return length(q-c*clamp(dot(q,c)/dot(c,c),0.,1.))-r;}
float mid(){return -.46-.30*jaw;}
vec3 hole(){return vec3(.40+.07*jaw,.045+.62*jaw,.66);}
float mouth(vec3 p){return egg(p-vec3(.03*jaw*p.y,mid(),.82),hole());}
float skin(vec3 p){
	vec3 s=vec3(abs(p.x),p.yz);
	float d=egg(p-vec3(0.,.20,0.),vec3(1.,.93,.92));
	d=smin(d,egg(p-vec3(.04*jaw,-.50-.66*jaw,.14+.06*jaw),vec3(.66-.12*jaw,.46,.62)),.40+.22*jaw);
	d=smin(d,rod(s,vec3(.07,.36-.03*wide,.93),vec3(.62,.58,.62),.055),.16);             // the brow comes down in the middle
	d=smin(d,length(s-vec3(.60,-.10,.62))-.12,.22);
	d=smax(d,-(length((s-vec3(.37,.16,.93))*vec3(1.,.82-.10*wide,1.))-.262-.03*wide),.09);
	d=smin(d,length((p-vec3(0.,-.10,.93))*vec3(1.,.8,1.))-.045,.12);
	d=smax(d,-(length((s-vec3(.045,-.145,1.0))*vec3(1.,.7,1.))-.030),.03);
	float m=mouth(p);
	float a=atan(p.x,p.y-mid());
	float pull=exp(-pow((m-.13)/.13,2.));
	d+=.020*jaw*pull*sin(a*21.+3.*n3(p*4.))*smoothstep(-.2,.5,p.z);                       // skin drawn tight into folds
	d=smax(d,-m,.05);
	d-=.030*exp(-pow((m-.035)/.035,2.))*smoothstep(.2,.6,p.z);
	d+=.030*(n3(p*3.1+1.)-.5);
	return d;
}
// One row: `up` from the top lip, otherwise from the bottom one. No two alike.
float row(vec3 p,float up,float in_,float seed){
	vec3 r=hole();
	float R=r.x*.90-in_,pitch=.195+.04*in_;
	vec2 q=vec2(p.x,p.z-(.50-in_*.4));
	float a=atan(q.x,q.y)/pitch+.5*step(.01,in_),i=clamp(floor(a+.5),-6.,6.);
	float h=h1(i*7.3+seed),g=h1(i*3.1+seed+20.);
	float c=(i-.5*step(.01,in_))*pitch+(g-.5)*.08;
	vec2 dir=vec2(sin(c),cos(c));
	float x=dir.x*R/r.x;
	float root=mid()+up*(r.y*sqrt(max(.04,1.-x*x))*.93+.02);
	float long_=(.13+.20*h*h+.05*step(.8,g))*(.35+.65*jaw)*(1.-.35*step(.01,in_));
	float t=clamp(up*(root-p.y)/long_,0.,1.);
	vec2 at=dir*R+dir.yx*vec2(1.,-1.)*(h-.5)*.16*t-dir*.07*t*t;
	vec3 e=vec3(q.x-at.x,p.y-(root-up*t*long_),q.y-at.y);
	e.xz=vec2(dot(e.xz,dir.yx*vec2(1.,-1.)),dot(e.xz,dir)*1.35);
	return (length(e)-mix(.041,.006,pow(t,.8)))*.72;
}
// Nothing but the teeth, tongue and spit is in the mouth, so away from it their distance to it will do.
float teeth(vec3 p){return min(min(row(p,1.,0.,1.),row(p,-1.,0.,40.)),min(row(p,1.,.12,80.),row(p,-1.,.12,120.)));}
vec3 ball_at(float s){return vec3(.365*s,.155+.02*s,.700+.03*wide+.02*s);}
float ball_r(float s){return .126+.010*wide-.012*s;}
float balls(vec3 p){return min(length(p-ball_at(-1.))-ball_r(-1.),length(p-ball_at(1.))-ball_r(1.));}
float tongue(vec3 p){
	vec3 q=p-vec3(.03*sin(clock*31.),mid()-hole().y*.60,.52);
	q.y-=.16*q.z*q.z+.05*jaw*sin(q.z*9.-clock*23.);
	return (egg(q,vec3(.165,.05+.03*jaw,.40))+.012*exp(-q.x*q.x*900.))*.8;
}
float spit(vec3 p){
	float d=9.;
	for(int i=0;i<4;i++){
		float k=float(i),x=-.26+.17*k+.04*h1(k+3.),hang=.05+.06*h1(k+9.);
		float y=(p.y-mid())/hole().y;
		vec2 c=vec2(x+.03*sin(y*3.+k*2.+clock*17.)*(1.-y*y),.80-.10*abs(x)-hang*(1.-y*y));
		d=min(d,max(length(p.xz-c)-(.0045+.008*pow(abs(y),5.)),abs(y)-.95));
	}
	return d*.7;
}
float map(vec3 p){
	float d=min(skin(p),balls(p)),away=length(max(abs(p-vec3(0.,mid(),.55))-vec3(.62,hole().y+.15,.62),0.));
	if(away>.06)return min(d,away);
	return min(d,min(teeth(p),min(tongue(p),spit(p))));
}
mat3 about(vec3 a){
	vec3 c=cos(a),s=sin(a);
	return mat3(vec3(1,0,0),vec3(0,c.x,s.x),vec3(0,-s.x,c.x))*mat3(vec3(c.y,0,-s.y),vec3(0,1,0),vec3(s.y,0,c.y))*mat3(vec3(c.z,s.z,0),vec3(-s.z,c.z,0),vec3(0,0,1));
}
void fragment(){
	vec2 at=tile.xy+UV*tile.zw+nudge;
	vec2 uv=(at-.5)*vec2(2.*ratio,-2.);
	mat3 R=about(turn);
	vec3 ro=R*vec3(shift,dist),rd=R*normalize(vec3(uv,-1.75));
	float b=dot(ro,rd),c=dot(ro-vec3(0.,-.25,0.)*0.,ro)-3.4,disc=b*b-c;
	if(disc<0.)discard;
	float t=max(.02,-b-sqrt(disc)),end=-b+sqrt(disc),d=1.;
	bool hit=false;
	for(int i=0;i<88;i++){
		d=map(ro+rd*t);
		if(d<.0012*t+.0006){hit=true;break;}
		t+=d*.74;
		if(t>end)break;
	}
	if(!hit)discard;
	vec3 p=ro+rd*t;
	vec2 e=vec2(1.,-1.)*.0025;
	vec3 n=normalize(e.xyy*map(p+e.xyy)+e.yyx*map(p+e.yyx)+e.yxy*map(p+e.yxy)+e.xxx*map(p+e.xxx));
	float ds=skin(p),dt=teeth(p),de=balls(p),dg=tongue(p),dw=spit(p),lo=min(min(ds,dt),min(min(de,dg),dw));
	vec3 V=-rd;
	float m=mouth(p),deep=smoothstep(.02,-.10,m)*smoothstep(.95,.30,p.z);
	float occ=0.;
	for(int i=1;i<5;i++){float h=.045*float(i*i)*.55;occ+=(h-map(p+n*h))/float(i*i);}
	occ=clamp(1.-occ*3.2,0.,1.);
	vec3 col;float gloss=.25,shine=18.;
	if(lo==de){
		float s=sign(p.x);
		vec3 q=(p-ball_at(s))/ball_r(s);
		vec2 l=s<0.?look_l:look_r;
		vec3 f=normalize(vec3(l,1.2));
		vec3 ax=normalize(cross(vec3(0,1,0),f)),ay=cross(f,ax);
		vec2 o=vec2(dot(q,ax),dot(q,ay));float ahead=step(0.,dot(q,f)),id=length(o)+2.*(1.-ahead),ang=atan(o.y,o.x);
		float v=abs(fb(vec3(ang*3.4,id*4.6,s*5.))-.5);
		col=mix(vec3(.83,.78,.66),vec3(.62,.09,.07),.85*smoothstep(.034,.0,v)*smoothstep(.16,.62,id));
		col=mix(col,vec3(.55,.10,.09),.65*smoothstep(.62,1.,id));
		float iris=s<0.?.255:.215;
		vec3 ic=mix(vec3(.52,.40,.30),vec3(.16,.07,.05),n3(vec3(ang*9.,id*7.,2.)));
		col=mix(col,ic*smoothstep(iris*1.05,iris*.72,id),smoothstep(iris+.02,iris-.01,id));
		col=mix(col,vec3(.004),smoothstep(.078,.060,id));
		vec2 w=(o-vec2(-.10,.11))/.066;                                                       // the window, as in Pip's
		col=mix(col,vec3(1.5),.9*ahead*step(max(abs(w.x),abs(w.y)),1.)*step(.15,min(abs(w.x),abs(w.y))));
		gloss=.9;shine=70.;
	}else if(lo==dt){
		float up=smoothstep(.30,.02,abs(abs(p.y-mid())-hole().y*.95));
		col=mix(vec3(.78,.74,.60),vec3(.36,.25,.15),.75*up+.25*n3(p*vec3(60.,9.,60.)));
		col*=mix(1.,.35,smoothstep(.75,.40,p.z));
		gloss=.75;shine=46.;
	}else if(lo==dg){
		col=mix(vec3(.46,.10,.12),vec3(.26,.04,.07),fb(p*14.));gloss=.8;shine=34.;
	}else if(lo==dw){
		col=vec3(.50,.46,.42);gloss=1.4;shine=60.;
	}else{
		float bump=.0045,q0=fb(p*17.);
		n=normalize(n-bump*vec3(fb(p*17.+vec3(.05,0,0))-q0,fb(p*17.+vec3(0,.05,0))-q0,fb(p*17.+vec3(0,0,.05))-q0)*60.);
		vec3 s=vec3(abs(p.x),p.yz);
		float blotch=fb(p*3.3+4.);
		col=mix(vec3(.74,.44,.48),vec3(.60,.52,.50),smoothstep(.30,.72,blotch));
		col=mix(col,vec3(.62,.13,.17),.75*exp(-dot(s.xy-vec2(.63,-.14),(s.xy-vec2(.63,-.14))*vec2(22.,34.)))*(.6+.8*q0));   // the cheeks
		float vein=abs(fb(p*2.6+vec3(9.,0.,2.))-.5);
		col=mix(col,vec3(.30,.16,.30),.60*smoothstep(.020,.0,vein)*smoothstep(.35,.60,blotch));
		float eye=length((s-vec3(.37,.16,.86))*vec3(1.,.9,1.));
		col=mix(col,vec3(.035,.008,.014),.97*smoothstep(.37,.20,eye));                         // round the eyes
		col=mix(col,vec3(.52,.09,.10),.8*smoothstep(.10,.0,abs(m-.02))*smoothstep(.2,.6,p.z));
		col*=1.-.55*smoothstep(.45,.62,n3(p*vec3(34.,34.,12.)))*smoothstep(.20,.02,m);
		if(m<.02){col=mix(vec3(.36,.05,.06),vec3(.11,.008,.012),smoothstep(.75,.35,p.z))*(.6+.7*fb(p*11.));gloss=.9;}
		col*=mix(1.,.05,deep*smoothstep(.62,.15,p.z));
		gloss=mix(.34,gloss,step(.5,gloss));shine=20.;
	}
	vec3 L=normalize(R*vec3(-.85,.55,.62)),U=normalize(R*vec3(.25,-1.,.75)),B=normalize(R*vec3(.9,.35,-.55));
	float key=clamp(dot(n,L),0.,1.),under=clamp(dot(n,U)*.8+.2,0.,1.);
	// A short shadow from the brow, the lip and each tooth.
	float sh=1.,st=.03;
	for(int i=0;i<12;i++){float h=map(p+n*.01+L*st);sh=min(sh,10.*h/st);st+=clamp(h,.02,.09);if(sh<.02)break;}
	sh=clamp(sh,0.,1.);
	vec3 lit=col*(vec3(.95,.92,.90)*key*sh+vec3(.85,.40,.34)*under*under*occ+vec3(.020,.022,.035)*occ);
	lit+=vec3(1.,.93,.86)*gloss*pow(max(0.,dot(n,normalize(L+V))),shine)*sh*.75;
	lit+=vec3(.9,.45,.40)*gloss*pow(max(0.,dot(n,normalize(U+V))),shine)*.35*occ;
	lit+=vec3(.35,.42,.62)*pow(1.-max(0.,dot(n,V)),3.)*clamp(dot(n,B)+.2,0.,1.)*.8;
	lit*=lamp*mix(.35,1.,occ);
	lit=lit/(1.+lit*.35);
	lit=pow(lit,vec3(.90));
	lit*=.92+.16*h3(vec3(floor(at*vec2(960.,540.)),floor(clock*30.)));
	COLOR=vec4(lit,1.);
}
