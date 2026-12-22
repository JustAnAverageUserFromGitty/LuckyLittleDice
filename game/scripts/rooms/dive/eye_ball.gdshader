shader_type spatial;
uniform vec2 look = vec2(0.);      // where the pupil points: metres along Z and Y
uniform float pupil = 1.;
varying vec3 q;
void vertex(){ q = VERTEX; }
float h(vec2 p){ uvec2 v = uvec2(ivec2(p)+ivec2(4096)); uint n = v.x*1597334673u ^ v.y*3812015801u; n = (n^(n>>15u))*2246822519u; return float(n>>8u)/16777216.; }
float n(vec2 p){ vec2 i = floor(p), f = smoothstep(vec2(0.), vec2(1.), fract(p)); return mix(mix(h(i), h(i+vec2(1.,0.)), f.x), mix(h(i+vec2(0.,1.)), h(i+1.), f.x), f.y); }
void fragment(){
	vec3 d = normalize(q);
	vec2 p = vec2(d.z, d.y)*4.-look*1.25;
	float r = length(p), a = atan(p.y, p.x);
	// Iris: fibres running out from the pupil, dark crypts, a ragged pale collar, a black rim.
	float u = clamp((r-pupil)/(2.35-pupil), 0., 1.);
	float fib = n(vec2(a*34., r*1.1))*.55+n(vec2(a*90., r*2.6+7.))*.45;
	float crypt = smoothstep(.62, .85, n(vec2(a*11.+3., r*2.4)));
	vec3 c = mix(vec3(.42, .30, .055), vec3(.10, .13, .045), smoothstep(.15, .95, u+.25*(fib-.5)));
	c *= .45+1.1*fib;
	c = mix(c, vec3(.62, .5, .2)*(.5+fib), (1.-smoothstep(.04, .2, abs(u-.17+.1*(n(vec2(a*16., 1.))-.5))))*.6);
	c *= 1.-.65*crypt*(1.-u*.4);
	c *= 1.-.92*smoothstep(.82, 1., u);
	// The white: old ivory, stained, with thick branching veins.
	float beyond = smoothstep(2.28, 2.42, r);
	vec2 vq = vec2(a*7.+.9*n(vec2(a*9., r*2.)), r*.7);
	float vein = (1.-smoothstep(0., .07, abs(n(vq*vec2(1.6, 1.))-.5)))*smoothstep(2.4, 3.3, r);
	vec3 white = mix(vec3(.40, .37, .29), vec3(.22, .13, .09), n(p*1.3)*.7);
	white = mix(white, vec3(.23, .015, .012), vein*.8);
	c = mix(c, white, beyond);
	float hole = 1.-smoothstep(pupil-.045, pupil+.03, r+.03*(n(vec2(a*14., 4.))-.5));
	// A living eye, but an old one: milky film, fine scratches, grit caught round the rim.
	float film = smoothstep(.45, .8, n(p*.9+3.)*.6+n(p*3.1)*.4);
	float scratch = 1.-smoothstep(0., .02, abs(n(vec2(p.x*.7+p.y*2.6, p.y*.5-p.x*.2)+12.)-.5));
	float dirt = smoothstep(2.2, 3.5, r)*smoothstep(.42, .7, n(p*5.)*.6+n(p*13.)*.4);
	c = mix(c, vec3(.05, .055, .03), dirt*.85);
	c = mix(c, vec3(0.), hole);
	ALBEDO = mix(c, vec3(.16, .18, .17), film*.16+scratch*.10);
	ROUGHNESS = mix(.12, .05, hole)+film*.22+scratch*.25+dirt*.5;
	SPECULAR = .6;
}
void light(){
	float nl = clamp(dot(NORMAL, LIGHT), 0., 1.);
	vec3 l = LIGHT_COLOR*ATTENUATION/PI;
	float m = max(l.r, max(l.g, l.b));
	l *= .9/(.9+m);
	DIFFUSE_LIGHT += l*nl;
	SPECULAR_LIGHT += l*pow(clamp(dot(NORMAL, normalize(LIGHT+VIEW)), 0., 1.), 900.)*5.;
}
