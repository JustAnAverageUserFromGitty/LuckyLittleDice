shader_type spatial;
render_mode cull_disabled;
// His knitted jumper. UV: x once round the arm, y in metres from the cuff.
uniform vec3 tone : source_color = vec3(0.205, 0.232, 0.275);
uniform float turned = 1.0; // -1 on a mirrored model: there the two sides of the cloth change places
float h2(vec2 q) { return fract(sin(dot(q, vec2(41.3, 289.1))) * 43758.5); }
float knit(vec2 uv) {
	vec2 q = vec2(uv.x * 64.0, uv.y * 230.0);
	float side = abs(fract(q.x) - 0.5) * 2.0;
	float v = fract(q.y + side * 0.55);
	return (1.0 - pow(abs(v * 2.0 - 1.0), 2.0)) * (1.0 - pow(abs(side * 2.0 - 1.0), 3.0) * 0.6);
}
uniform float thin = 0.0; // metres taken off all round, less at the cuff
uniform float wide = 0.0; // metres the cuff stands off from his wrist
uniform float from_top = 0.0; // 1 on the father's arm: its picture runs from the elbow down, so the cuff is at y = 1
uniform float tuck = 0.0; // metres the father's own sleeve draws in at the shoulder, where the jumper lies over it (maker.gd)
float from_cuff(vec2 uv) { return mix(uv.y, 1.0 - uv.y, from_top); }
void vertex() {
	float up = from_cuff(UV);
	VERTEX += NORMAL * (wide * (1.0 - smoothstep(0.030, 0.070, up)) - thin * smoothstep(0.055, 0.105, up) - tuck * smoothstep(0.375, 0.435, up));
}
void fragment() {
	NORMAL *= turned;
	float near = 1.0 - smoothstep(0.25, 0.8, fwidth(UV.y) * 230.0);
	float k = mix(0.55, knit(UV), near);
	float e = 0.0012;
	vec2 slope = vec2(knit(UV + vec2(e * 3.0, 0.0)) - knit(UV - vec2(e * 3.0, 0.0)), knit(UV + vec2(0.0, e)) - knit(UV - vec2(0.0, e)));
	NORMAL = normalize(NORMAL + (TANGENT * -slope.x + BINORMAL * slope.y) * 0.28 * near);
	float cuff = 1.0 - smoothstep(0.050, 0.054, from_cuff(UV));
	float rib = 0.5 + 0.5 * cos(UV.x * 175.93);
	float worn = h2(floor(vec2(UV.x * 64.0, UV.y * 230.0)));
	vec3 c = tone * mix(0.55, 1.15, k) * mix(0.90, 1.08, worn);
	c *= mix(1.0, mix(0.55, 0.95, rib), cuff);
	ALBEDO = c;
	ROUGHNESS = 0.96;
	SPECULAR = 0.2;
	RIM = 0.25;
	RIM_TINT = 0.6;
}
