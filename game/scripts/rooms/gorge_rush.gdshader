shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
// The air he falls through (gorge_life.gd). Every speck stands still in the world, and there is always the same amount of them round him.
// INSTANCE_CUSTOM: xyz where, w 1 a rag of cloud, 0 a speck
uniform float speed = 0.0;
varying float gone;
varying flat float rag;
varying flat float own;
float h(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5); }
float n(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() {
	vec4 q = INSTANCE_CUSTOM; rag = q.w; own = q.x; vec3 eye = CAMERA_POSITION_WORLD;
	float box = q.w > .5 ? 120.0 : 44.0, a = q.x * 6.2832, r = q.w > .5 ? 9.0 + 26.0 * q.z : .9 + 11.0 * q.z * sqrt(q.z);
	float y = mod(q.y * box - eye.y, box) - box * .5;
	vec3 c = eye + vec3(cos(a) * r, y, sin(a) * r), to = normalize(eye - c), p;
	if (q.w > .5) {
		vec3 x = normalize(cross(vec3(0.0, 1.0, 0.0), to)); float wide = 9.0 + 10.0 * fract(q.x * 71.0); p = c + x * VERTEX.x * wide + cross(to, x) * VERTEX.y * wide * .7;
	} else {
		float long_ = .012 + speed * .016; vec3 x = normalize(cross(vec3(0.0, 1.0, 0.0), to)); p = c + x * VERTEX.x * (.0035 + .0016 * r) + vec3(0.0, VERTEX.y * long_, 0.0);
	}
	gone = smoothstep(box * .5, box * .34, abs(y)) * smoothstep(.5, 1.6, length(c - eye)) * smoothstep(2.0, 16.0, speed);
	VERTEX = (inverse(MODEL_MATRIX) * vec4(p, 1.0)).xyz;
}
void fragment() {
	vec2 q = UV * 2.0 - 1.0; ALBEDO = vec3(.88, .90, .92);
	if (rag > .5) ALPHA = smoothstep(1.0, .0, length(q)) * smoothstep(.0, .9, n(UV * 2.0 + own * 40.0) * .7 + n(UV * 4.5 + own * 90.0) * .3) * .22 * gone;
	else ALPHA = smoothstep(1.0, .3, abs(q.x)) * smoothstep(1.0, .2, abs(q.y)) * .42 * gone;
}
