shader_type spatial;
render_mode cull_disabled;
// The father's face. Vertex colour from tools/build_maker.py: r crease, g redness, b stubble, a hair shadow.
uniform vec3 tone : source_color = vec3(0.655, 0.478, 0.392);
varying vec4 mark;
float h2(vec2 q) { return fract(sin(dot(q, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 q) {
	vec2 i = floor(q), f = fract(q); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y);
}
void vertex() { mark = COLOR; }
void fragment() {
	vec2 q = UV * vec2(60.0, 110.0);
	float blotch = n2(q * 0.5) * 0.55 + n2(q * 2.0) * 0.45;
	float far = smoothstep(0.35, 1.1, fwidth(q.y) * 6.0);
	float pore = mix(n2(q * 9.0), 0.5, far);
	vec3 c = tone * mix(0.87, 1.09, blotch) * mix(0.94, 1.05, pore);
	c = mix(c, c * vec3(1.12, 0.72, 0.68), clamp(mark.g, 0.0, 1.0) * 0.62);
	c = mix(c, c * vec3(0.48, 0.33, 0.30), clamp(mark.r, 0.0, 1.0) * 0.72);
	float hairs = mix(step(0.52, n2(q * vec2(15.0, 8.0))), 0.42, far);
	c = mix(c, vec3(0.085, 0.062, 0.052), clamp(mark.b, 0.0, 1.0) * (0.22 + 0.48 * hairs));
	c = mix(c, vec3(0.030, 0.020, 0.016), smoothstep(0.1, 0.9, mark.a) * 0.93);
	ALBEDO = c;
	ROUGHNESS = mix(0.50, 0.64, blotch) + 0.16 * mark.b + 0.2 * mark.a - 0.10 * clamp(mark.g, 0.0, 1.0);
	SPECULAR = 0.38;
	SSS_STRENGTH = 0.2 * (1.0 - mark.a);
}
