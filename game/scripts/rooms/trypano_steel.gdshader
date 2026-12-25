shader_type spatial;
render_mode cull_disabled;
// Surgical steel. His own torch is what lights it, so what it mirrors is bright close by and gone a few metres off.
uniform float lamp = 1.0;      // his torch
uniform float ground = 0.0;    // 1: the ground face of the tip, with the marks of the stone
varying vec3 at;
varying float inside;
void vertex() { at = VERTEX; inside = COLOR.r; }
void fragment() {
	vec3 n = normalize(NORMAL);
	if (!FRONT_FACING) n = -n;
	float marks = sin(at.y * 9000.0 + at.x * 2500.0) * .5 + .5;
	n = normalize(n + dFdx(VERTEX) * 0.0 + vec3(.05, .02, 0.0) * (marks - .5) * inside);
	NORMAL = n;
	vec3 r = reflect(normalize(VERTEX), n);
	// a long window of light above, a dull floor below, and a hard edge between them: that edge is what makes metal look like metal
	float sky = smoothstep(-.05, .12, r.y) * (.35 + .65 * smoothstep(.35, .42, r.y) * (1.0 - smoothstep(.70, .80, r.y)));
	float low = .10 * smoothstep(.0, -.6, r.y);
	float fall = 1.0 / (1.0 + 1.6 * dot(VERTEX, VERTEX));
	ALBEDO = vec3(.78, .80, .82) * (1.0 - .93 * step(.9, COLOR.g));
	METALLIC = .95;
	ROUGHNESS = mix(.16, .24, inside);
	EMISSION = vec3(.80, .86, .92) * (sky + low + inside * .30 * (.35 + .65 * marks) * (.5 + .9 * smoothstep(-.4, .6, r.y))) * fall * .30 * lamp * (1.0 - step(.9, COLOR.g));
}
