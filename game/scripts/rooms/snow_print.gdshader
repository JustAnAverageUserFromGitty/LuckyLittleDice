shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back;
// One mark in the snow: a flat card, and a hole that is not there. The eye looks down into it (ten steps along its line of sight).
// INSTANCE_CUSTOM: what it is, 1 or -1 for the side, how deep (1 = 7 cm), when it was made (0 = before he came).
//   what: 0 a child's boot, 1 a paw, 2 his boot, 3 where a lead dragged, 4 a bare hand, 5 a mitten, 6 where somebody sat down hard
#include "res://scripts/rooms/snow_ground.gdshaderinc"
uniform float now = 0.0;
uniform float keeps = 9.0;          // seconds until his own are snowed over
uniform float filled = 0.0;         // 0..1: hers too
uniform vec2 light = vec2(.5, .3);  // where the light comes from, flat
varying flat vec4 mark;
varying flat vec3 r0; varying flat vec3 r2; varying flat float size;
varying vec3 at;
void vertex() {
	mark = INSTANCE_CUSTOM; at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	size = length(MODEL_MATRIX[0].xyz); r0 = MODEL_MATRIX[0].xyz / size; r2 = MODEL_MATRIX[2].xyz / size;
}
float el(vec2 p, vec2 c, vec2 r) { p = (p - c) / r; return (length(p) - 1.0) * min(r.x, r.y); }
float cap(vec2 p, vec2 a, vec2 b, float r) { vec2 d = b - a; return length(p - a - d * clamp(dot(p - a, d) / dot(d, d), 0.0, 1.0)) - r; }
float un(float a, float b, float k) { float h = clamp(.5 + .5 * (b - a) / k, 0.0, 1.0); return mix(b, a, h) - k * h * (1.0 - h); }
float boot(vec2 p, float l, float w) { return un(un(el(p, vec2(.004, -l * .20), vec2(w * .5, l * .30)), el(p, vec2(0.0, l * .33), vec2(w * .40, l * .17)), .03), cap(p, vec2(0.0, -l * .1), vec2(0.0, l * .3), w * .30), .02); }
float shape(vec2 p, int kind) {
	if (kind == 0) return boot(p, .185, .078);
	if (kind == 2) return boot(p, .305, .112);
	if (kind == 1) { float d = el(p, vec2(0.0, .012), vec2(.020, .016)); d = min(d, el(p, vec2(-.024, -.008), vec2(.009, .012))); d = min(d, el(p, vec2(.024, -.008), vec2(.009, .012))); d = min(d, el(p, vec2(-.010, -.024), vec2(.009, .013))); return min(d, el(p, vec2(.010, -.024), vec2(.009, .013))); }
	if (kind == 3) return abs(p.x + .010 * sin(p.y * 21.0) + .006 * sin(p.y * 53.0)) - .007 + .012 * smoothstep(.36, .47, abs(p.y));
	if (kind == 4) { float d = un(el(p, vec2(0.0, .02), vec2(.030, .034)), cap(p, vec2(-.022, .024), vec2(-.050, -.004), .0085), .012); d = un(d, cap(p, vec2(-.021, -.004), vec2(-.029, -.056), .0072), .008); d = un(d, cap(p, vec2(-.007, -.008), vec2(-.009, -.068), .0074), .008); d = un(d, cap(p, vec2(.008, -.007), vec2(.012, -.063), .0072), .008); return un(d, cap(p, vec2(.022, -.001), vec2(.031, -.045), .0066), .008); }
	if (kind == 5) return un(un(el(p, vec2(0.0, .012), vec2(.037, .046)), el(p, vec2(0.0, -.036), vec2(.034, .036)), .02), cap(p, vec2(-.026, .020), vec2(-.054, -.012), .0145), .016);
	float d = un(el(p, vec2(0.0, .10), vec2(.17, .13)), el(p, vec2(-.09, -.12), vec2(.055, .10)), .05); return un(d, el(p, vec2(.10, -.10), vec2(.055, .09)), .05);
}
float hole(vec2 p, int kind, vec2 w) {
	float ragged = (n2(w * 95.0) - .5) * .007 + (n2(w * 260.0) - .5) * .004;
	float d = shape(p, kind) + ragged * (kind == 1 || kind == 4 ? .45 : 1.0);
	float soft = kind == 6 ? .035 : (kind == 1 || kind == 4 ? .005 : .009);
	float in_ = smoothstep(soft, -soft, d);
	if (kind == 0) in_ *= 1.0 - .16 * smoothstep(.2, .8, abs(fract(p.y / .021 + abs(p.x) * 9.0) * 2.0 - 1.0));
	if (kind == 2) in_ *= 1.0 - .18 * step(.45, abs(fract(p.y / .034) * 2.0 - 1.0)) * smoothstep(.012, .018, abs(p.x));
	return in_ - (.03 + .11 * n2(w * 31.0)) * exp(-pow((d - soft * 1.7) / (soft * 1.1), 2.0));      // and the edge it pushed up
}
void fragment() {
	int kind = int(mark.x + .5); float far = length(CAMERA_POSITION_WORLD - at);
	float age = mark.w > 0.0 ? smoothstep(keeps * .35, keeps, now - mark.w) : filled;
	float deep = .070 * mark.z * (1.0 - age);
	vec2 p = (UV - .5) * size; p.x *= mark.y;
	vec3 v = normalize(CAMERA_POSITION_WORLD - at);
	vec3 l = vec3(dot(v, r0) * mark.y, v.y, dot(v, r2));
	vec2 slide = -l.xz / max(l.y, .16) * deep;
	vec2 q = p; float down = 0.0;
	if (far < 14.0) {
		float before = 0.0, prev = 0.0;
		for (int i = 1; i <= 10; i++) {
			float s = float(i) / 10.0; vec2 c = p + slide * s; float h = hole(c, kind, at.xz + slide * s);
			if (h < s) { float a = h - s, b = prev - before; float k = b / max(b - a, .0001); down = mix(before, s, clamp(k, 0.0, 1.0)); break; }
			before = s; prev = h; down = s;
		}
		q = p + slide * down;
	}
	vec2 w = at.xz + (q - p) * vec2(mark.y, 1.0);
	float e = .0035; float h = hole(q, kind, w), hx = hole(q + vec2(e, 0.0), kind, w), hz = hole(q + vec2(0.0, e), kind, w);
	vec2 slope = vec2(hx - h, hz - h) / e * deep; slope.x *= mark.y;
	vec2 world = r0.xz * slope.x + r2.xz * slope.y;
	vec3 b = snow_bump(w, far);
	vec3 n = normalize(vec3(world.x + b.x * .6, 1.0, world.y + b.y * .6));
	vec2 sun = vec2(dot(light, r0.xz) * mark.y, dot(light, r2.xz));
	float dark = smoothstep(.10, .85, h - hole(q + sun * .035, kind, w));
	vec3 c = snow_tone(w) * mix(1.0, .50, clamp(h, 0.0, 1.0) * (1.0 - .35 * age)) * (1.0 - .35 * dark);
	ALBEDO = mix(c, c * vec3(.80, .90, 1.10), clamp(h, 0.0, 1.0) * .7); ROUGHNESS = .8; SPECULAR = .3;
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	vec2 edge = smoothstep(vec2(.5), vec2(.44), abs(UV - .5));
	ALPHA = smoothstep(.02, .16, abs(h)) * (1.0 - smoothstep(.75, 1.0, age)) * edge.x * edge.y * smoothstep(46.0, 30.0, far);
}
