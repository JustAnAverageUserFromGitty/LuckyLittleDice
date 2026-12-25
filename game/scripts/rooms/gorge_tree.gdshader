shader_type spatial;
render_mode cull_disabled, diffuse_burley, depth_prepass_alpha;
#include "res://scripts/rooms/gorge_air.gdshaderinc"
// A scanned tree as a stack of slices (tools/build_forest.py, tests/bake_gorge.gd). A slice that is seen from its edge goes away.
// INSTANCE_CUSTOM: x its sun, y its own shade, z its own time, w 1 at the bottom of the gorge
uniform sampler2D leaves : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D faces : filter_linear_mipmap, repeat_disable;
uniform float cut = .42;
uniform float wind = 1.0;
varying vec3 at;
varying flat vec4 own;
varying float edge_on;
varying float up_there;
varying float sunlit;
void vertex() {
	own = INSTANCE_CUSTOM; vec3 foot = MODEL_MATRIX[3].xyz; vec3 p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz, n = normalize(mat3(MODEL_MATRIX) * NORMAL);
	up_there = clamp((p.y - foot.y) / 9.0, 0.0, 1.0);
	float s = (sin(TIME * 1.1 + own.z * 40.0) + .5 * sin(TIME * 2.3 + own.z * 90.0)) * .10 * wind * up_there * up_there; p.xz += vec2(s, s * .4);
	at = p; p.y += sunk(foot.y) - foot.y; edge_on = abs(dot(n, normalize(p - CAMERA_POSITION_WORLD)));
	VERTEX = (inverse(MODEL_MATRIX) * vec4(p, 1.0)).xyz;
}
void fragment() {
	vec4 c = texture(leaves, UV); float a = c.a * smoothstep(.10, .32, edge_on);
	if (a < cut) discard;
	vec3 q = texture(faces, UV).rgb * 2.0 - 1.0; NORMAL = normalize((VIEW_MATRIX * vec4(normalize(mat3(MODEL_MATRIX) * normalize(q)), 0.0)).xyz);
	vec3 t = mix(vec3(.80, .92, .74), vec3(1.10, 1.04, .78), own.y); if (own.y > .93) t = vec3(1.55, 1.12, .52);
	ALBEDO = c.rgb * t * 1.35; ROUGHNESS = .80; SPECULAR = .20; AO = mix(.45, 1.0, up_there); sunlit = own.x; ALPHA = 1.0;
	FOG = air(at, CAMERA_POSITION_WORLD, TIME);
}
void light() {
	float l = dot(NORMAL, LIGHT), through = pow(max(0.0, dot(-VIEW, LIGHT)), 3.0) * .55; float s = LIGHT_IS_DIRECTIONAL ? sunlit : 1.0;
	DIFFUSE_LIGHT += LIGHT_COLOR * ATTENUATION * s * (max(0.0, l * .7 + .3) + through * vec3(1.1, 1.15, .5)) / PI;
}
