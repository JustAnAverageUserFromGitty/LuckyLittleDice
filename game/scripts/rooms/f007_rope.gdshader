shader_type spatial;
#include "res://scripts/rooms/people_noise.gdshaderinc"
// Wet washing that has been turned: a towel, June's jersey in his hand, and at the end all of it knotted into one line (F007).
// The mesh is a round bar: UV.x round it, UV.y along it. It is put between a and b in the world.
uniform sampler2D nor : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 a = vec3(0.0);
uniform vec3 b = vec3(0.0, -1.0, 0.0);
uniform float thick = .03;
uniform float loose = 0.0;            // 1: only gathered in a fist, and it falls open below it
uniform float turned = 12.0;          // radians from one end to the other
uniform float slack = 0.0;            // metres it lies to the side of the straight line
uniform float sag = 0.0;
uniform float ground = -99.0;
uniform float pieces = 1.0;           // how many things are knotted together
uniform float stripe = 0.0;
uniform vec3 tone : source_color = vec3(.6, .1, .1);
uniform vec3 second : source_color = vec3(.85, .84, .8);
varying vec2 at;
vec3 mid(float v) {
	vec3 d = normalize(b - a), s = normalize(cross(d, vec3(0.0, 1.0, .001))); float env = smoothstep(0.0, .06, v) * smoothstep(1.0, .94, v);
	vec3 p = mix(a, b, v) + s * slack * env * (sin(v * 17.0) + .5 * sin(v * 41.0 + 1.0)); p.y -= sag * 4.0 * v * (1.0 - v); p.y = max(p.y, ground); return p; }
vec3 place(float u, float v) {
	vec3 c = mid(v), d = normalize(mid(v + .004) - mid(v - .004)); vec3 s = normalize(cross(d, vec3(.013, .9, .41))), t = cross(d, s);
	float x = u * 6.28318 + turned * v; float open = loose * smoothstep(.02, .75, v); float r = thick * (1.0 + 2.3 * open);
	float f = v * pieces, k = pieces > 1.5 ? min(fract(f), 1.0 - fract(f)) / pieces * length(b - a) : 1.0; r *= 1.0 + 1.0 * exp(-k * k * 420.0) + .12 * sin(f * 2.4 + floor(f) * 3.0);
	r *= 1.0 + (.20 + .22 * open) * sin(x * 3.0 + sin(v * 9.0) * open) + .09 * sin(x * 7.0 + 1.0 + v * 5.0 * open) + .05 * sin(x * 13.0);
	r *= mix(.55, 1.0, smoothstep(1.0, .975, v)) * mix(.7, 1.0, smoothstep(.0, .02, v));
	return c + (s * cos(u * 6.28318) + t * sin(u * 6.28318)) * r; }
void vertex() {
	float u = UV.x, v = UV.y; vec3 o = place(u, v), x = place(u + .01, v) - o, y = place(u, v + .0025) - o; at = vec2(u, v);
	vec3 n = normalize(cross(x, y)); mat3 back = mat3(inverse(MODEL_MATRIX)); VERTEX = (inverse(MODEL_MATRIX) * vec4(o, 1.0)).xyz; NORMAL = normalize(back * n); TANGENT = normalize(back * x); BINORMAL = normalize(back * y);
	UV = vec2(u * thick * 17.0, v * length(b - a) * 2.7);
}
void fragment() {
	vec3 c = tone; if (pieces > 1.5) { float k = h3(vec3(floor(min(at.y, .9999) * pieces), 3.0, 1.0)); c = k < .22 ? tone : (k < .5 ? second : (k < .72 ? vec3(.16, .22, .34) : (k < .88 ? vec3(.42, .45, .40) : vec3(.50, .36, .20)))); }
	if (stripe > .5) c = mix(c, second, step(.40, at.y) * step(at.y, .47) + step(.54, at.y) * step(at.y, .61));
	c *= .75 + .4 * n3(vec3(at.x * 6.0, at.y * 40.0, 2.0)); NORMAL_MAP = texture(nor, UV).xyz; NORMAL_MAP_DEPTH = 1.1; ALBEDO = c; ROUGHNESS = .5; SPECULAR = .35;
}
