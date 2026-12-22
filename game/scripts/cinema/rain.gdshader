shader_type spatial;
// M032 rain: each particle is a thin streak along its fall, turned to face the camera.
// Lit by the boat's lamps; none inside the cabin, under the deck or below the sea.
render_mode blend_mix, depth_draw_never, cull_disabled, shadows_disabled, world_vertex_coords;

uniform vec3 fall = vec3(.16, -1., .05);
uniform float streak = .5;           // motion blur at about 1/25 s
uniform float width = .0055;
uniform vec3 sea_normal = vec3(0., 1., 0.);
uniform vec3 sea_point = vec3(0., -.45, 0.);
uniform float amount : hint_range(0., 1.) = 1.;

varying vec3 wpos;
varying float thin;

void vertex() {
	vec3 c = MODEL_MATRIX[3].xyz;
	vec3 d = normalize(fall);
	vec3 to_cam = CAMERA_POSITION_WORLD - c;
	float far = length(to_cam);
	vec3 side = normalize(cross(d, to_cam));
	// Never thinner than about a pixel; thin far streaks fade instead of flickering.
	float w = max(width, far * .0011);
	thin = width / w;
	VERTEX = c + side * (UV.x - .5) * w + d * (UV.y - .5) * streak;
	NORMAL = to_cam / max(far, .001);
	wpos = VERTEX;
}

void fragment() {
	vec3 p = wpos;
	if (p.x > -3. && p.x < 3. && p.z > -2.1 && p.z < 1.7 && p.y < 2.35) discard;   // cabin
	if (p.x > -2.95 && p.x < 2.95 && p.z > -8.55 && p.z < 1.7 && p.y < .02) discard;   // deck, hull
	if (dot(p - sea_point, sea_normal) < 0.) discard;                                   // sea
	float across = abs(UV.x - .5) * 2.;
	float a = (1. - across * across) * smoothstep(0., .3, UV.y) * smoothstep(1., .55, UV.y);
	float dist = length(p - CAMERA_POSITION_WORLD);
	a *= smoothstep(14., 6., dist) * smoothstep(.12, .45, dist) * mix(.35, 1., thin);
	ALBEDO = vec3(.6, .66, .72);
	EMISSION = vec3(.04, .05, .062);
	ROUGHNESS = .15;
	SPECULAR = .6;
	ALPHA = a * .62 * amount;
}
