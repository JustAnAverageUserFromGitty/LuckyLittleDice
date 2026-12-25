shader_type spatial;
render_mode cull_disabled, diffuse_burley;
// A heavy wool blanket on a narrow bed. body: 1 somebody lies under it, 0 it has fallen together. Real fleece and linen (Poly Haven, CC0).
uniform sampler2D tone : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D weave : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform float body = 1.0;
varying vec2 p;
float h(vec2 q) { return fract(sin(dot(q, vec2(12.7, 78.2))) * 43758.5); }
float n(vec2 q) { vec2 i = floor(q), f = fract(q); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
// q: metres from the middle of the bed, z from his feet (-) to his chest (+)
float up(vec2 q) {
	float edge = smoothstep(.40, .50, abs(q.x)), z = q.y, legs = max(exp(-pow((q.x - .10 - .02 * z) / .085, 2.0)), exp(-pow((q.x + .09 + .01 * z) / .085, 2.0))) * .115 * smoothstep(.62, .20, z), trunk = exp(-pow(q.x / .20, 4.0)) * .165 * smoothstep(-.05, .40, z);
	float feet = .075 * exp(-(pow(q.x - .10, 2.0) + pow(z + .56, 2.0)) / .006) + .070 * exp(-(pow(q.x + .10, 2.0) + pow(z + .54, 2.0)) / .006);
	float full = max(legs, trunk) + feet, low = .035 * n(q * 5.0) + .11 * exp(-pow((q.x + .16 + .2 * z) / .16, 2.0)) * smoothstep(-.1, .6, z);
	float fold = pow(1.0 - abs(n(vec2(q.x * 7.0 + z * 2.5, z * 2.2)) * 2.0 - 1.0), 3.0) * .022 + pow(1.0 - abs(n(vec2(q.x * 3.0 - z * 5.0, z * 6.0 + 4.0)) * 2.0 - 1.0), 4.0) * .014;
	return mix(low, full, body) + fold * (1.0 - edge) + .004 * n(q * 26.0) - edge * (.20 + .05 * n(vec2(z * 6.0, 1.0)) + .03 * sin(z * 17.0));
}
void vertex() {
	p = VERTEX.xz; float e = .008; VERTEX.y = up(p); NORMAL = normalize(vec3(up(p - vec2(e, 0)) - up(p + vec2(e, 0)), 2.0 * e, up(p - vec2(0, e)) - up(p + vec2(0, e))));
	VERTEX.x *= 1.0 - .055 * smoothstep(.40, .53, abs(p.x)); TANGENT = vec3(1, 0, 0); BINORMAL = vec3(0, 0, 1);
}
void fragment() {
	vec3 c = texture(tone, p * 1.6).rgb; c = vec3(dot(c, vec3(.33))) * vec3(.27, .085, .062) * .55; float stripe = smoothstep(.055, .050, abs(p.y + .44)) + smoothstep(.020, .016, abs(p.y + .33)); c = mix(c, vec3(.21, .185, .14), min(1.0, stripe) * .85);
	ALBEDO = c; ROUGHNESS = .96; SPECULAR = .1; NORMAL_MAP = texture(weave, p * 3.2).rgb; NORMAL_MAP_DEPTH = 1.6; RIM = .12; RIM_TINT = .7;
	if (!FRONT_FACING) NORMAL = -NORMAL;
}
