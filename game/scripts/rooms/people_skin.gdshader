shader_type spatial;
#include "res://scripts/rooms/people_noise.gdshaderinc"
// Painted by place: p is where this point was on the first body (tools/build_people.py), so it is always sharp. They have no faces.
uniform vec3 tone : source_color = vec3(.80, .60, .49);
uniform vec3 hair : source_color = vec3(.12, .08, .05);
uniform vec3 eye = vec3(.033, 1.574, .122);
uniform float pale = 0.0;
uniform float scalp = 1.0;
uniform float brow_line = .058;
varying vec3 p;
void vertex() { p = vec3(UV, UV2.x); }
void fragment() {
	vec3 q = p - vec3(0.0, eye.y, 0.0); float ax = abs(q.x), front = smoothstep(.035, .075, p.z) * step(1.42, p.y);
	float blotch = n3(p * 55.0) * .5 + n3(p * 140.0) * .3 + n3(p * 14.0) * .4;
	vec3 c = tone * mix(.90, 1.09, blotch);
	vec3 red = c * vec3(1.07, .74, .70);
	
	float ear = smoothstep(.074, .084, ax) * step(1.45, p.y);
	c = mix(c, red, (ear * .5 + .16 * n3(p * 9.0) * front) * (1.0 - .6 * pale));
	// hands: knuckles and tips are redder
	float hand = smoothstep(1.02, .92, p.y) * smoothstep(.36, .40, ax);
	c = mix(c, red, hand * (.18 + .30 * n3(p * 70.0)));
	float back = smoothstep(.078, .022, p.z), line = q.y - mix(brow_line - .20 * max(0.0, ax - .040), -.055, back);
	float cap = smoothstep(-.004, .010, line + .004 * n3(p * 300.0)) * step(1.45, p.y) * (1.0 - ear);
	c = mix(c, mix(c, hair * 1.1, .97), cap * scalp);
	float near = smoothstep(3.2, .5, -VERTEX.z);
	float pore = (1.0 - .5 * front) * (n3(p * 1100.0) * .00010 + n3(p * 420.0) * .00016) * near + n3(p * 90.0) * .00018 * (1.0 - .75 * front);
	NORMAL = raised(VERTEX, NORMAL, pore);
	c = mix(c, vec3(dot(c, vec3(.33))) * vec3(.98, 1.0, .97), pale * .45);
	ALBEDO = c; ROUGHNESS = .52 + .08 * blotch - .04; SPECULAR = .42;
	SSS_STRENGTH = .18; RIM = .05; RIM_TINT = .6;
}
