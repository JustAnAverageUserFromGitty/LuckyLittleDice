shader_type spatial;
render_mode blend_mix,depth_draw_never;
// Rope burn, laid over the father's palm (burn.gd). UV2 is where this bit of skin lies on the open hand, in metres;
// vertex alpha is how much it faces the palm side. `burn` 0..1: red first, then raw, with the top skin rolled up at the edges.
uniform float burn=0.;
uniform float seed=0.;
const int COUNT=14;
// across, along, half width, half length, and 1 rubbed raw or 0 a pale blister
const vec4 AT[14]=vec4[14](
	vec4(.024,-.0235,.0120,.0062),vec4(.004,-.0260,.0130,.0068),vec4(-.017,-.0245,.0110,.0056),vec4(-.034,-.0200,.0070,.0045),
	vec4(.0405,-.0560,.0066,.0090),vec4(.0125,-.0660,.0068,.0105),vec4(-.0135,-.0610,.0062,.0080),vec4(-.0435,-.0480,.0048,.0062),
	vec4(.0460,-.0860,.0056,.0072),vec4(.0146,-.1010,.0054,.0062),vec4(-.0165,-.0930,.0052,.0070),vec4(-.0560,-.0720,.0040,.0048),
	vec4(.0610,-.0060,.0060,.0085),vec4(.0150,-.1225,.0046,.0050));
const float RAW[14]=float[14](1.,1.,.0,1.,1.,.0,1.,0.,1.,1.,0.,1.,1.,0.);
varying float facing;
float h(vec2 p){vec3 q=fract(vec3(p.xyx)*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
float n(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y);}
void vertex(){facing=COLOR.a;}
void fragment(){
	vec2 p=UV2;
	vec2 wob=(vec2(n(p*420.+seed),n(p*420.+31.+seed))-.5)*.0050+(vec2(n(p*1100.+seed),n(p*1100.+9.))-.5)*.0006;
	float red=0.,raw=0.,rim=0.,blister=0.,high=0.;
	for(int i=0;i<COUNT;i++){
		float grow=mix(.55,1.,smoothstep(.25,1.,burn))*(.86+.28*h(vec2(float(i),seed)));
		float d=length((p+wob-AT[i].xy)/(AT[i].zw*grow));
		red=max(red,1.-smoothstep(.7,3.0,d));
		if(RAW[i]>.5){
			raw=max(raw,1.-smoothstep(.84,.96,d));
			// The skin that came away is pushed up towards one end, so it is thicker there.
			float side=.5+.5*clamp((p.y-AT[i].y)/AT[i].w,-1.,1.);
			float w=mix(.10,.34,side)*(.5+n(p*900.+float(i)*7.));
			float r=smoothstep(.76,.92,d)*(1.-smoothstep(.90+w*.5,1.02+w,d))*smoothstep(.22,.55,n(p*330.+float(i)*3.));rim=max(rim,r);high+=r;
		}else{
			float b=1.-smoothstep(.45,.95,d);blister=max(blister,b);high+=.8*b;
		}
	}
	float open=smoothstep(.45,.95,burn);raw*=open;rim*=open;blister*=open;
	float f=n(p*1900.+seed);
	// Grazed lines the way the rope ran, across every finger at once.
	float graze=smoothstep(.60,.82,n(vec2(p.x*160.+seed,p.y*2300.)))*red*smoothstep(.15,.6,burn);
	vec3 c=mix(vec3(.50,.185,.145),vec3(.40,.085,.07),graze);
	c=mix(c,mix(vec3(.31,.030,.028),vec3(.45,.095,.08),f),raw);
	c=mix(c,vec3(.62,.46,.34)*(.88+.2*f),blister*.8);
	c=mix(c,vec3(.60,.46,.35)*(.80+.3*f),rim);
	ALBEDO=c;
	ROUGHNESS=mix(mix(.55,.24,raw),.42,max(rim,blister));SPECULAR=.45;
	vec3 dx=dFdx(VERTEX),dy=dFdy(VERTEX),a=cross(dy,NORMAL),b=cross(NORMAL,dx);float det=dot(dx,a),lift=(high-.6*raw*(1.-rim)+.15*f*raw)*.0011*open;
	NORMAL=normalize(max(abs(det),1e-12)*NORMAL-sign(det)*(dFdx(lift)*a+dFdy(lift)*b));
	ALPHA=clamp(max(red*.74*smoothstep(0.,.5,burn),max(graze*.7,max(raw,max(rim,blister)))),0.,1.)*smoothstep(.45,.75,facing);
}
