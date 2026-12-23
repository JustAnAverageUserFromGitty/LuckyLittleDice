shader_type spatial;
// What has settled on a thing: laid over its own material (material_overlay), wherever that faces up.
render_mode blend_mix, depth_draw_never;
#include "res://scripts/rooms/people_noise.gdshaderinc"
uniform float much = .5;
varying vec3 at; varying vec3 up;
void vertex() { at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; up = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); VERTEX += NORMAL * .0015; }
void fragment() {
	float k = n3(at * 9.0) * .6 + n3(at * 34.0) * .4;
	ALPHA = smoothstep(.02, .22, up.y - 1.05 + much + (k - .5) * .55); ALBEDO = vec3(.78, .83, .90) * (.86 + .22 * k); ROUGHNESS = .8;
}
