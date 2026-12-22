// Dirt and old blood, shared by every part of the mannequin.
float bhash(vec2 q) { return fract(sin(dot(q, vec2(27.17, 113.9))) * 35758.5); }
float bnoise(vec2 q) {
	vec2 i = floor(q), f = fract(q); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(bhash(i), bhash(i + vec2(1, 0)), f.x), mix(bhash(i + vec2(0, 1)), bhash(i + vec2(1, 1)), f.x), f.y);
}
float bcloud(vec2 q) { return bnoise(q) * 0.55 + bnoise(q * 2.3 + 5.0) * 0.28 + bnoise(q * 5.9 + 9.0) * 0.17; }
// Thrown drops: a few round spots of different sizes.
float drops(vec2 q, float chance) {
	float m = 0.0;
	vec2 i = floor(q);
	for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) {
		vec2 c = i + vec2(float(x), float(y));
		float r = bhash(c + 3.3);
		if (r < chance) {
			float s = 0.06 + 0.30 * pow(bhash(c + 8.1), 3.0);
			vec2 d = q - c - vec2(bhash(c), bhash(c + 4.4));
			m = max(m, 1.0 - smoothstep(s * 0.8, s, length(d * vec2(1.0, 0.8))));
		}
	}
	return m;
}
// m is how much blood. Thick blood is dark and still wet, thin blood has dried brown.
void stain(inout vec3 c, inout float rough, float m, float thick) {
	m = clamp(m, 0.0, 1.0);
	vec3 old = vec3(0.034, 0.011, 0.007);
	vec3 wet = vec3(0.058, 0.0025, 0.003);
	c = mix(c, mix(c * vec3(0.40, 0.09, 0.06), mix(old, wet, thick), 0.55 + 0.45 * m), m);
	rough = mix(rough, mix(0.75, 0.13, thick), m);
}
void grime(inout vec3 c, inout float rough, vec2 q, float amount) {
	float g = smoothstep(0.35, 0.75, bcloud(q)) * amount;
	c = mix(c, c * vec3(0.30, 0.26, 0.19) + vec3(0.012, 0.010, 0.006), g);
	rough = mix(rough, 0.92, g);
}
