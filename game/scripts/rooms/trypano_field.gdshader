shader_type spatial;
render_mode cull_disabled, skip_vertex_transform;
// Thousands of needles in a wall. Each knows where his head, his body and his hand are, and draws back just enough:
// no tip ever comes nearer than `clear`, whatever he does. With `seek` they turn from their own direction towards his eyes.
uniform vec3 eye_at = vec3(0.0, 1.6, 0.0);
uniform vec3 hand_at = vec3(0.0, -9.0, 0.0);
uniform float clear = .125;
uniform float body = .25;
uniform float seek = 0.0;      // 0 as they were put, 1 every one of them at him. They don't all turn at once
uniform float emerge = 1.0;    // how far out of the wall
uniform float long = 1.0;      // the mesh, along z
uniform float lamp = 1.0;
varying float inside;
varying float bore;
varying float along;
void vertex() {
	vec3 base = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	vec3 rest = normalize(MODEL_MATRIX[2].xyz);
	float thick = length(MODEL_MATRIX[0].xyz);
	float zs = length(MODEL_MATRIX[2].xyz);
	vec3 to = eye_at - base;
	float far = length(to);
	float late = INSTANCE_CUSTOM.x;
	float w = smoothstep(late * .6, late * .6 + .4, seek);
	// never quite straight at him: a point that comes dead on is only a dot, one a little off is a needle
	vec3 dir = normalize(mix(rest, to / max(far, .001), w * mix(.70, .90, fract(late * 7.3))));
	float high = smoothstep(eye_at.y - .45, eye_at.y - .08, base.y);
	float room = min(mix(length(to.xz) - body, far - clear, high), distance(hand_at, base) - .12);
	float full = long * zs;
	float out_ = clamp(full * smoothstep(late * .5, late * .5 + .5, emerge) * max(1.0, emerge), 0.0, max(room, .006));
	vec3 side = abs(dir.y) > .97 ? vec3(1.0, 0.0, 0.0) : vec3(0.0, 1.0, 0.0);
	vec3 x = normalize(cross(side, dir));
	vec3 y = cross(dir, x);
	along = VERTEX.z * zs - full + out_;
	vec3 p = base + (x * VERTEX.x + y * VERTEX.y) * thick + dir * along;
	VERTEX = (VIEW_MATRIX * vec4(p, 1.0)).xyz;
	NORMAL = normalize(mat3(VIEW_MATRIX) * (x * NORMAL.x + y * NORMAL.y + dir * NORMAL.z));
	inside = COLOR.r;
	bore = COLOR.g;
}
void fragment() {
	if (along < -.004) discard;
	vec3 n = normalize(NORMAL);
	if (!FRONT_FACING) n = -n;
	NORMAL = n;
	vec3 r = reflect(normalize(VERTEX), n);
	float sky = smoothstep(-.05, .12, r.y) * (.35 + .65 * smoothstep(.35, .42, r.y) * (1.0 - smoothstep(.70, .80, r.y)));
	float fall = 1.0 / (1.0 + 1.6 * dot(VERTEX, VERTEX));
	float dark = 1.0 - step(.9, bore);
	ALBEDO = vec3(.78, .80, .82) * (.07 + .93 * dark);
	METALLIC = .95;
	ROUGHNESS = mix(.18, .26, inside);
	// the ground face catches the light by itself: in the dark every wall is full of points
	float spark = inside * (.35 + .65 * smoothstep(.55, .95, abs(sin(dot(n, vec3(7.0, 11.0, 5.0)) * 2.0 + r.x * 6.0))));
	EMISSION = vec3(.80, .86, .92) * (sky + spark * .9 + .10 * smoothstep(.0, -.6, r.y)) * fall * .30 * lamp * dark;
}
