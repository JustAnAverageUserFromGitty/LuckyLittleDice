shader_type spatial;
// The father's skin. Vertex colour from tools/build_hands.py: r creases, g redness, b nails.
uniform vec3 tone : source_color = vec3(0.655, 0.478, 0.392);
varying vec3 p;
float h3(vec3 q) { return fract(sin(dot(q, vec3(127.1, 311.7, 74.7))) * 43758.5); }
float n3(vec3 q) {
	vec3 i = floor(q), f = fract(q); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(h3(i), h3(i + vec3(1, 0, 0)), f.x), mix(h3(i + vec3(0, 1, 0)), h3(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(h3(i + vec3(0, 0, 1)), h3(i + vec3(1, 0, 1)), f.x), mix(h3(i + vec3(0, 1, 1)), h3(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}
void vertex() { p = vec3(UV * 9.0, UV.x * 3.0); }
void fragment() {
	float crease = smoothstep(0.50, 0.60, COLOR.r);
	float high = smoothstep(0.50, 0.42, COLOR.r);
	float blotch = n3(p * 22.0) * 0.6 + n3(p * 60.0) * 0.4;
	vec3 c = tone * mix(0.86, 1.10, blotch);
	c = mix(c, c * vec3(1.12, 0.80, 0.76), COLOR.g * 0.55);
	c *= mix(1.0, 1.08, high);
	c = mix(c, c * vec3(0.52, 0.36, 0.32), crease * 0.75);
	vec3 plate = vec3(0.52, 0.33, 0.27) * mix(0.92, 1.05, blotch);
	c = mix(c, plate, COLOR.b * 0.65 * (1.0 - crease));
	ALBEDO = c;
	ROUGHNESS = mix(mix(0.50, 0.62, blotch), 0.26, COLOR.b);
	SPECULAR = 0.42;
	SSS_STRENGTH = 0.22 * (1.0 - COLOR.b);
}
