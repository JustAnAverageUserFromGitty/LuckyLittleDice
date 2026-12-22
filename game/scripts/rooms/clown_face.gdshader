shader_type spatial;
#include "res://scripts/rooms/clown_blood.gdshaderinc"
// The mannequin's painted plastic face, drawn on a head modelled in metres. The front is -Z.
varying vec3 p;
float hash(vec2 q) { return fract(sin(dot(q, vec2(41.3, 289.1))) * 43758.5); }
float noise(vec2 q) {
	vec2 i = floor(q), f = fract(q); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
float crack(vec2 q) {
	vec2 i = floor(q); float a = 9.0, b = 9.0;
	for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) {
		vec2 c = i + vec2(float(x), float(y));
		float d = distance(q, c + vec2(hash(c), hash(c + 7.7)));
		if (d < a) { b = a; a = d; } else if (d < b) { b = d; }
	}
	return b - a;
}
void vertex() { p = VERTEX; }
void fragment() {
	vec2 f = p.xy;
	float front = smoothstep(0.015, -0.03, p.z);
	float ax = abs(f.x);
	float n = noise(f * 60.0) * 0.5 + noise(f * 190.0) * 0.5;
	vec3 c = mix(vec3(0.80, 0.77, 0.66), vec3(0.62, 0.56, 0.42), smoothstep(0.35, 0.8, noise(f * 22.0 + 3.0)) * 0.6);
	float rough = 0.34 + n * 0.2;
	// rings of smudged greasepaint round the eyes, pulled down at the outside
	vec2 e = vec2(ax - 0.034, f.y - 0.030);
	e.y += e.x * 0.22;
	float ring = length(e * vec2(1.0, 0.86));
	c = mix(c, vec3(0.10, 0.07, 0.08), front * (1.0 - smoothstep(0.023, 0.034, ring + (n - 0.5) * 0.008)));
	// one diamond of old paint, under one eye only
	vec2 dq = abs(f - vec2(-0.040, -0.012));
	c = mix(c, vec3(0.22, 0.30, 0.31), front * 0.85 * (1.0 - smoothstep(0.9, 1.04, dq.x / 0.009 + dq.y / 0.026 + (n - 0.5) * 0.5)));
	// eyebrows: thick, high, not level with each other
	float lift = f.x > 0.0 ? 0.008 : 0.0;
	float bx = (ax - 0.036) / 0.027;
	float by = f.y - (0.077 + lift - bx * bx * 0.018 - bx * 0.004);
	c = mix(c, vec3(0.07, 0.04, 0.04), front * (1.0 - smoothstep(0.8, 1.15, abs(by) / (0.0062 * (1.0 - 0.55 * bx * bx) + 0.0004))) * step(abs(bx), 1.0));
	// the smile: one moulded slot, too wide, with teeth that are all the same
	float mx = f.x / 0.066;
	float curve = -0.066 + mx * mx * 0.046;
	float open_mouth = 0.0155 * max(0.0, 1.0 - mx * mx) + 0.0012;
	float my = (f.y - curve) / open_mouth;
	float lips = (f.y - curve) / (open_mouth + 0.0085);
	float wide = step(abs(mx), 1.14) * front;
	c = mix(c, vec3(0.20, 0.05, 0.06), wide * (1.0 - smoothstep(0.86, 1.05, abs(lips) + (n - 0.5) * 0.2)));
	float slot = step(abs(mx), 1.0) * front * (1.0 - smoothstep(0.92, 1.02, abs(my)));
	float tooth = abs(fract(f.x / 0.0078) - 0.5) * 2.0;
	float row = smoothstep(0.05, 0.16, abs(my));
	vec3 teeth = vec3(0.60, 0.55, 0.38) * (1.0 - smoothstep(0.72, 0.95, tooth)) * row * (1.0 - smoothstep(0.55, 1.0, abs(mx)));
	c = mix(c, vec3(0.012, 0.008, 0.01) + teeth, slot);
	rough = mix(rough, 0.2, slot);
	// where the jaw was made to move, and the seam of the two halves of the mould
	float jaw = (1.0 - smoothstep(0.0006, 0.0016, abs(ax - 0.046 - (f.y + 0.06) * 0.16))) * step(f.y, -0.045) * front;
	float seam = 1.0 - smoothstep(0.0006, 0.0018, abs(p.z - 0.012));
	float line = crack(f * 31.0 + noise(f * 40.0) * 0.5);
	float broken = (1.0 - smoothstep(0.01, 0.035, line)) * smoothstep(0.02, 0.09, f.y + f.x * 0.9) * front;
	c *= 1.0 - 0.8 * clamp(jaw + seam * 0.8 + broken * 0.8, 0.0, 1.0);
	c *= mix(0.72, 1.0, smoothstep(-0.14, -0.02, p.y)) * (0.86 + n * 0.22);
	// dirt in every hollow, then blood: out of the mouth, down the chin, from one eye, and thrown
	grime(c, rough, f * 34.0 + p.z * 20.0, 0.85);
	float under = curve - open_mouth;
	float m = 0.0;
	for (int k = -1; k <= 1; k++) {
		float col = floor(f.x / 0.0082) + float(k);
		float r = bhash(vec2(col, 2.0));
		float cx = (col + 0.2 + 0.6 * bhash(vec2(col, 5.0))) * 0.0082;
		float start = -0.066 + pow(cx / 0.066, 2.0) * 0.046;
		float len = 0.012 + 0.085 * r * r;
		float w = 0.0016 + 0.0026 * bhash(vec2(col, 9.0));
		float run = 1.0 - smoothstep(w * 0.6, w, abs(f.x - cx + (bnoise(vec2(f.y * 90.0, col)) - 0.5) * 0.003));
		m = max(m, run * step(f.y, start) * smoothstep(start - len - 0.003, start - len, f.y) * step(abs(cx), 0.064));
	}
	float mouth = (1.0 - smoothstep(0.004, 0.034, abs(f.y - curve + 0.020))) * step(abs(mx), 1.12);
	m = max(m, smoothstep(0.50, 0.62, bcloud(f * vec2(70.0, 46.0)) * 0.85 + mouth * 0.25));
	float chin = (1.0 - smoothstep(-0.118, -0.084, f.y));
	m = max(m, smoothstep(0.50, 0.60, bcloud(f * vec2(80.0, 30.0) + 4.0) * 0.85 + chin * 0.2));
	float tx = f.x - 0.036 - (bnoise(vec2(f.y * 70.0, 1.0)) - 0.5) * 0.005;
	m = max(m, (1.0 - smoothstep(0.0022, 0.0042, abs(tx))) * step(f.y, 0.018) * smoothstep(-0.052, -0.040, f.y));
	m = max(m, (1.0 - smoothstep(0.0012, 0.0024, abs(tx + 0.008))) * step(f.y, 0.014) * smoothstep(-0.022, -0.014, f.y));
	m = max(m, drops(f * 52.0 + 1.7, 0.30) * smoothstep(-0.05, 0.05, f.x + f.y * 0.6));
	// a hand was dragged across one side of the forehead
	float drag = bnoise(vec2((f.y - f.x * 0.35) * 260.0, f.x * 22.0));
	m = max(m, smoothstep(0.42, 0.62, drag) * smoothstep(0.052, 0.030, abs(f.y - 0.096 - f.x * 0.35) * 2.0) * smoothstep(-0.015, -0.040, f.x));
	stain(c, rough, m * front, smoothstep(0.30, 0.65, bnoise(f * 48.0 + 8.0) * 0.7 + mouth * 0.4));
	ALBEDO = c;
	ROUGHNESS = rough;
	SPECULAR = 0.55;
}
