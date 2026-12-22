shader_type spatial;
render_mode cull_disabled;
#include "res://scripts/rooms/people_noise.gdshaderinc"
#include "res://scripts/rooms/maw_shape.gdshaderinc"
// The lips, thick and cracked, and behind them the inside of the cheeks down to the throat. UV: once round, and from the skin inwards.
varying vec3 q;
varying float deep;
varying float round_;
vec3 place(float a, float s) {
	float c = cos(a), up = sin(a), on = smoothstep(0.0, .30, maw);
	float fat = mix(.0017, .0034, smoothstep(.1, -.7, up)) * mix(.35, 1.0, abs(up)) * on * (1.0 + .20 * sin(a * 3.0 + .7) + .13 * sin(a * 7.0 + 2.0));
	float t = clamp((s - .35) / .65, 0.0, 1.0), turn = min(s / .35, 1.0) * 4.71;
	float out_ = fat * (1.0 + cos(turn)), fwd = fat * sin(turn) * .9 - .0010;
	out_ = mix(out_, .017, smoothstep(0.0, .22, t));
	vec2 m = vec2((slit_wide(maw) + out_) * c, (slit_high(maw) + out_) * up);
	m = mix(m, vec2(.017 * c, .013 * up - .012), smoothstep(.35, 1.0, t));
	m = mix(m, vec2(0.0, -.012), smoothstep(.90, 1.0, t));
	vec3 r = vec3(m, face_at(m.x, m.y) + fwd - .080 * t);
	float w = mix(jaw_weight(vec3(m, 0.0)), smoothstep(.75, -.75, up), smoothstep(.0, .25, t));
	return jaw_turn(r, w, maw);
}
void vertex() {
	float a = UV.x * TAU, s = UV.y;
	VERTEX = place(a, s);
	vec3 da = place(a + .02, s) - VERTEX, ds = place(a, s + .008) - VERTEX;
	NORMAL = -normalize(cross(da, ds) + 1e-9);
	q = vec3(cos(a), sin(a), s * 3.0);
	deep = s;
	round_ = a;
}
void fragment() {
	float crack = n3(vec3(round_ * 21.0 + 2.5 * n3(q * 4.0), deep * 9.0, 1.0)) * .7 + n3(vec3(round_ * 47.0, deep * 16.0, 6.0)) * .3, blot = n3(q * 5.0), fine = n3(q * 34.0);
	vec3 lip = mix(vec3(.40, .185, .145), vec3(.19, .035, .030), smoothstep(.30, .62, blot + deep * .9));
	lip = mix(lip, vec3(.055, .006, .006), smoothstep(.58, .76, crack) * .8);
	vec3 raw = mix(vec3(.24, .020, .018), vec3(.12, .010, .012), n3(q * 11.0));
	// veins, and the paler ridges of the cheek
	raw = mix(raw, vec3(.34, .075, .065), smoothstep(.52, .70, n3(vec3(round_ * 7.0, deep * 14.0, 4.0))) * .55);
	vec3 c = mix(lip, raw, smoothstep(.12, .30, deep));
	c *= mix(1.0, .015, smoothstep(.42, .86, deep));
	float wet = smoothstep(.10, .26, deep) * (.55 + .45 * fine);
	NORMAL = raised(VERTEX, dot(NORMAL, VIEW) < 0.0 ? -NORMAL : NORMAL, (crack * .00030 + fine * .0004) * (1.0 - .5 * smoothstep(.3, .8, deep)));
	ALBEDO = c; ROUGHNESS = mix(.60, .24, wet); SPECULAR = mix(.35, .5, wet) * (1.0 - smoothstep(.5, .85, deep));
}
