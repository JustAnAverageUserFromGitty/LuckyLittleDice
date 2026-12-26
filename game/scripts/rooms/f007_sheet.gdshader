shader_type spatial;
render_mode cull_disabled;
#include "res://scripts/rooms/people_noise.gdshaderinc"
// Something on a washing line (F007). wring 0: it hangs from its pegs and breathes a little. wring 1: something has taken it and turned it, and it is a rope.
// The mesh is a plane, x along the line, y from 0 down.
uniform sampler2D nor : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
instance uniform vec4 tone = vec4(.8, .8, .78, 0.0);       // a: 1 striped, 2 checked
instance uniform vec4 how = vec4(0.0);                     // wring, turned (radians), pushed aside (metres), its own number
instance uniform vec2 size = vec2(1.6, 1.75);
varying vec2 at;
varying float tight;
vec3 place(vec2 p, vec2 full, vec4 q) {
	float v = clamp(-p.y / full.y, 0.0, 1.0), u = p.x / full.x; float id = q.w;
	float k = q.x * smoothstep(.0, .24, v);
	// it hangs in folds that begin at the pegs
	float pin = abs(fract((u + .5) * 3.0) - .5) * 2.0;
	vec3 hangs = vec3(p.x, p.y - .035 * (1.0 - v) * (1.0 - pin * pin), .030 * v * sin(p.x * 11.0 + id) + .016 * sin(p.x * 23.0 + id * 3.0 + v * 2.0) * (.3 + v) + .020 * v * v * sin(TIME * .9 + id * 2.0 + p.x * 1.3));
	hangs.z += q.z * v * v * (.75 + .25 * sin(p.x * 4.0 + TIME * 7.0)); hangs.y += abs(q.z) * v * v * .35;
	float a = (u + .5) * 12.566 + q.y * v; float r = .026 + .034 * (u + .5) + .006 * sin(a * 3.0);
	vec3 rope = vec3(cos(a) * r + .05 * v * v * sin(TIME * 5.0 + id) * q.x, p.y * (1.0 - .16 * q.x), sin(a) * r + .05 * v * v * cos(TIME * 4.3 + id) * q.x);
	return mix(hangs, rope, k);
}
void vertex() {
	vec2 p = VERTEX.xy * size; at = p; tight = how.x * smoothstep(.0, .24, -VERTEX.y);
	vec3 o = place(p, size, how), x = place(p + vec2(.012, 0.0), size, how) - o, y = place(p + vec2(0.0, .012), size, how) - o;
	NORMAL = normalize(cross(x, y)); TANGENT = normalize(x); BINORMAL = normalize(y); VERTEX = o; UV = p / .367;
}
void fragment() {
	vec3 c = tone.rgb;
	if (tone.a > 1.5) c *= 1.0 - .28 * (step(.5, fract(at.x / .11)) + step(.5, fract(at.y / .11)));
	else if (tone.a > .5) c = mix(c, vec3(.20, .27, .40), step(.80, fract(at.x / .14)) * .8);
	float hem = step(size.y - .035, -at.y) + step(-at.y, .025); c *= 1.0 - .10 * hem; float big = n3(vec3(at * 3.0, how.w)); c *= .88 + .18 * big;
	c *= 1.0 - .42 * tight;                                // wet through
	NORMAL_MAP = texture(nor, UV).xyz; NORMAL_MAP_DEPTH = .8; ALBEDO = c; ROUGHNESS = mix(.92, .42, tight); SPECULAR = .3; BACKLIGHT = c * .42 * (1.0 - .8 * tight);
}
