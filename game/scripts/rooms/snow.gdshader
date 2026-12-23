shader_type spatial;
// Fresh snow, at night. Two real photographs (Poly Haven, CC0) at two sizes so nothing repeats, and single grains that catch a lamp.
#include "res://scripts/rooms/snow_ground.gdshaderinc"
uniform float lies = 0.0;           // 0: ground. 1: on a roof or a wall top, where it only lies on what faces up
uniform vec3 under : source_color = vec3(.08);
varying vec3 at;
varying vec3 up;
void vertex() { at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; up = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); }
void fragment() {
	float far = length(CAMERA_POSITION_WORLD - at);
	vec3 n = up; vec2 q = abs(up.y) > .35 ? at.xz : (abs(up.x) > abs(up.z) ? at.zy : at.xy);
	vec3 c = snow_tone(q); vec3 b = snow_bump(q, far);
	n = abs(up.y) > .35 ? normalize(vec3(up.x + b.x, up.y, up.z + b.y)) : normalize(up + .4 * vec3(b.x, 0.0, b.y));
	float on = mix(1.0, smoothstep(.38, .58, up.y + b.x * .3), lies);
	ALBEDO = mix(under, c, on); ROUGHNESS = mix(.85, .72, on); SPECULAR = .35;
	grain(q, far, on, n, ROUGHNESS, SPECULAR);
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
}
