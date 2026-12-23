uniform sampler2D snow_near : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D snow_near_n : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D snow_far : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D snow_far_n : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
float h12(vec2 p) { vec3 q = fract(vec3(p.xyx) * .1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h12(i), h12(i + vec2(1, 0)), f.x), mix(h12(i + vec2(0, 1)), h12(i + vec2(1, 1)), f.x), f.y); }
vec3 snow_tone(vec2 p) {
	vec3 a = texture(snow_near, p * .52).rgb, b = texture(snow_far, p * .061 + .37).rgb;
	float l = dot(a, vec3(.34)) * .62 + dot(b, vec3(.34)) * .38;
	return vec3(.80, .85, .92) * mix(.72, 1.06, smoothstep(.45, 1.0, l)) * mix(.93, 1.0, n2(p * .7));
}
// Slope in x and z.
vec3 snow_bump(vec2 p, float far) {
	vec2 a = texture(snow_near_n, p * .52).rg * 2.0 - 1.0, b = texture(snow_far_n, p * .061 + .37).rg * 2.0 - 1.0;
	return vec3(a.x, -a.y, 0.0) * .55 * exp(-far * .05) + vec3(b.x, -b.y, 0.0) * .85;
}
// Here and there a flake lies like a small mirror.
void grain(vec2 p, float far, float on, inout vec3 n, inout float rough, inout float spec) {
	if (far > 9.0) return;
	vec2 c = floor(p * 210.0); float k = h12(c);
	float s = step(.9925, k) * on * smoothstep(9.0, 4.0, far);
	n = normalize(n + s * .9 * vec3(h12(c + 3.1) - .5, 0.0, h12(c + 7.7) - .5)); rough = mix(rough, .16, s); spec = mix(spec, 1.0, s);
}
