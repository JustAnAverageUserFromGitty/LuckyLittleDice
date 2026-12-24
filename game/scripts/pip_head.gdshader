shader_type canvas_item;
// Three proposals for the last Pip. Not a ball with a face on it: one solid head, ray marched, with sockets, lids that slide over
// eyeballs, a jaw, and teeth behind the lips. The head turns without the eyes and the eyes without the head.
// design 0  The Kept Smile   Pip's own pink gone matt and thin over something with cheekbones. Black eyes, three glints.
// design 1  The Hollow       the drawn Pip as a shell, eyes and mouth cut out of it. It never blinks. What is inside does.
// design 2  The Portrait     somebody painted Pip from memory. Pale rings for eyes, strokes that will not dry.
uniform int design=0;
uniform float live : hint_range(0,1)=1.;
uniform float res=102.;
uniform float zoom=1.;             // more than 1 for a close look
uniform vec2 gaze_l=vec2(0.);      // where each eye looks, as seen from here, not from the head
uniform vec2 gaze_r=vec2(0.);
uniform float lid_l=1.;
uniform float lid_r=1.;
uniform float squint=0.;
uniform float squint_side=0.;
uniform float under=0.;
uniform float brow=0.;
uniform float brow_side=0.;
uniform vec2 lift=vec2(0.);
uniform float smile=.3;
uniform float smile_side=0.;
uniform float stretch=0.;
uniform float jaw=0.;
uniform float cat=0.;
uniform float tear=0.;
uniform vec2 turn=vec2(0.);
uniform float roll=0.;
uniform vec2 slip_l=vec2(0.);
uniform vec2 slip_r=vec2(0.);
uniform float breath=0.;
uniform float time=0.;
#include "res://scripts/pip_pose.gdshaderinc"
varying vec4 tint;
varying flat mat3 R;               // from the room into the head
void vertex(){
	tint=COLOR;
	float y=turn.x*.50,x=-turn.y*.45,z=roll;
	mat3 Y=mat3(vec3(cos(y),0.,sin(y)),vec3(0.,1.,0.),vec3(-sin(y),0.,cos(y)));
	mat3 X=mat3(vec3(1.,0.,0.),vec3(0.,cos(x),-sin(x)),vec3(0.,sin(x),cos(x)));
	mat3 Z=mat3(vec3(cos(z),sin(z),0.),vec3(-sin(z),cos(z),0.),vec3(0.,0.,1.));
	R=X*Y*Z;
	VERTEX=posed(VERTEX);
}
float h1(vec2 p){vec3 q=fract(vec3(p.xyx)*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
float n2(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(h1(i),h1(i+vec2(1,0)),f.x),mix(h1(i+vec2(0,1)),h1(i+vec2(1,1)),f.x),f.y);}
float fb(vec2 p){return .53*n2(p)+.27*n2(p*2.1+5.)+.2*n2(p*4.3+9.);}
float smin(float a,float b,float k){float h=max(k-abs(a-b),0.)/k;return min(a,b)-h*h*k*.25;}
float smax(float a,float b,float k){return -smin(-a,-b,k);}
float gauss(vec2 p,vec2 s){p/=s;return exp(-dot(p,p));}
float ell(vec3 p,vec3 r){float a=length(p/r),b=length(p/(r*r));return a*(a-1.)/b;}
const float ER=.235;
vec3 eye_at(float s){return vec3(s*.355,.085,.655)+vec3((s<0.?slip_l:slip_r)*2.,0.);}
float mouth_w(){return design==1?.36+.42*stretch+.10*max(smile,0.):.33+.36*stretch+.21*max(smile,0.);}
float mouth_mid(float a){
	float u=a/mouth_w(),s=smile+smile_side*u,uu=min(u*u,1.35);
	float c=cat*(1.-smoothstep(.0,.35,jaw));
	return -.37-.05*s+(design==2?.27:.21)*(s<0.?.68*s:s)*uu+c*.030*(cos(6.2832*clamp(u,-1.,1.))-.1)-.05*jaw;
}
float mouth_gap(float a){
	float u=a/mouth_w(),k=sqrt(max(0.,1.-u*u));
	float grin=design==0?.050*smoothstep(.55,1.5,smile+.4*stretch):0.;           // a big smile shows teeth without the jaw moving
	return (.175*jaw*(1.-.35*stretch)+grin)*k+(design==1?.016*k:0.);
}
// x: distance. y: 1 skin, 2 eye, 3 teeth, 4 tongue, 5 dark, 6 the edge of the shell
vec2 map(vec3 q){
	float s=sign(q.x);
	vec3 m=vec3(abs(q.x),q.yz);
	float d;
	float a=atan(q.x,q.z),my=mouth_mid(a),g=mouth_gap(a),e=abs(q.y-my)-g,w=abs(a)-mouth_w();
	float rad=length(q);
	if(design==1){
		d=ell(q-vec3(0.,.01,0.),vec3(1.,.96,.93));
		d-=.030*smin(0.,-(length(m-vec3(.52,-.20+.05*max(smile,0.),.66))-.30),.2)*-1.*step(0.,.3-length(m-vec3(.52,-.20,.66)));
		d+=.0025*fb(q.xy*7.);
		float shell=max(d,-(d+.085));
		// The two tall ovals everybody knows, and the line of the mouth. Edges a little worn.
		vec3 c=eye_at(s);
		float by=(s<0.?lift.x:lift.y)*.06+(brow+s*brow_side)*.04;
		vec2 o=(q.xy-vec2(c.x,c.y+.02+by*.5))/vec2(.118,.200+by*.5);
		o.x+=o.y*(brow+s*brow_side)*-.16*s;
		float hole=(length(o)-1.)*.115;
		float slit=max(e,w*.7);
		float cut=min(hole,slit);
		cut=max(cut,-q.z);
		float sh=smax(shell,-cut,.018);
		vec2 r=vec2(sh,cut<.022?6.:1.);
		// Something with a wet surface, further back than it should be.
		vec3 look=normalize(vec3((s<0.?gaze_l:gaze_r)*vec2(.75,.6),1.))*R;
		look=normalize(vec3((s<0.?gaze_l:gaze_r)*vec2(.75,.6),1.));
		vec3 in_=R*vec3((s<0.?gaze_l:gaze_r)*vec2(.115,.12),0.);
		float ball=length(q-vec3(s*.345,.075,.50)-in_)-.200;
		if(ball<r.x)r=vec2(ball,2.);
		float ta=a/.105,ti=abs(fract(ta)-.5)*.105;
		float mid=-.40-.055*jaw,ty=abs(abs(q.y-mid-.05*a*a)-.045-.075*jaw)-.040;
		float teeth=max(max(abs(rad-.70)-.03,ty),max(ti-.047,abs(a)-.62));
		if(teeth<r.x)r=vec2(teeth,3.);
		float back=length(q-vec3(0.,0.,-.05))-.52;
		if(back<r.x)r=vec2(back,5.);
		return vec2(r.x*.62,r.y);
	}
	vec3 bulk=design==2?vec3(.90,1.,.90):vec3(.985,.975,.92);
	d=ell(q-vec3(0.,0.,0.),bulk);
	float up=max(smile+s*smile_side,0.);
	// What a ball would never have: temples, cheekbones, a chin, the hollow between.
	d=smax(d,-(length(m-vec3(1.13,.30,.52))-.40),.34);
	d=smin(d,length(m-vec3(.50,-.13+.07*up,.60))-.25,.20);
	d=smax(d,-(length(m-vec3(.88,-.50,.76))-.26),.34);
	d=smin(d,length((q-vec3(0.,-.60-.07*jaw,.42))*vec3(.62,1.,1.))-.30,.30);
	float ss=clamp(q.x/.10,-1.,1.),inner=(brow+ss*brow_side),l=mix(lift.x,lift.y,ss*.5+.5);
	float by=.335+.055*l+.055*inner*(1.-m.x/.34);
	d=smin(d,length((m-vec3(.34,by,.735))*vec3(.55,1.35,1.))-.115,.13);
	d=smax(d,-(length((m-vec3(.355,.085,.93))*vec3(.92,1.05,1.))-.235),.13);
	if(design==2)d=smin(d,length((q-vec3(0.,-.10,.86))*vec3(1.5,.8,1.))-.045,.12);
	else{
		d-=.0045*(fb(vec2(a,q.y)*vec2(26.,30.))-.5)+.0030*sin(q.y*95.+6.*fb(vec2(a*5.,q.y*9.)))*gauss(vec2(abs(a)-.78,q.y-.02),vec2(.17,.20))*up;     // loose skin, and small folds beside the eyes
		d+=.0035*sin(q.y*70.+5.*fb(vec2(a*4.,3.)))*gauss(vec2(a,q.y-.60),vec2(.42,.13))*max(0.,inner+.4*l);                              // the forehead creases
	}
	// Skin folds where a smile pushes it, and keeps the fold.
	float fold=a*s-(mouth_w()+.10-.34*max(0.,q.y+.40));
	d+=.026*min(up,1.3)*exp(-fold*fold*380.)*smoothstep(-.46,-.30,q.y)*smoothstep(-.02,-.18,q.y)*step(0.,q.z);
	d+=.020*smoothstep(.10,.0,abs(m.x-.36))*exp(-pow((q.y+.135+.02*up)/.022,2.))*step(0.,q.z);   // under the eyes
	d+=.006*(fb(q.xy*vec2(5.,9.))-.5);
	// ---- mouth
	if(q.z>0.){
		float lip=smoothstep(1.12,.75,abs(a)/mouth_w());
		d-=.030*lip*exp(-pow((e-.034)/.036,2.));
		float cut=max(e,w*.8);
		d=smax(d,-max(cut,.60-rad),.030);
	}
	vec2 r=vec2(d,1.);
	// ---- eyes and lids
	vec3 le=q-eye_at(s);
	float el=length(le),ball=el-ER;
	if(ball<r.x)r=vec2(ball,2.);
	float lid=s<0.?lid_l:lid_r,sq=max(0.,squint+s*squint_side);
	float ph=atan(le.y,le.z),wide=sqrt(max(0.,1.-pow(le.x/(ER*1.10),2.)));
	float tU=mix(-.30,design==2?.46:.62,clamp(lid,0.,1.))+.55*max(0.,lid-1.),tL=mix(-.62,-.22,clamp(sq,0.,1.));
	tU=mix(-.12,tU,wide)+inner*le.x*s*-.9;
	tL=mix(-.12,tL,wide);
	tL=mix(tL,tU-.02,under);
	float shell=abs(el-ER-.020)-.013;
	float lids=min(max(shell,(tU-ph)*ER*.8),max(shell,(ph-tL)*ER*.8));
	lids=max(lids,-le.z-.02);
	if(lids<r.x+.03){float k=smin(r.y>1.5?1e3:r.x,lids,.035);if(k<r.x)r=vec2(k,1.);}
	// ---- teeth: small, even, too many
	float ta=a/.088,id=floor(ta),fx=abs(fract(ta)-.5)*.088;
	float top=my+g+.012-q.y,low=q.y-(my-g-.012);
	float len=.105-.012*abs(id+.5)*.4+.014*h1(vec2(id,3.));
	float tr=abs(rad-.865)-.028;
	float t1=max(max(tr,max(-top,top-len)),fx-.0405),t2=max(max(tr+.012,max(-low,low-.055)),fx-.0385);
	float teeth=smax(min(t1,t2),abs(a)-mouth_w()*.98,.02);
	if(design==0&&teeth<r.x)r=vec2(teeth,3.);
	float tongue=length((q-vec3(0.,-.62-.05*jaw,.48))*vec3(.8,1.3,1.))-.25;
	if(tongue<r.x)r=vec2(tongue,4.);
	float back=rad-.56;
	if(back<r.x)r=vec2(back,5.);
	return vec2(r.x*.68,r.y);
}
vec3 normal(vec3 p){vec2 e=vec2(.004,-.004);return normalize(e.xyy*map(p+e.xyy).x+e.yyx*map(p+e.yyx).x+e.yxy*map(p+e.yxy).x+e.xxx*map(p+e.xxx).x);}
vec3 render(vec2 u,out float alpha,out float rim){
	alpha=0.;rim=0.;
	float grow=1.+.012*breath;
	u/=grow;
	if(dot(u,u)>1.22)return vec3(0.);
	vec3 ro=R*vec3(u*.94,3.),rd=normalize(R*vec3(u*.06,-3.+0.));
	float t=1.75;vec2 h=vec2(0.);float close=9.;
	for(int i=0;i<64;i++){h=map(ro+rd*t);close=min(close,h.x);if(h.x<.0012||t>4.)break;t+=h.x;}
	if(t>4.||h.x>.02)return vec3(0.);
	alpha=1.;
	vec3 p=ro+rd*t,n=normal(p),v=-rd;
	vec3 L=R*normalize(vec3(-.5,.66,.60)),H=normalize(L+v);
	float s=sign(p.x);
	rim=pow(1.-max(0.,dot(n,v)),2.);
	// Shadow and the dark that gathers in hollows.
	float sh=1.,k=.03;
	for(int i=0;i<12;i++){float x=map(p+n*.012+L*k).x;sh=min(sh,9.*x/k);k+=clamp(x,.02,.12);if(sh<.02)break;}
	sh=clamp(sh,0.,1.);
	float ao=0.,am=1.;
	for(int i=1;i<5;i++){float dd=.045*float(i);ao+=am*(dd-map(p+n*dd).x/.68);am*=.62;}
	ao=clamp(1.-1.9*ao,0.,1.);
	float dif=dot(n,L),wrap=clamp((dif+.45)/1.45,0.,1.);
	vec2 a=vec2(abs(p.x),p.y);
	vec3 col;
	if(h.y<1.5||h.y>5.5){
		if(design==1){
			// Glazed once, handled for years. The paint of the cheeks has rubbed off on something.
			vec3 base=mix(vec3(.96,.70,.79),vec3(.90,.62,.72),fb(p.xy*3.));
			float rub=smoothstep(.42,.60,fb(p.xy*vec2(9.,5.)+3.));
			base=mix(base,vec3(.86,.35,.48),.75*gauss(a-vec2(.60,-.22),vec2(.17,.10))*(.35+.65*rub));
			float craze=smoothstep(.030,.0,abs(fb(p.xy*6.+11.)-.5))*smoothstep(.45,.62,fb(p.xy*1.7+2.));
			base=mix(base,vec3(.55,.33,.42),craze*.55);
			if(h.y>5.5)base=vec3(.80,.66,.62);
			col=base*mix(vec3(.30,.20,.31),vec3(1.05,1.02,1.),wrap*mix(.45,1.,sh))*mix(.35,1.,ao);
			vec2 w=(p.xy-vec2(-.46,.55))/vec2(.13,.10);
			col+=vec3(1.,.95,.97)*(.45*smoothstep(1.05,.80,length(w))+.10*pow(max(0.,dot(n,H)),20.)*sh);
			col+=vec3(.9,.75,.85)*rim*.10;
		}else{
			vec3 base=design==0?mix(vec3(.985,.775,.825),vec3(.87,.64,.70),smoothstep(.25,.75,fb(p.xy*4.+1.)))*(.93+.14*n2(p.xy*34.)):vec3(.83,.715,.74);
			if(design==0){
				base=mix(base,vec3(.80,.28,.40),.85*gauss(a-vec2(.60,-.16),vec2(.15,.085))*(.5+.6*smoothstep(.09,.0,abs(fb(p.xy*15.)-.5))));
				float vein=smoothstep(.022,.0,abs(fb(p.xy*4.5+vec2(s*3.,0.))-.5));
				base=mix(base,vec3(.55,.50,.66),.10*vein*smoothstep(.15,.6,p.y));
				base=mix(base,vec3(.34,.17,.27),.92*gauss(a-vec2(.355,.05),vec2(.235,.215)));                           // bruised round the eyes
				float e=abs(p.y-mouth_mid(atan(p.x,p.z)))-mouth_gap(atan(p.x,p.z));
				base=mix(base,vec3(.62,.24,.30),.75*smoothstep(.062,.02,e)*smoothstep(1.06,.9,abs(atan(p.x,p.z))/mouth_w()));
			}else{
				base=mix(base,vec3(.86,.34,.46),.85*gauss(a-vec2(.56,-.18),vec2(.17,.10)));
				base=mix(base,vec3(.085,.060,.085),.97*gauss(a-vec2(.35,.035),vec2(.255,.255)));
				float e=abs(p.y-mouth_mid(atan(p.x,p.z)))-mouth_gap(atan(p.x,p.z));
				base=mix(base,vec3(.20,.09,.11),.9*smoothstep(.040,.012,e)*smoothstep(1.08,.95,abs(atan(p.x,p.z))/mouth_w()));
			}
			vec3 li=mix(vec3(.36,.19,.27),vec3(1.16,1.12,1.11),vec3(pow(wrap,.95),pow(wrap,1.45),pow(wrap,1.35))*mix(.42,1.,sh));
			if(design==2)li=mix(vec3(.17,.115,.16),vec3(1.12,1.10,1.10),smoothstep(.12,.92,wrap)*mix(.35,1.,sh));
			col=base*li*mix(vec3(.34,.20,.24),vec3(1.),ao);
			if(design==0){
				col+=vec3(1.,.93,.90)*pow(max(0.,dot(n,H)),13.)*(.020+.05*n2(p.xy*70.))*sh;
				vec2 w=(p.xy-vec2(-.46,.55))/vec2(.15,.11);
				col+=vec3(.11,.10,.11)*smoothstep(1.25,.35,length(w)+.25*(n2(p.xy*15.)-.5));                              // where the drawing had its shine
				col+=vec3(1.,.96,.94)*pow(max(0.,dot(n,H)),60.)*.07*sh*n2(p.xy*46.);                                    // damp
			}
			float by=p.y-(.36+.055*(s<0.?lift.x:lift.y)+.055*(brow+s*brow_side)*(1.-a.x/.34)-.7*pow(a.x-.33,2.));
			float hair=smoothstep(.040,.006,abs(by))*smoothstep(.22,.10,abs(a.x-.34));
			if(design==2)col=mix(col,vec3(.12,.09,.10),hair*.8*step(.38,n2(vec2((p.x+by*s*1.4)*95.,p.y*9.))));
		}
		if(tear>.01&&s<0.&&p.z>0.){
			float ty=.0-p.y,tx=p.x+.37-.02*sin(ty*9.);
			float on=step(0.,ty)*step(ty,tear)*smoothstep(.030,.010,abs(tx));
			col=mix(col,design==2?vec3(.05):vec3(1.,.95,.95),on*(design==1?.8:.45));
		}
	}else if(h.y<2.5){
		vec2 gz=(s<0.?gaze_l:gaze_r);
		vec3 c=design==1?vec3(s*.345,.075,.50)+R*vec3(gz*vec2(.115,.12),0.):eye_at(s);
		vec3 look=normalize(R*vec3(gz*vec2(.62,.50),1.)),en=normalize(p-c);
		float ang=acos(clamp(dot(en,look),-1.,1.));
		if(design==0){
			// Black from edge to edge until it turns far enough to show you there is a white.
			col=mix(vec3(.62,.50,.48),vec3(.020,.010,.016),smoothstep(1.02,.86,ang));
			col=mix(col,vec3(.10,.035,.05),smoothstep(.30,.62,ang)*smoothstep(.88,.70,ang)*.8);
			col*=mix(.25,1.,sh)*mix(.4,1.,ao);
		}else if(design==1){
			col=vec3(.030,.013,.020)+vec3(.24,.10,.15)*smoothstep(.16,.05,abs(ang-.44))+vec3(.20,.16,.16)*smoothstep(.70,1.0,ang);
			col*=.75;
			float lid=s<0.?lid_l:lid_r;
			if(en.y>mix(-.6,1.1,lid)||en.y<-mix(-.1,1.1,clamp(lid+under*-1.,0.,1.)))col=vec3(.115,.060,.072);
		}else{
			// The whites were never painted. Only what looks back.
			col=vec3(.17,.14,.16)*mix(.6,1.2,wrap);
			col=mix(col,vec3(.90,.89,.84)*(.84+.22*n2(en.xy*14.)),smoothstep(.47,.40,ang));
			col=mix(col,vec3(.03,.02,.03),smoothstep(.15,.09,ang));
			col*=mix(.62,1.,ao);
		}
		// Three small windows. They stay where they are in the room when the eye moves.
		bool open_=design!=1||(s<0.?lid_l:lid_r)>.35;
		vec3 rf=transpose(R)*en;
		if(open_&&design<2){
			float gl=smoothstep(.105,.070,length((rf.xy-vec2(-.30,.36))*vec2(1.,1.)))+.9*smoothstep(.070,.040,length(rf.xy-vec2(-.06,.34)))+.8*smoothstep(.060,.035,length(rf.xy-vec2(.36,.36)));
			col+=vec3(1.,.97,.95)*clamp(gl,0.,1.)*(design==1?.80:1.);
		}
	}else if(h.y<3.5){
		float ta=atan(p.x,p.z)/(design==1?.105:.088);
		float root=smoothstep(.03,.0,abs(fract(ta)-.5)*-1.+.5);
		col=mix(vec3(1.02,.97,.88),vec3(.86,.74,.60),.6*root+.4*h1(vec2(floor(ta),7.)));
		col*=mix(vec3(.30,.17,.17),vec3(1.10),wrap*mix(.85,1.,sh))*mix(.55,1.,ao)*(design==1?.62:1.);
		col+=.25*pow(max(0.,dot(n,H)),40.)*sh;
	}else if(h.y<4.5)col=(design==2?vec3(.12,.05,.06):vec3(.46,.17,.21))*mix(.3,1.,wrap)*mix(.3,1.,ao)+.12*pow(max(0.,dot(n,H)),30.);
	else col=design==1?vec3(.055,.022,.036):vec3(.075,.022,.032);
	return col;
}
void fragment(){
	vec2 g=(floor(UV*res)+.5)/res;
	vec2 u=(g-.5)*vec2(2.09,-2.09)/zoom;
	if(design==2){
		// Every stroke is one touch of a brush: its own place, direction and load. It is repainted five times a second.
		float f=floor(time*5.);
		vec2 c=u*11.,i=floor(c);float best=9.;vec2 at=u;
		for(int y=-1;y<2;y++)for(int x=-1;x<2;x++){
			vec2 o=i+vec2(float(x),float(y));
			vec2 q=o+vec2(h1(o),h1(o+7.3))+.10*vec2(h1(o+f*1.3)-.5,h1(o+f*2.1)-.5);
			float an=1.1*sin(q.x*.55+1.)+1.3*q.y*.12+.5*(h1(o+3.)-.5);
			vec2 l=c-q;l=vec2(cos(an)*l.x+sin(an)*l.y,-sin(an)*l.x+cos(an)*l.y)*vec2(.55,1.25);
			float dd=dot(l,l)+.25*h1(o+13.);
			if(dd<best){best=dd;at=q/11.;}
		}
		// Broad in the empty places, careful near the eyes and mouth, as anybody would paint a face.
		vec2 hu=(R*vec3(u,sqrt(max(0.,1.-dot(u,u))))).xy;
		float care=max(gauss(abs(hu)-vec2(.36,.09),vec2(.27,.19)),gauss((hu-vec2(0.,-.34))*vec2(.55,1.),vec2(.30,.14)));
		float rad=length(u);
		if(rad>.80)at*=min(1.,.930/max(length(at),.01));                            // the strokes stop at the edge of the head, roughly
		u=rad>.945+.022*(n2(u*7.)-.5)?u*2.:mix(at,u,smoothstep(.25,.80,care));
	}
	float al,rim;
	vec3 col=render(u,al,rim);
	if(design==2)col=mix(col,col*(.86+.28*n2(g*res*vec2(.22,.9))),.7);
	// The outline Pip was drawn with.
	if(al>.5){
		float a2=0.,x;vec2 px=vec2(2.09/res/zoom,0.);
		if(dot(u,u)>.60){render(u*(1.+1.9*px.x/max(length(u),.1)),a2,x);if(a2<.5&&design<2)col=vec3(.24,.13,.20);}
	}
	float st=design==2?18.:34.;
	col=floor(clamp(col,0.,1.2)*st+.5+(h1(g*res)-.5)*.5)/st;
	COLOR=mix(texture(TEXTURE,UV),vec4(col,al),live)*tint;
}
