shader_type spatial;
render_mode cull_disabled;
// Inside a washing machine (F007): steel, and the small holes the water goes out by. Its axis is y.
varying vec3 p;
varying vec3 g;
void vertex() { p = VERTEX; g = NORMAL; }
void fragment() {
	bool end = abs(g.y) > .7; vec2 q = end ? p.xz / .030 : vec2(atan(p.z, p.x) * 24.0 / 3.14159, p.y / .030); q.x += mod(floor(q.y), 2.0) * .5;
	vec2 f = fract(q) - .5; float px = clamp(max(fwidth(q.x), fwidth(q.y)), .0, 1.0);
	float hole = (1.0 - smoothstep(.10, .13 + px, length(f))) * smoothstep(.7, .2, px); float lime = .5 + .5 * sin(p.y * 40.0 + p.x * 23.0) * sin(p.z * 31.0);
	ALBEDO = mix(vec3(.58, .60, .61) * (.86 + .14 * lime), vec3(.02), hole); METALLIC = .55 * (1.0 - hole); ROUGHNESS = .30 + .14 * lime; SPECULAR = .5;
}
