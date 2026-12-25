shader_type spatial;
#include "res://scripts/rooms/people_noise.gdshaderinc"
#include "res://scripts/rooms/people_real.gdshaderinc"
// Painted by place: p is where this point was on the first body (tools/build_people.py), so it is always sharp. They have no faces.
uniform vec3 tone : source_color = vec3(.80, .60, .49);
uniform vec3 hair : source_color = vec3(.12, .08, .05);
uniform vec3 eye = vec3(.033, 1.574, .122);
uniform float pale = 0.0;
uniform float cut = 0.0;                       // 1: no head. He has another (f041.gd)
uniform float scalp = 1.0;
uniform float bone = 1.0;                     // how deep the shadows of the face are: more where a bad tape would lose them
uniform float brow_line = .058;
// maw.gd: a mouth where there was none. maw 0..1 how far it is open, blood 0..1 what is on the chin
uniform float blood = 0.0;
uniform mat4 to_rest = mat4(1.0);
uniform mat4 from_rest = mat4(1.0);
uniform vec3 lips = vec3(0.0, 1.646, .153);
#include "res://scripts/rooms/maw_shape.gdshaderinc"
varying vec3 from_lips;
varying float pulled;
varying vec3 p;
void vertex() {
	p = vec3(UV, UV2.x);
	from_lips = vec3(9.0);
	pulled = 0.0;
	if ((maw > 0.0 || blood > 0.0) && p.y > 1.20) {
		// Where this point is on the resting head, from the middle of the lips.
		vec3 r = (to_rest * vec4(VERTEX, 1.0)).xyz - lips;
		from_lips = r;
		float w = jaw_weight(r), a = TURN * maw * w;
		VERTEX += mat3(from_rest) * (jaw_turn(r, w, maw) - r);
		vec3 n = mat3(to_rest) * NORMAL;
		NORMAL = normalize(mat3(from_rest) * vec3(n.x, n.y * cos(a) - n.z * sin(a), n.z * cos(a) + n.y * sin(a)));
		pulled = 4.0 * w * (1.0 - w) * maw * smoothstep(.028, .045, abs(r.x));
	}
}
void fragment() {
	if (cut > .5 && p.y > 1.462 && abs(p.x) < .13) discard;
	vec3 q = p - vec3(0.0, eye.y, 0.0); float ax = abs(q.x), front = smoothstep(.035, .075, p.z) * step(1.42, p.y);
	float blotch = n3(p * 55.0) * .5 + n3(p * 140.0) * .3 + n3(p * 14.0) * .4;
	vec2 at = lies(p);
	vec3 c = tone * mix(.92, 1.07, blotch) * blotched(p, at, .85 - .25 * pale);
	vec3 red = c * vec3(1.07, .74, .70);
	
	// What bone does to skin: shadow and thin skin in the sockets, blood in the cheeks, under the nose and where a mouth would be.
	float socket = exp(-pow((ax - .033) / .021, 2.0) - pow((q.y + .001) / .014, 2.0)) * front;
	float flush = exp(-pow((ax - .044) / .020, 2.0) - pow((q.y + .040) / .020, 2.0)) * front;
	float mouth = exp(-pow(ax / .020, 4.0) - pow((q.y + .073) / .0065, 2.0)) * front;
	float below = exp(-pow(ax / .015, 2.0) - pow((q.y + .054) / .006, 2.0)) * front + .6 * exp(-pow(ax / .017, 2.0) - pow((q.y + .086) / .005, 2.0)) * front;
	c *= 1.0 - clamp((.36 * socket + .18 * below) * bone, 0.0, .8);
	c = mix(c, red, clamp(.55 * flush + .30 * socket + .42 * mouth, 0.0, 1.0) * (1.0 - .7 * pale));

	float ear = smoothstep(.074, .084, ax) * step(1.45, p.y);
	c = mix(c, red, (ear * .5 + .16 * n3(p * 9.0) * front) * (1.0 - .6 * pale));
	// hands: knuckles and tips are redder
	float hand = smoothstep(1.02, .92, p.y) * smoothstep(.36, .40, ax);
	c = mix(c, red, hand * (.18 + .30 * n3(p * 70.0)));
	float back = smoothstep(.078, .022, p.z), line = q.y - mix(brow_line - .20 * max(0.0, ax - .040), -.055, back);
	float cap = smoothstep(-.004, .010, line + .004 * n3(p * 300.0)) * step(1.45, p.y) * (1.0 - ear);
	c = mix(c, mix(c, hair * .55, .97), cap * scalp);
	float near = smoothstep(3.2, .5, -VERTEX.z);
	float pore = (1.0 - .5 * front) * (n3(p * 1100.0) * .00010 + n3(p * 420.0) * .00016) * near + n3(p * 90.0) * .00018 * (1.0 - .75 * front);
	float wet = 0.0;
	if ((maw > 0.0 || blood > 0.0) && from_lips.x < 5.0 && from_lips.z > -.15) {
		vec2 m = from_lips.xy;
		float torn = n3(p * 420.0) * .5 + n3(p * 150.0) * .5 - .5;
		if (maw > 0.0) {
			// what is left of a mouth behind the face
			if (abs(m.x) < .036 && m.y > -.030 && m.y < .018 && min(from_lips.z + .008, p.z - .136) < -m.x * m.x * 12.5 + min(0.0, m.y + .01) * (.3 + 22.0 * abs(m.x))) discard;
			float gap = length(m / vec2(slit_wide(maw), slit_high(maw)));
			if (gap < 1.0) discard;
			float edge = length(vec2(max(0.0, abs(m.x) - slit_wide(maw) * .8), m.y)) + torn * .006;
			c = mix(vec3(.24, .055, .045), c, mix(1.0, smoothstep(.004, .015, edge), smoothstep(.02, .2, maw)));
			// the cheeks: thin, reddened, in folds from the corner towards the ear
			float fold = n3(vec3(atan(m.y, abs(m.x) - .020) * 9.0, length(m) * 14.0, 2.0));
			c = mix(c, c * vec3(1.0, .66, .62), pulled * .75);
			c *= 1.0 - .38 * pulled * smoothstep(.50, .72, fold);
			pore += pulled * fold * .0016;
		}
		// Wet where it comes from and runs, brown and dry where it has been wiped.
		float d = length(vec3(m.x * .80, m.y * 1.05 + .008, min(0.0, from_lips.z + .03) * 1.4));
		float run = n3(vec3(p.x * 150.0, p.y * 7.0, 3.0)) * .75 + n3(vec3(p.x * 400.0, p.y * 11.0, 8.0)) * .30;
		float under = smoothstep(.0, -.010, m.y) * smoothstep(.048, .022, abs(m.x)) * smoothstep(-.06, -.02, from_lips.z) * smoothstep(.50, .60, run + .20 * smoothstep(-.11, 0.0, m.y));
		float smear = smoothstep(.060, .018, d + torn * .055);
		float dry = smoothstep(.078, .026, d + torn * .075 + .012 * n3(p * 36.0));
		c = mix(c, c * vec3(.42, .11, .08), dry * blood * .80);
		float b = clamp(max(under, smear) * blood, 0.0, 1.0);
		c = mix(c, mix(vec3(.150, .006, .005), vec3(.050, .003, .003), n3(p * 85.0)), b * .90);
		wet = b * smoothstep(.30, .75, n3(p * 55.0)) * .75;
	}
	NORMAL = raised(VERTEX, NORMAL, pore * .5 * (1.0 - wet));
	NORMAL = woven(NORMAL, VERTEX, at * 21.0, texture(skin_n, at * 21.0).rgb, .85 * (1.0 - wet) * (1.0 - .8 * cap * scalp));
	c = mix(c, vec3(dot(c, vec3(.33))) * vec3(.98, 1.0, .97), pale * .45);
	ALBEDO = c; ROUGHNESS = mix(mix(.50 + .10 * blotch - .10 * front * exp(-pow(ax / .030, 2.0)), .22, wet), .9, cap * scalp); SPECULAR = mix(mix(.42, .55, wet), .08, cap * scalp);
	SSS_STRENGTH = .18; RIM = .05; RIM_TINT = .6;
}
