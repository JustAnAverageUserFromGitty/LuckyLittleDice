shader_type canvas_item;
// One human eye, close enough to touch: lids with lashes, a wet white with veins, an iris made of fibres, and a window in it.
// The middle of the square is the middle of the eye; the corners of the eye are at x -1 and 1, y goes up. Used by ui_in.gd.
uniform vec2 gaze=vec2(0.);        // -1..1
uniform float lid=1.;              // 0 shut, 1 open
uniform float pupil=.4;            // 0 a pinprick, 1 all black
uniform float side=1.;             // which corner is the inner one
uniform float seed=0.;
uniform vec3 skin=vec3(.86,.82,.74);
uniform vec3 iris_a=vec3(.20,.26,.27);
uniform vec3 iris_b=vec3(.55,.60,.53);
uniform float somebody=0.;         // who stands in the window it reflects
uniform float light=1.;            // the room it is in
uniform float whole=1.;            // 0..1 how much of it is there
const float SPAN=1.7;              // the square reaches this far from the middle
float h1(vec2 p){vec3 q=fract(vec3(p.xyx)*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
float n2(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(h1(i),h1(i+vec2(1,0)),f.x),mix(h1(i+vec2(0,1)),h1(i+vec2(1,1)),f.x),f.y);}
float fb(vec2 p){return .5*n2(p)+.27*n2(p*2.07+5.)+.15*n2(p*4.2+9.)+.08*n2(p*8.7+2.);}
// Noise round a circle, without a seam.
float ringed(float a,float turns,float z){return n2(vec2(cos(a),sin(a))*turns+z);}
float top_at(float x){return .505*lid*pow(max(0.,1.-x*x),.62)*(1.-.17*x*side)+(lid-1.)*.20*(1.-x*x);}
float low_at(float x){return -.285*pow(max(0.,1.-x*x),.80)*(.55+.45*lid)*(1.+.12*x*side);}
void fragment(){
	vec2 q=(UV-.5)*2.*SPAN;q.y=-q.y;
	float px=max(fwidth(q.x),.0005);
	q+=(vec2(n2(q*1.7+seed),n2(q*1.7+seed+20.))-.5)*.035;
	float x=q.x,y=q.y;
	float up=top_at(clamp(x,-1.,1.)),lo=low_at(clamp(x,-1.,1.));
	up=max(up,lo+.004);
	float inside=smoothstep(-px,px,up-y)*smoothstep(-px,px,y-lo)*smoothstep(1.,1.-2.*px,abs(x));
	// ---- the ball
	vec2 g=gaze*vec2(.40,.17)+vec2(0.,.05);
	vec2 b=q-vec2(0.,.05);
	float bulge=sqrt(max(0.,1.-dot(b,b)*.72));
	vec2 e=(q-g);
	e/=mix(vec2(1.),vec2(1.-.16*abs(gaze.x),1.-.05*abs(gaze.y)),1.);   // turned away, it is seen at an angle
	float r=length(e),a=atan(e.y,e.x);
	vec3 white=vec3(.755,.715,.675)*(.36+.64*bulge)*(.93+.12*fb(q*5.+seed));
	white=mix(white,vec3(.76,.50,.45),.55*smoothstep(.62,1.02,abs(x)));
	float v1=abs(fb(vec2(x*3.6+seed,y*8.)+fb(q*3.)*1.6)-.47),v2=abs(fb(vec2(x*8.+seed*3.,y*15.)+fb(q*7.)*1.2)-.47);
	float far=smoothstep(.44,.95,r);
	white=mix(white,vec3(.66,.17,.15),(smoothstep(.030,.0,v1)*.62+smoothstep(.026,.0,v2)*.34)*far*(.45+.55*smoothstep(.3,1.,abs(x))));
	white=mix(white,vec3(.62,.63,.68),.30*(1.-far));
	// the pink corner
	float inner=smoothstep(.80,.93,x*side+.05*n2(q*9.));
	white=mix(white,mix(vec3(.70,.34,.31),vec3(.86,.55,.49),fb(q*11.)),inner);
	// ---- iris
	const float IR=.455;
	float pr=mix(.075,.40,pupil)*(1.+.018*(ringed(a,5.,seed)-.5));
	float k=clamp((r-pr)/(IR-pr),0.,1.);
	float wave=.05*sin(a*7.+seed)+.07*(n2(vec2(r*16.,seed))-.5);
	float f1=ringed(a+wave,17.,seed+k*1.3),f2=ringed(a-wave*.6,39.,seed+3.+k*1.8),f3=ringed(a,78.,seed+7.+k*1.1);
	float fibre=.46*f1+.34*f2+.20*f3;
	vec3 iris=mix(iris_a,iris_b,smoothstep(.22,.80,fibre));
	float collar=.34+.07*(ringed(a,8.,seed+1.)-.5);
	iris=mix(iris,vec3(.50,.36,.20)*(.55+.75*fibre),.72*smoothstep(collar+.16,collar-.12,k));
	iris*=1.-.45*smoothstep(.035,.0,abs(k-collar))*f1;
	float hole=smoothstep(.70,.84,ringed(a,6.,seed+11.))*smoothstep(.22,.0,abs(k-.52));   // the small pits in it
	iris*=1.-.55*hole;
	iris*=.62+.62*smoothstep(.55,-.7,e.y/IR*.8+.25);          // light falls through the front and lands on the far side
	iris*=1.-.86*smoothstep(.74,1.,k);
	iris=mix(vec3(.004,.004,.006),iris,smoothstep(0.,.035+px*2.,r-pr));
	vec3 c=mix(iris,white,smoothstep(IR-.030-px,IR+.026+px,r));
	// ---- the lid's shadow, then what is wet
	float under=up-y;
	c*=.26+.74*smoothstep(-.03,.25,under);
	c*=.72+.28*smoothstep(.0,.10,y-lo);
	vec2 w=e-vec2(-.15,.155);                                   // a window, bent by the curve
	w+=w*dot(e,e)*.55;w.x+=.10*w.y;
	vec2 half_=vec2(.115,.145);
	float pane=smoothstep(.012+px,-.004,max(abs(w.x)-half_.x,abs(w.y)-half_.y));
	pane*=smoothstep(.004,.010+px,abs(w.x))*smoothstep(.004,.010+px,abs(w.y-.02));
	vec2 m=(w-vec2(.004,-.052))/vec2(1.,1.);
	float man=max(smoothstep(.026,.021,length((m-vec2(0.,.088))/vec2(.85,1.1))),smoothstep(.006,-.002,max(abs(m.x)-(.040-.010*smoothstep(.02,.06,m.y)),abs(m.y+.02)-.080)));
	pane*=1.-man*somebody*.97;
	c+=vec3(.93,.97,1.)*pane*.80*smoothstep(.0,.05,under);
	c+=vec3(.55,.62,.70)*.10*smoothstep(IR,.10,r)*smoothstep(-.2,.45,e.y);
	c+=vec3(1.,.96,.92)*.42*smoothstep(.026,.002,abs(y-lo-.017))*(.25+.75*smoothstep(.40,.95,fb(vec2(x*9.+seed,y*6.))))*smoothstep(1.,.8,abs(x));
	c+=vec3(1.)*.30*smoothstep(.62,.86,fb(q*13.+3.))*inner;
	// ---- skin: the die's own colour, grown over it
	float cr=y-(up+.13+.05*(1.-x*x)*lid);                      // the crease above the lid
	float grain=.6*(fb(q*17.+seed)-.5)+.55*(fb(q*46.+seed)-.5);
	vec3 s=skin*(.90+.17*grain);
	float lit=.88+.24*smoothstep(-.9,.9,y);
	s*=lit;
	s*=1.-.62*smoothstep(.050+.05*step(0.,cr),.0,abs(cr))*smoothstep(1.15,.8,abs(x));
	s*=1.+.10*smoothstep(.14,.0,abs(y-up-.075))*smoothstep(1.,.7,abs(x));
	s=mix(s,s*vec3(.80,.60,.56),.55*exp(-max(max(y-up,lo-y),0.)*9.)*smoothstep(1.5,.9,abs(x)));
	s*=1.-.22*smoothstep(.05,.0,abs(y-lo+.15+.05*(1.-x*x)))*smoothstep(1.,.6,abs(x));
	s*=1.-.10*smoothstep(.62,.80,fb(vec2(x*9.-y*4.,y*22.+x*6.)));
	float edge_=smoothstep(.055,.012,abs(y-lo+.022))*step(y,lo+.01)*smoothstep(1.02,.94,abs(x));    // the lower lid is thick, and wet on top
	s=mix(s,vec3(.70,.47,.42),.60*edge_);
	c=mix(s,c,inside);
	// ---- lashes
	float lash=0.;
	for(int j=0;j<2;j++){
		float upper=j==0?1.:0.;
		float many=mix(27.,36.,upper);
		for(int o=-4;o<=4;o++){
			float id=floor(x*many)+float(o);
			float rnd=h1(vec2(id,seed+float(j)*9.));
			float root=(id+.5+(rnd-.5)*.8)/many;
			if(abs(root)>.97)continue;
			float ry=upper>.5?max(top_at(root),low_at(root)+.004):low_at(root)-.018;
			float ln=(upper>.5?.25:.10)*(.40+.85*rnd)*(.55+.45*smoothstep(1.,.5,abs(root)));
			float dir=upper>.5?mix(-.55,1.,smoothstep(.0,.75,lid)):-1.;
			float u=(y-ry)/(ln*dir);
			if(u<0.||u>1.)continue;
			float bend=root+root*.17*u*u*(.6+rnd)+(h1(vec2(id,seed+40.))-.5)*.15*u;
			float wide=mix(.0085,.0012,u)*(upper>.5?1.:.7);
			lash=max(lash,smoothstep(wide+px*1.2,wide*.3,abs(x-bend))*mix(.92,.5,u));
		}
	}
	c=mix(c,vec3(.035,.026,.024),lash);
	float line=smoothstep(.030+px,.0,abs(y-up-.006))*smoothstep(1.03,.97,abs(x));
	c=mix(c,vec3(.10,.055,.05),line*.72);
	float skin_a=1.-smoothstep(.62,1.,length(q/vec2(1.42,1.02)));
	c*=light;
	COLOR=vec4(c,max(inside,max(skin_a,lash*.9))*whole);
}
