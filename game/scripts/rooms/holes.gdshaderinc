// Small holes, close together (f041.gd). They sit where holes.gd says: a crooked honeycomb, one to a cell, in the texture `cells`
// (rg: how far off the middle, b: how wide, a: anybody's guess). Each is a pocket with a depth, and in the pocket there can be an eye.
// p: metres on the surface. v: the way one looks, in the frame of that surface (z comes out of it).
uniform sampler2D cells:filter_nearest,repeat_enable;
uniform float cell=.024;
uniform float wide=.0072;                     // how wide a hole gets
uniform vec4 from_a=vec4(0.,0.,0.,.12);      // it begins at xy, has come as far as z, and w is how broad the edge of it is
uniform vec4 from_b=vec4(0.,0.,0.,.12);
uniform float eyes:hint_range(0,1)=0.;       // how many are open
uniform vec3 him=vec3(0.,0.,1.);             // where he is, in this frame
uniform float strain=0.;                     // 1: they press out against the rim
uniform vec3 inside:source_color=vec3(.055,.030,.026);
uniform vec3 lid:source_color=vec3(.42,.27,.21);
uniform float now=0.;
struct Hole{vec2 c;float r;float d;float n;float k;};
Hole hole_at(vec2 p){
	Hole best=Hole(vec2(0.),0.,9.,0.,0.);
	float by=99.;
	float row=floor(p.y/(cell*.866));
	for(int j=-1;j<=1;j++){
		float y=row+float(j);
		float odd=mod(y,2.)*.5;
		float col=floor(p.x/cell-odd);
		for(int i=-1;i<=1;i++){
			vec2 id=vec2(col+float(i),y);
			vec4 q=texelFetch(cells,ivec2(mod(id,64.)),0);
			vec2 c=vec2((id.x+odd+.5+(q.r-.5)*.44)*cell,(id.y+.5+(q.g-.5)*.44)*cell*.866);
			float d=length(p-c);
			if(d<by){
				by=d;
				float late=.80+.40*q.a;
				float a=smoothstep(from_a.z,from_a.z-from_a.w,length(c-from_a.xy)*late);
				float b=smoothstep(from_b.z,from_b.z-from_b.w,length(c-from_b.xy)*late);
				best=Hole(c,wide*(.62+.62*q.b),d,q.a,max(a*step(.0001,from_a.z),b*step(.0001,from_b.z)));
			}
		}
	}
	return best;
}
// What one sees in it. Gives the colour, and in a how wet it is. n: the normal.
vec4 pocket(vec2 p,vec3 v,Hole h,float r,vec3 skin_,out vec3 n){
	vec2 q=p-h.c;
	v=normalize(v);
	v.z=min(v.z,-.12);
	// the wall of the pocket
	vec2 w=v.xy;
	float a=max(dot(w,w),1e-6),b=dot(q,w),c=dot(q,q)-r*r;
	float t=(-b+sqrt(max(b*b-a*c,0.)))/a;
	vec3 hit=vec3(q,0.)+v*t;
	float deep=-hit.z/r;
	n=normalize(vec3(-hit.xy/r,.25));
	vec3 col=mix(skin_*.55,inside,smoothstep(.0,1.1,deep))*exp(-deep*.75);
	float wet=.35;
	// and what sits in it
	float e=smoothstep(h.n*.72,h.n*.72+.20,eyes);
	float R=r*.90;
	float back=r*mix(1.75,mix(.80,.42,strain),smoothstep(0.,.55,eyes*1.6-h.n*.4));
	vec3 o=vec3(q,back);
	float bb=dot(o,v),cc=dot(o,o)-R*R,dd=bb*bb-cc;
	if(dd>0.){
		float s=-bb-sqrt(dd);
		vec3 at=o+v*s;
		if(length(at.xy)<r*1.02&&at.z>0.&&s<t+r*.4){      // s may be behind him: they stand out of it when they press
			vec3 m=at/R;
			vec3 gaze=normalize(him-vec3(h.c,-back)+vec3(sin(now*.7+h.n*40.),cos(now*.9+h.n*70.),0.)*.012);
			gaze=normalize(vec3(clamp(gaze.xy/max(gaze.z,.2),-.62,.62),1.));
			float look=dot(m,gaze);
			float iris=smoothstep(.845,.865,look),pupil=smoothstep(.940,.952,look);
			vec3 white=mix(vec3(.80,.74,.64),vec3(.62,.30,.24),smoothstep(.35,.95,length(m.xy))*.75);
			vec3 tone=mix(vec3(.30,.33,.25),vec3(.30,.19,.08),step(.5,fract(h.n*7.3)));
			vec3 eye=mix(white,tone*(.55+.75*smoothstep(.85,.94,look)),iris);
			eye=mix(eye,vec3(.006),pupil);
			// lids, from above and from below, and each blinks when it likes
			float blink=smoothstep(.965,.985,fract(now*(.13+.10*h.n)+h.n*11.))*(1.-smoothstep(.988,1.,fract(now*(.13+.10*h.n)+h.n*11.)));
			float open=e*(1.-blink);
			float up=mix(-.10,.78,open),dn=mix(-.12,-.70,open);
			float shut=max(smoothstep(up-.05,up,m.y+.10*m.x*m.x),smoothstep(dn+.05,dn,m.y-.08*m.x*m.x));
			vec3 skin2=mix(lid,skin_,.45)*(.80+.20*sin(m.y*34.+h.n*9.));
			skin2*=mix(1.,.45,smoothstep(.07,.0,min(abs(m.y-up),abs(m.y-dn))));
			col=mix(eye,skin2,shut);
			col*=smoothstep(1.15,.55,length(at.xy)/r)*.75+.25;
			n=normalize(mix(m,normalize(vec3(m.xy,1.)),.2));
			wet=mix(1.,.45,shut);
		}
	}
	return vec4(col,wet);
}
// How the rim stands up round it: the slope, and how much of it is there.
vec3 rim(vec2 p,Hole h,float r){
	float x=h.d/r;
	float ring=smoothstep(1.62,1.16,x)*smoothstep(.86,1.10,x);
	vec2 out_=(p-h.c)/max(h.d,1e-5);
	return vec3(out_*(x-1.24)*2.4*ring,ring);
}
