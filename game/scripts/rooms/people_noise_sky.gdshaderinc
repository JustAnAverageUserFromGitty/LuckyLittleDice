float h3s(vec3 q) { q = fract(q * vec3(.1031, .1030, .0973)); q += dot(q, q.yxz + 33.33); return fract((q.x + q.y) * q.z); }
float n3s(vec3 q) {
	vec3 i = floor(q), f = fract(q); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(h3s(i), h3s(i + vec3(1, 0, 0)), f.x), mix(h3s(i + vec3(0, 1, 0)), h3s(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(h3s(i + vec3(0, 0, 1)), h3s(i + vec3(1, 0, 1)), f.x), mix(h3s(i + vec3(0, 1, 1)), h3s(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}
