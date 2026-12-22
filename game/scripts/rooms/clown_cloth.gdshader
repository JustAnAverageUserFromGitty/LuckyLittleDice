shader_type spatial;
render_mode cull_disabled;
#include "res://scripts/rooms/clown_blood.gdshaderinc"
// Old satin: two colours, soft folds, a sheen that moves.
uniform vec3 left_tone : source_color = vec3(0.36, 0.20, 0.27);
uniform vec3 right_tone : source_color = vec3(0.47, 0.40, 0.25);
uniform float halves = 1.0;
// Blood gathers between these two heights: dry at the first, soaked at the second.
uniform float dry_at = -9.0;
uniform float soaked_at = -10.0;
varying vec3 p;
float hash(vec2 q) { return fract(sin(dot(q, vec2(12.9, 78.2))) * 43758.5); }
float noise(vec2 q) {
	vec2 i = floor(q), f = fract(q); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
float fold(vec3 q) {
	float a = atan(q.x, -q.z);
	return noise(vec2(a * 5.0 + noise(q.xy * 9.0), q.y * 3.0)) * 0.7 + noise(vec2(a * 13.0, q.y * 8.0 + a * 2.0)) * 0.3;
}
void vertex() { p = VERTEX; }
void fragment() {
	float h = fold(p);
	vec3 bend = vec3(fold(p + vec3(0.012, 0, 0)) - h, fold(p + vec3(0, 0.012, 0)) - h, 0.0);
	NORMAL = normalize(NORMAL - bend * 1.5);
	vec3 c = mix(left_tone, right_tone, step(0.0, p.x) * halves);
	float dirt = noise(p.xy * 14.0 + p.z * 9.0);
	c *= mix(0.45, 1.0, h) * mix(0.65, 1.0, dirt);
	float rough = mix(0.30, 0.55, dirt);
	vec2 q = vec2(atan(p.x, -p.z) * 0.16, p.y);
	grime(c, rough, q * vec2(17.0, 11.0), 0.95);
	float wet = clamp((p.y - dry_at) / (soaked_at - dry_at), 0.0, 1.0) * smoothstep(0.10, -0.06, p.z * step(0.1, soaked_at));
	// it ran downwards, so the edge is ragged and streaked
	float runs = bnoise(vec2(q.x * 95.0, q.y * 5.0)) * 0.5 + bcloud(q * vec2(26.0, 17.0)) * 0.5;
	float m = smoothstep(0.62, 0.74, runs * 0.86 + wet * 0.42);
	m = max(m, drops(q * 30.0, 0.20));
	stain(c, rough, m, smoothstep(0.35, 0.9, wet * 0.8 + bnoise(q * 30.0) * 0.4));
	ALBEDO = c;
	ROUGHNESS = rough;
	METALLIC = 0.18 * (1.0 - m);
	SPECULAR = 0.6;
}
