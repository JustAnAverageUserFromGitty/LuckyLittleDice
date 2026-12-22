float h3(vec3 q) { q = fract(q * vec3(.1031, .1030, .0973)); q += dot(q, q.yxz + 33.33); return fract((q.x + q.y) * q.z); }
float n3(vec3 q) {
	vec3 i = floor(q), f = fract(q); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(h3(i), h3(i + vec3(1, 0, 0)), f.x), mix(h3(i + vec3(0, 1, 0)), h3(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(h3(i + vec3(0, 0, 1)), h3(i + vec3(1, 0, 1)), f.x), mix(h3(i + vec3(0, 1, 1)), h3(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}
// A small height on the surface, turned into a normal without a texture.
vec3 raised(vec3 at, vec3 n, float height) {
	vec3 a = dFdx(at), b = dFdy(at), r1 = cross(b, n), r2 = cross(n, a); float d = dot(a, r1);
	return normalize(abs(d) * n - sign(d) * (dFdx(height) * r1 + dFdy(height) * r2));
}
