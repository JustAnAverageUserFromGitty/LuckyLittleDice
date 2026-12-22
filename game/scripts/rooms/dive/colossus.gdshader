shader_type spatial;
#include "res://scripts/rooms/dive/crust.gdshaderinc"
// Stone and concrete at enormous size. Detail is laid down at several real sizes at once
// (hand-sized pitting, metre-sized stains, 40 m patches) so the eye can measure it.
// Vertex colour red, where a model has it, marks crevices.
uniform sampler2D grain : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D relief : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float size = 1.;           // model units to metres
uniform vec3 base = vec3(.2, .22, .21);
uniform float crevices = 1.;
uniform float rust = 0.;
uniform float unit = 1.6;         // metres across one barnacle cell: bigger things are watched from further away
uniform vec4 crusted = vec4(1., .45, .9, .9);   // algae, rust, stone scale, barnacles
varying vec3 p;
varying vec3 n;
varying vec3 wn;

void vertex(){
	p = VERTEX*size;
	n = NORMAL;
	wn = normalize((MODEL_MATRIX*vec4(NORMAL, 0.)).xyz);
}
vec3 tri(sampler2D t, vec3 q, vec3 w){
	return texture(t, q.zy).rgb*w.x+texture(t, q.xz).rgb*w.y+texture(t, q.xy).rgb*w.z;
}
void fragment(){
	vec3 w = pow(abs(normalize(n)), vec3(4.)); w /= w.x+w.y+w.z;
	vec3 huge = tri(grain, p*.013+.3, w), big = tri(grain, p*.071, w), fine = tri(grain, p*.37+.7, w);
	float h = dot(huge, vec3(.4)), b = dot(big, vec3(.4)), f = dot(fine, vec3(.4));
	float mean = .16;
	float tone = clamp(.35+.5*h/mean*.6+.3*b/mean*.6+.15*f/mean, .35, 1.7);
	vec3 c = base*tone;
	// Long dark runs where silt and water have crept down for centuries.
	float run = texture(grain, vec2((p.x+p.z*.7)*.05, p.y*.006)).g/mean;
	c *= mix(1., .5, smoothstep(.75, 1.5, run)*(1.-.8*abs(normalize(n).y)));
	// Pale crust and settled silt on everything that faces up, green-black growth in patches.
	float up = smoothstep(.15, .85, wn.y);
	c = mix(c, base*1.9+.03, up*smoothstep(.6, 1.25, b/mean+.3*f/mean)*.65);
	c = mix(c, vec3(.018, .032, .026), smoothstep(1., 1.6, h/mean*.7+b/mean*.5)*(1.-.6*up)*.75);
	c = mix(c, vec3(.16, .045, .018)*(.4+f/mean*.6), rust*smoothstep(.75, 1.2, b/mean*.6+run*.5));
	float pit = COLOR.r;
	float low = crevices*smoothstep(.52, .78, pit), high = crevices*(1.-smoothstep(.24, .46, pit));
	c *= mix(1., .3, low);
	c = mix(c, c*1.5+.015, high);
	float rough = .93;
	// Wear at two sizes: the small one close up, the same again eight times larger from far off.
	// Each is worked out only where it can be seen.
	float away = length(VERTEX), small = 1.-smoothstep(unit*45., unit*65., away), height = 0.;
	vec3 bare = c;
	if(small > 0.) height = crust(p, clamp(wn.y, 0., 1.), unit, crusted, c, rough)*small;
	c = mix(bare, c, small);
	if(away > unit*20.){
		vec3 far = c;
		float big = smoothstep(unit*20., unit*50., away);
		height += crust(p+91., clamp(wn.y, 0., 1.), unit*8., vec4(.8, .6, .6, 0.)*crusted, far, rough)*.6*big;
		c = mix(c, far, .7*big);
	}
	ALBEDO = c;
	ROUGHNESS = rough;
	SPECULAR = .25;
	AO = 1.-.6*low;
	AO_LIGHT_AFFECT = .5;
	vec3 r = (tri(relief, p*.071, w)-.5)*1.3+(tri(relief, p*.37, w)-.5);
	NORMAL = normalize(NORMAL+(VIEW_MATRIX*vec4(r.x, 0., r.y, 0.)).xyz*.45);
	NORMAL = crust_bump(NORMAL, VERTEX, height, 1.);
}
