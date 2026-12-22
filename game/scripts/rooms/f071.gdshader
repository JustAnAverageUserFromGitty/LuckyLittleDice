shader_type spatial;
// What stands on the shelves of F071, read from a hand's width away: card boxes, lever files, bundles of paper.
// COLOR = its own tone, INSTANCE_CUSTOM = seed, kind (0 box, .4 file, .8 bundle), age, which way it faces (1 or -1 along x)
varying vec3 p;
varying vec3 s;
varying flat vec4 own;
varying vec3 nm;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
void vertex(){
	s=vec3(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz),length(MODEL_MATRIX[2].xyz));
	p=VERTEX;
	nm=NORMAL;
	own=INSTANCE_CUSTOM;
}
float hash(vec2 v){return fract(sin(dot(v,vec2(127.1,311.7)))*43758.5);}
float box(vec2 q,vec2 c,vec2 h){vec2 d=abs(q-c)-h;return max(d.x,d.y);}
// a line of handwriting: a wandering stroke with loops, thick and thin
float hand(vec2 q,float seed,float high){
	float w=sin(q.x*910.+seed*40.)*.5+sin(q.x*1630.+seed*17.)*.32+sin(q.x*430.+seed)*.3;
	float gap=step(.18,hash(vec2(floor(q.x*62.),floor(seed*99.))));
	float d=abs(q.y-w*high)/(1.+abs(cos(q.x*910.+seed*40.))*1.6);
	return (1.-smoothstep(.00035,.0009,d))*gap;
}
void fragment(){
	vec3 a=abs(nm);
	vec2 q;                                              // metres on this face
	if(a.x>a.y&&a.x>a.z)q=p.zy*s.zy;
	else if(a.y>a.z)q=p.xz*s.xz;
	else q=p.xy*s.xy;
	float seed=own.x;
	vec2 off=vec2(seed*7.3,seed*3.1);
	float fine=texture(grain,q*9.+off).r;
	float mid=texture(grain,q*2.1+off.yx).r;
	float wide=texture(grain,q*.55+off).r;
	vec3 c=COLOR.rgb;
	float rough=.93;
	float high=0.;
	bool front=a.x>.5&&nm.x*own.w>0.;
	vec2 h=s.zy*.5;                                      // half the face
	float edge=min(h.x-abs(q.x),h.y-abs(q.y));
	if(own.y<.2){
		// corrugated card, brushed across, darker where hands have been
		c*=.80+.28*fine+.16*(mid-.5);
		high=fine*.35+.25*sin(q.x*1300.)*.12;
		c=mix(c,c*1.32+.03,(1.-smoothstep(.0,.0045+.004*mid,edge))*.75);
		c*=1.-.33*own.z*smoothstep(.42,.75,wide);
		if(front){
			vec2 hole=vec2(0.,h.y*.36);
			float d=length(vec2(max(abs(q.x-hole.x)-.022,0.),q.y-hole.y))-.013;
			c*=1.-.35*own.z*(1.-smoothstep(.0,.05,d));   // fingers
			c=mix(vec3(.012,.010,.009),c,smoothstep(-.0008,.0008,d));
			vec2 lab=vec2((seed-.5)*.03,-h.y*.30);
			vec2 lh=vec2(min(.052,h.x*.55),.030);
			vec2 lq=q-lab;
			float tilt=(hash(vec2(seed,4.))-.5)*.10;
			lq=mat2(vec2(cos(tilt),sin(tilt)),vec2(-sin(tilt),cos(tilt)))*lq;
			float l=box(lq,vec2(0.),lh);
			if(l<0.){
				vec3 paper=mix(vec3(.78,.74,.62),vec3(.60,.50,.34),own.z*.8+.3*(mid-.5))*(.92+.12*fine);
				paper=mix(paper,vec3(.42,.12,.10),(1.-smoothstep(.0004,.0009,abs(abs(l+.0035)-.0006))));
				for(int i=0;i<3;i++){
					float y=lh.y*(.48-.45*float(i));
					paper*=1.-.35*(1.-smoothstep(.0002,.0005,abs(lq.y-y+.006)));
					float on=step(abs(lq.x+.004*float(i)),lh.x*(.72-.16*float(i)));
					paper=mix(paper,vec3(.07,.075,.13),hand(vec2(lq.x*(1.-.2*float(i)),lq.y-y),seed*9.+float(i)*3.7,.0033)*on*.85);
				}
				c=paper*(1.-.25*smoothstep(-.004,0.,l));
				high+=.4;
			}
			c*=1.-.45*(1.-smoothstep(0.,.0022,abs(l)))*step(0.,l);
		}
	}else if(own.y<.6){
		// a file: marbled paper on board, cloth on the spine, one steel ring
		float m=smoothstep(.42,.60,texture(grain,q*5.+off+.12*vec2(fine,mid)).r);
		c=mix(c*.55,c*1.15,m);
		rough=.62;
		if(front){
			c=COLOR.rgb*(.52+.16*sin(q.y*2600.)*.4+.25*fine);
			float d=length(q-vec2(0.,-h.y*.62));
			c=mix(c,vec3(.36,.36,.35),1.-smoothstep(.0118,.0124,d));
			c=mix(c,vec3(.01),1.-smoothstep(.0088,.0094,d));
			float l=box(q,vec2(0.,h.y*.30),vec2(h.x*.74,h.y*.42));
			if(l<0.){
				c=mix(vec3(.74,.70,.58),vec3(.55,.45,.30),own.z)*(.9+.15*fine);
				for(int i=0;i<4;i++){float y=h.y*(.58-.18*float(i));c=mix(c,vec3(.07,.07,.12),hand(vec2(q.x,q.y-y),seed*5.+float(i)*2.3,.0026)*step(abs(q.x),h.x*.58)*.85);}
			}
		}
		c=mix(c,vec3(.40,.36,.30),(1.-smoothstep(0.,.0022+.003*mid*own.z,edge))*.8);
	}else{
		// loose sheets, tied. Each edge a slightly different white
		float n=floor(q.y*2300.+2.*mid);
		c=mix(vec3(.70,.64,.50),vec3(.44,.35,.23),own.z*.7+.35*hash(vec2(n,seed)));
		c*=.72+.45*hash(vec2(n,seed+3.));
		c*=1.-.4*smoothstep(.55,.8,wide);
		if(a.y>.5)c=mix(vec3(.70,.65,.52),vec3(.50,.41,.28),own.z)*(.85+.2*fine);
		float st=min(abs(q.x-.02*sin(seed*30.)),a.y>.5?9.:9.);
		c=mix(c,vec3(.33,.25,.16)*(.7+.6*step(.5,fract((q.y+q.x)*330.))),1.-smoothstep(.0014,.0019,st));
	}
	// dust lies on everything that faces up
	c=mix(c,vec3(.34,.32,.29),clamp(nm.y,0.,1.)*(.45+.35*mid));
	ALBEDO=c;
	ROUGHNESS=rough;
	SPECULAR=.25;
	NORMAL=normalize(NORMAL+.0*high);
}
