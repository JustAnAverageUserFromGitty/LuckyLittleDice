shader_type spatial;
render_mode cull_disabled;
#include "res://scripts/rooms/dive/crust.gdshaderinc"
// The hide and lids around the great eye. The mesh is only a grid; the shape is made here so
// the lids can slide over the ball. UV.x runs round the opening, UV.y from lid edge to back.
uniform float open = 0.;
uniform sampler2D relief : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D grain : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
varying float near;
varying vec2 at;
varying vec3 whole;
varying float upward;
float h(vec2 p){ uvec2 v = uvec2(ivec2(p)+ivec2(4096)); uint n = v.x*1597334673u ^ v.y*3812015801u; n = (n^(n>>15u))*2246822519u; return float(n>>8u)/16777216.; }
float n(vec2 p){ vec2 i = floor(p), f = smoothstep(vec2(0.), vec2(1.), fract(p)); return mix(mix(h(i), h(i+vec2(1.,0.)), f.x), mix(h(i+vec2(0.,1.)), h(i+1.), f.x), f.y); }
vec3 place(vec2 uv){
	float a = uv.x*TAU, k = uv.y;
	vec2 c = vec2(cos(a), sin(a));
	// Lid edge: an almond 7 m wide; the upper lid does most of the travelling.
	float gap = mix(.03, 1., open);
	float s = abs(c.y);
	float edge = c.y > 0. ? 2.35*gap*s-.9*(1.-gap)*s : -1.75*mix(.52, 1., open)*s;
	vec2 rim = vec2(c.x*3.45, edge);
	// Outward across the flank of the body, then round behind it.
	float g = clamp(k/.84, 0., 1.);
	vec2 far = c*vec2(19., 15.5);
	vec2 p = mix(rim, far, sin(pow(g, 1.5)*1.5708));
	p *= 1.-smoothstep(.84, 1., k);
	float e2 = clamp(dot(p/vec2(19.2, 15.7), p/vec2(19.2, 15.7)), 0., 1.);
	float front = 12.-16.6*sqrt(1.-e2);
	float eyeball = -sqrt(max(1., 16.9-dot(rim, rim)));
	float x = mix(eyeball-.08, front, smoothstep(0., .24, k));
	x = mix(x, 34., smoothstep(.84, 1., k));
	// Rolled lid margin, then heavy folds that bunch up as the lid draws back.
	x -= .42*exp(-pow((k-.045)/.032, 2.));
	float fold = sin(k*95.+6.5*n(vec2(c.x*2.6+9., c.y*2.6+k*13.))+1.5*sin(a*2.))*(.35+1.1*n(vec2(c.x*5.+40., c.y*5.+k*22.)));
	x -= fold*.16*smoothstep(.05, .10, k)*(1.-smoothstep(.22, .5, k))*(.5+.7*open);
	x -= (n(p*.55+20.)-.5)*.7*smoothstep(.12, .4, k)*(1.-smoothstep(.8, .9, k));
	// Lumps, sunken places and torn ridges: nothing this old is a clean curve.
	vec3 l = vec3(x, p.y, p.x);
	x -= ((cf(l*.42+9.)-.5)*1.9+(cf(l*1.5)-.5)*.55)*smoothstep(.10, .34, k)*(1.-smoothstep(.86, .95, k));
	return vec3(x, p.y, p.x);
}
void vertex(){
	vec2 uv = UV;
	vec3 p = place(uv);
	float e = .004;
	vec3 dx = place(vec2(uv.x+e, uv.y))-place(vec2(uv.x-e, uv.y));
	vec3 dy = place(vec2(uv.x, min(uv.y+e, 1.)))-place(vec2(uv.x, max(uv.y-e, 0.)));
	vec3 m = cross(dy, dx);
	m = length(m) > .0000001 ? normalize(m) : vec3(1., 0., 0.);
	if(dot(m, p-vec3(13., 0., 0.)) < 0.) m = -m;
	VERTEX = p;
	NORMAL = m;
	near = uv.y;
	at = p.zy;
	whole = p;
	upward = normalize((MODEL_MATRIX*vec4(m, 0.)).xyz).y;
}
void fragment(){
	float g = texture(grain, at*.16).g/.16, f = texture(grain, at*.55+.3).g/.16;
	vec3 c = mix(vec3(.030, .036, .040), vec3(.105, .10, .092), smoothstep(.6, 1.4, g*.6+f*.4));
	c = mix(c, vec3(.16, .075, .065)*(.6+.5*f), exp(-near*near*700.));   // raw wet lid edge
	float scar = 1.-smoothstep(0., .035, abs(n(at*.22+30.)-.5));
	c = mix(c, vec3(.17, .17, .155), scar*.12);
	float rough = mix(.28, .6, smoothstep(0., .12, near));
	// The wet lid margin stays bare skin; everything past it belongs to the sea floor.
	float old = smoothstep(.05, .17, near+.05*(f-1.));
	float height = crust(whole, clamp(upward, 0., 1.), .5, vec4(1., .85, 1., 1.)*old, c, rough);
	ALBEDO = c;
	ROUGHNESS = rough;
	vec3 r = texture(relief, at*.16).rgb+texture(relief, at*.6).rgb-1.;
	NORMAL = normalize(NORMAL+(VIEW_MATRIX*vec4(0., r.y, r.x, 0.)).xyz*.7);
	NORMAL = crust_bump(NORMAL, VERTEX, height*old, .75);
}
void light(){
	float nl = clamp(dot(NORMAL, LIGHT), 0., 1.);
	vec3 l = LIGHT_COLOR*ATTENUATION/PI;
	float m = max(l.r, max(l.g, l.b));
	l *= 1.2/(1.2+m);
	DIFFUSE_LIGHT += l*nl;
	SPECULAR_LIGHT += l*pow(clamp(dot(NORMAL, normalize(LIGHT+VIEW)), 0., 1.), 40.)*.14;
}
