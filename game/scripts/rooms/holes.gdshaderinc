// Small holes, close together (f041.gd), as they would lie in skin: big ones, middling ones in the gaps, tiny ones in what is left.
// Where they are: assets/holes/pack.res (tools/pack_holes.py), three honeycombs in one picture; holes.gd counts them out the same way.
// Each is a cup that narrows and gets dark, with a lip; in a few of them there is something: a pale bead, or an eye.
// p: metres on the surface. v: the way one looks, in the frame of that surface (z comes out of it).
uniform sampler2D cells:filter_nearest,repeat_disable;
uniform sampler2D iris_:source_color,repeat_disable,filter_linear_mipmap_anisotropic;      // a photographed eye, straight on
uniform float cell=.024;                      // from one big hole to the next
uniform float least=0.;                       // how open they are before anything has begun
uniform vec4 from_a=vec4(0.,0.,0.,.12);      // it begins at xy, has come as far as z, and w is how broad the edge of it is
uniform vec4 from_b=vec4(0.,0.,0.,.12);
uniform float eyes:hint_range(0,1)=0.;       // how far those are open that there are
uniform float eye_share=.22;                 // in how many there is one
uniform float beads:hint_range(0,1)=0.;      // how far the pale things have come up
uniform float bead_share=.30;
uniform vec3 him=vec3(0.,0.,1.);             // where he is, in this frame
uniform float strain=0.;                     // 1: they press out against the rim
uniform vec3 inside:source_color=vec3(.055,.030,.026);
uniform vec3 bead:source_color=vec3(.80,.70,.52);
uniform float now=0.;
struct Hole{vec2 c;float r;float d;float n;float k;float big;};
Hole hole_at(vec2 p,float px){
	Hole best=Hole(vec2(0.),0.,9.,0.,0.,0.);
	float by=99.;
	float top=0.;
	for(int l=0;l<3;l++){
		float m=32.*exp2(float(l)),s=cell/exp2(float(l));
		float seen=smoothstep(2.,5.,s/max(px,1e-7));      // too small to be seen from here: not there, or it swims
		if(seen<=0.)break;
		float row=floor(p.y/(s*.8660254));
		for(int j=-1;j<=1;j++){
			float y=row+float(j),odd=mod(y,2.)*.5,col=floor(p.x/s-odd);
			for(int i=-1;i<=1;i++){
				vec2 id=vec2(col+float(i),y);
				vec4 q=texelFetch(cells,ivec2(mod(id,m))+ivec2(0,int(top)),0);
				if(q.b<=0.)continue;
				vec2 c=vec2((id.x+odd+q.r)*s,(id.y+q.g)*s*.8660254);
				float d=length(p-c),r=q.b*s*seen;
				if(d-r<by){
					by=d-r;
					float late=.80+.40*q.a;
					float a=smoothstep(from_a.z,from_a.z-from_a.w,length(c-from_a.xy)*late)*step(.0001,from_a.z);
					float b=smoothstep(from_b.z,from_b.z-from_b.w,length(c-from_b.xy)*late)*step(.0001,from_b.z);
					best=Hole(c,r,d,q.a,max(least*(.55+.45*q.a),max(a,b)),1.-.5*float(l));
				}
			}
		}
		top+=m;
	}
	return best;
}
// What one sees in it. Gives the colour, and in a how wet it is. n: the normal.
vec4 pocket(vec2 p,vec3 v,Hole h,float r,vec3 skin_,vec3 who,out vec3 n){
	vec2 q=p-h.c;
	v=normalize(v);
	v.z=min(v.z,-.12);
	// a cup: the further in, the narrower
	float s=mix(.34,.62,fract(h.n*5.7));
	float A=dot(v.xy,v.xy)-s*s*v.z*v.z,B=dot(q,v.xy)-s*r*v.z,C=min(dot(q,q)-r*r,-1e-9);
	float t=-C/(B+sqrt(max(B*B-A*C,0.)));
	vec3 hit=vec3(q,0.)+v*t;
	float deep=-hit.z/r;
	n=normalize(vec3(-hit.xy/max(length(hit.xy),1e-6),s));
	vec3 near_=skin_*vec3(.92,.70,.62),mid=skin_*vec3(.50,.24,.20);
	vec3 col=mix(mix(near_,mid,smoothstep(.0,.75,deep)),inside,smoothstep(.45,1.35,deep));
	col*=1.-.85*smoothstep(.55,1.7,deep);
	float wet=.45*smoothstep(0.,.8,deep);
	// and what sits in it
	float eye_=step(h.n,eye_share)*step(.4,h.big)*step(.001,eyes);
	float bead_=step(1.-bead_share,h.n)*step(.4,h.big)*step(.001,beads);
	if(eye_+bead_>0.){
		float up=eye_>0.?smoothstep(h.n/max(eye_share,.01)*.5,h.n/max(eye_share,.01)*.5+.5,eyes):smoothstep((1.-h.n)*1.6,(1.-h.n)*1.6+.5,beads);
		float R=r*mix(.60,.90,up);
		float back=r*mix(2.6,mix(.80,.45,strain),up)+r*.04*sin(now*(1.1+2.*h.n)+h.n*50.);
		vec3 o=vec3(q,back);
		float bb=dot(o,v),cc=dot(o,o)-R*R,dd=bb*bb-cc;
		if(dd>0.){
			float e=-bb-sqrt(dd);
			vec3 m=(o+v*e)/R;
			float out_=length(q+v.xy*e)/r;
			float dark=clamp(1.15-(back-R*m.z)/r*.55,.02,1.)*mix(1.,.35,smoothstep(.50,1.,out_));
			if(out_<1.02&&eye_>0.){
				// It looks at him. A little unsteady, as eyes are: they jump, they do not swim
				float j=floor(now*(1.3+h.n*3.)+h.n*20.);
				vec3 gaze=who-vec3(h.c,-back);
				gaze=normalize(gaze/max(length(gaze),1e-4)+vec3(fract(sin(j*12.9)*437.)-.5,fract(sin(j*7.7)*917.)-.5,0.)*.035);
				gaze=normalize(vec3(clamp(gaze.xy/max(gaze.z,.2),-.62,.62),1.));
				vec3 a=normalize(cross(vec3(0.,1.,0.),gaze)),b=cross(gaze,a);
				vec2 u=vec2(dot(m,a),dot(m,b));
				vec3 eye=textureLod(iris_,.5+vec2(u.x,-u.y)*.5*.74,clamp(log2(fwidth(p.y)/r*400.),0.,6.)).rgb;     // most of what a lid leaves free is iris
				eye=max(eye-.012,vec3(0.))*.95;
				eye*=mix(vec3(1.),vec3(.86,.62,.55),smoothstep(.55,.95,length(m.xy)));
				float beat=fract(now*(.13+.10*fract(h.n*9.))+h.n*31.);
				float blink=smoothstep(.965,.985,beat)*(1.-smoothstep(.988,1.,beat));
				float open=smoothstep(.45,1.,up)*(1.-blink);
				float hi=mix(-.16,.42,open),lo=mix(-.18,-.52,open);
				hi-=.42*m.x*m.x;                      // an upper lid is an arch, a lower one hangs a little
				lo+=.30*m.x*m.x;
				float shut=max(smoothstep(hi-.03,hi+.01,m.y),smoothstep(lo+.03,lo-.01,m.y));
				vec3 lid=skin_*vec3(.86,.60,.52)*(.88+.12*sin(m.y*30.+h.n*9.));
				lid=mix(lid,skin_*vec3(.95,.55,.50),smoothstep(.10,.0,min(abs(m.y-hi),abs(m.y-lo))));       // its wet edge
				eye*=mix(1.,.40,smoothstep(.26,.0,hi-m.y))*mix(1.,.75,smoothstep(.10,.0,m.y-lo));             // and its shadow
				col=mix(eye,lid,shut)*dark;
				n=normalize(mix(m,vec3(0.,0.,1.),.10));
				wet=mix(1.,.5,shut);
			}else if(out_<1.02){
				float ring=.5+.5*sin(length(m.xy)*13.+h.n*9.);
				col=mix(bead,bead*vec3(.80,.58,.42),smoothstep(.35,1.,length(m.xy)))*(.92+.08*ring);
				col=mix(col,vec3(.16,.07,.04),smoothstep(.17,.10,length(m.xy-vec2(.12,-.10)))*.85);
				col*=dark;
				n=m;
				wet=.85;
			}
		}
	}
	return vec4(col,wet);
}
// The lip round it: the slope, and how much of it is there.
vec3 rim(vec2 p,Hole h,float r){
	float x=h.d/r;
	float ring=smoothstep(1.46,1.14,x)*smoothstep(.90,1.03,x);
	vec2 out_=(p-h.c)/max(h.d,1e-6);
	return vec3(out_*(x-1.15)*4.2*ring,ring);
}
// Skin with that in it. up: how the skin lies here. here: 0 where there are to be none.
void pitted(vec2 p,vec3 v,vec3 up,float here,Hole h,vec3 who,inout vec3 col,inout vec3 n,inout float rough,out float in_,out float near_){
	in_=0.;
	near_=0.;
	float r=h.r*h.k*smoothstep(0.,.8,here);
	if(r<.00008)return;
	float x=h.d/r;
	vec3 skin_=col;
	vec3 round_=rim(p,h,r);
	near_=smoothstep(2.1,1.2,x);
	n=normalize(n+vec3(round_.xy,0.)*mix(.8,1.25,strain));
	col=mix(col,col*vec3(1.00,.70,.62),smoothstep(2.0,1.15,x)*.60);          // sore round about
	col=mix(col,min(skin_*vec3(1.16,1.02,.94)+.015,vec3(1.)),smoothstep(1.24,1.10,x)*.70);      // and the lip itself thin and pale
	rough=mix(rough,.36,round_.z);
	in_=smoothstep(1.03,.96,x);
	if(in_>0.){
		vec3 m;
		vec4 q=pocket(p,v,h,r,skin_,who,m);
		// a cup stands on the skin, whichever way that lies
		vec3 a=normalize(vec3(1.,0.,0.)-up*up.x),b=cross(up,a);
		col=mix(col,q.rgb,in_);
		n=normalize(mix(n,normalize(a*m.x+b*m.y+up*m.z),in_));
		rough=mix(rough,mix(.55,.05,q.a),in_);
	}
}
