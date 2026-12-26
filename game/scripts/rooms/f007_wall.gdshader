shader_type spatial;
#include "res://scripts/rooms/people_noise.gdshaderinc"
// Tiles, painted plaster and the floor of the laundry cellar (F007): photographs from Poly Haven, laid on by where they are in the room,
// in a paint of our own, and wet where water has stood.
uniform sampler2D pic : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nor : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 tone : source_color = vec3(1.0);
uniform float grey = 0.0;            // how much of the photograph's own colour is taken out first
uniform float size = 1.27;           // metres of one picture
uniform float wet = 0.0;             // puddles
uniform float low_dirt = .4;
uniform float bump = 1.0;
uniform float lift = 1.0;             // a picture that was taken too dark
uniform float rough_by = 1.0;
varying vec3 w;
varying vec3 g;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; g = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); }
void fragment() {
	vec3 a = abs(g); vec2 q; vec3 tx, ty;
	if (a.y > max(a.x, a.z)) { q = w.xz; tx = vec3(1.0, 0.0, 0.0); ty = vec3(0.0, 0.0, 1.0); }
	else if (a.x > a.z) { q = vec2(w.z, -w.y); tx = vec3(0.0, 0.0, 1.0); ty = vec3(0.0, -1.0, 0.0); }
	else { q = vec2(w.x, -w.y); tx = vec3(1.0, 0.0, 0.0); ty = vec3(0.0, -1.0, 0.0); }
	q /= size; vec3 c = texture(pic, q).rgb; float l = dot(c, vec3(.3, .59, .11)); c = mix(c, vec3(l * 1.15), grey) * tone * lift;
	vec3 n = texture(nor, q).xyz * 2.0 - 1.0; n.xy *= bump; float r = texture(rgh, q).r * rough_by;
	float big = n3(w * .8), mid = n3(w * 3.1);
	c *= .82 + .30 * big;
	c *= 1.0 - low_dirt * .6 * smoothstep(.9, .0, w.y) * step(a.y, .5) * (.3 + .7 * mid);
	// water runs down from the pipes and leaves lime
	float run = a.y < .5 ? smoothstep(.60, .82, n3(vec3((abs(g.x) > .5 ? w.z : w.x) * 5.0, w.y * .35, 4.0))) : 0.0; c = mix(c, c * vec3(.80, .70, .52), run * low_dirt);
	float stands = big * .62 + mid * .38; float pool = wet * smoothstep(.50, .56, stands), damp = wet * smoothstep(.34, .55, stands);
	c *= 1.0 - .45 * damp; r = mix(r, r * .55, damp); r = mix(r, .05, pool); n.xy *= 1.0 - .93 * pool;
	vec3 wn = normalize(g * max(n.z, .05) + tx * n.x - ty * n.y);
	NORMAL = normalize((VIEW_MATRIX * vec4(wn, 0.0)).xyz); ALBEDO = c; ROUGHNESS = clamp(r, .04, 1.0); SPECULAR = .5;
}
