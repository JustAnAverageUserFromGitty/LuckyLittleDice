shader_type spatial;
// The outside of the boat: painted planks above, red antifouling below, slime along the waterline, everything streaming wet.
// Wood: "Wood Peeling Paint Weathered" (Poly Haven, CC0).
uniform sampler2D wood : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D relief : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 topsides : source_color = vec3(.12,.21,.25);
uniform vec3 bottom : source_color = vec3(.27,.075,.05);
varying vec3 at;
float h2(vec2 p){ p=fract(p*vec2(.1031,.1030)); p+=dot(p,p.yx+33.33); return fract((p.x+p.y)*p.x); }
float n2(vec2 p){ vec2 k=floor(p),f=fract(p); f=f*f*(3.-2.*f); return mix(mix(h2(k),h2(k+vec2(1,0)),f.x),mix(h2(k+vec2(0,1)),h2(k+vec2(1,1)),f.x),f.y); }
void vertex(){ at=VERTEX; }
void fragment(){
	vec2 p=UV;                                    // along the plank, and round the frames
	vec3 w=texture(wood,p*vec2(.55,.8)).rgb;
	float bare=smoothstep(.04,.20,w.r-w.b);
	float grain=dot(w,vec3(.3,.6,.1))/.10;
	float seam=abs(fract(p.y/.165)-.5)*2.;
	float line=smoothstep(.93,.99,seam);
	float low=smoothstep(-.30,-.34,at.y+.03*(n2(p*2.)-.5));
	vec3 c=mix(topsides,bottom,low);
	c*=.75+.35*n2(vec2(floor(p.y/.165),floor(p.x/2.4)+7.*fract(floor(p.y/.165)*.37)));
	c=mix(c*mix(.75,1.15,clamp(grain,0.,1.6)*.6),w*.55,bare*mix(.75,.25,low));
	// Rust and dirt run down from the deck. Weed hangs along the waterline.
	float run=smoothstep(.58,.9,n2(vec2(p.x*6.,p.y*.5)))*smoothstep(-.3,.45,at.y);
	c=mix(c,vec3(.10,.045,.02),run*.45);
	float weed=smoothstep(.16,.0,abs(at.y+.36+.09*(n2(vec2(p.x*9.,1.))-.5)))*smoothstep(.25,.7,n2(p*vec2(30.,8.)));
	c=mix(c,vec3(.022,.045,.014),weed*.85);
	float shell=low*smoothstep(.74,.84,n2(p*70.))*smoothstep(.56,.80,n2(p*2.3+4.));
	c=mix(c,vec3(.17,.165,.14),shell*.8);
	c*=1.-.75*line;
	ALBEDO=c;
	NORMAL_MAP=texture(relief,p*vec2(.55,.8)).rgb;
	NORMAL_MAP_DEPTH=.7;
	ROUGHNESS=mix(.22,.6,max(bare,weed));
	SPECULAR=.55;
}
