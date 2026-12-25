shader_type spatial;
render_mode cull_disabled, shadows_disabled;
#include "res://scripts/rooms/gorge_air.gdshaderinc"
// Birds that go round over the gorge (gorge_life.gd). INSTANCE_CUSTOM: x how wide its circle, y radians a second, z where it began, w how much of the time it glides
varying vec3 at;
varying float under;
void vertex() {
	float r = INSTANCE_CUSTOM.x, w = INSTANCE_CUSTOM.y, a = INSTANCE_CUSTOM.z + TIME * w + .35 * sin(TIME * .21 + INSTANCE_CUSTOM.z * 3.0), way = sign(w);
	float size = length(MODEL_MATRIX[0].xyz), beat = TIME * mix(19.0, 9.0, INSTANCE_CUSTOM.w) + INSTANCE_CUSTOM.z * 40.0, works = smoothstep(INSTANCE_CUSTOM.w - .15, INSTANCE_CUSTOM.w + .15, .5 + .5 * sin(TIME * .7 + INSTANCE_CUSTOM.z * 9.0));
	vec3 v = VERTEX * size; float out_ = UV.x;
	v.y += (sin(beat - out_ * 1.2) * .42 * works + .10) * out_ * out_ * size;
	float lean = way * .5; v = vec3(v.x * cos(lean) - v.y * sin(lean) * -1.0, v.y * cos(lean) - v.x * sin(lean), v.z);
	vec2 f = way * vec2(-sin(a), cos(a)); vec2 s = vec2(-f.y, f.x);                          // where it flies, and its right
	vec3 c = MODEL_MATRIX[3].xyz + vec3(cos(a) * r, sin(TIME * .33 + INSTANCE_CUSTOM.z * 5.0) * 2.5, sin(a) * r);
	vec3 p = c + vec3(s.x, 0.0, s.y) * v.x + vec3(0.0, v.y, 0.0) - vec3(f.x, 0.0, f.y) * v.z;
	at = p; under = out_; VERTEX = (inverse(MODEL_MATRIX) * vec4(p, 1.0)).xyz;
}
void fragment() {
	ALBEDO = mix(vec3(.030, .028, .030), vec3(.075, .066, .060), under); ROUGHNESS = .7; SPECULAR = .25;
	FOG = air(at, CAMERA_POSITION_WORLD, TIME);
}
