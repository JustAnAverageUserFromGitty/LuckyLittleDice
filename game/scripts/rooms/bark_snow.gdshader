shader_type spatial;
// A bare tree in January: wet bark, and a white line along the top of every branch.
#include "res://scripts/rooms/people_noise.gdshaderinc"
varying vec3 at; varying vec3 up;
void vertex() { at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; up = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); }
void fragment() {
	float k = n3(at * vec3(38.0, 7.0, 38.0)), f = n3(at * 6.0);
	float s = smoothstep(.30, .70, up.y + (f - .5) * .45) + .42 * smoothstep(.35, 1.05, dot(up, normalize(vec3(-.8, .25, .5))) + (n3(at * vec3(9.0, 3.0, 9.0)) - .5) * .5 + (k - .5) * .25);
	ALBEDO = mix(mix(vec3(.030, .026, .024), vec3(.095, .083, .074), k), vec3(.74, .79, .87), clamp(s, 0.0, 1.0)); ROUGHNESS = mix(.75, .82, s); SPECULAR = .25;
}
