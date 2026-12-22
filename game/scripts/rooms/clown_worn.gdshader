shader_type spatial;
render_mode cull_disabled;
#include "res://scripts/rooms/clown_blood.gdshaderinc"
// Gloves, ruff, hair: one colour, then dirt and blood.
uniform vec3 tone : source_color = vec3(0.7);
uniform float blood = 0.5;
uniform float size = 24.0;
uniform float matte = 0.7;
varying vec3 p;
void vertex() { p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz - MODEL_MATRIX[3].xyz + VERTEX; }
void fragment() {
	vec2 q = vec2(p.x + p.z * 0.7, p.y + p.z * 0.4) * size;
	vec3 c = tone * mix(0.7, 1.0, bnoise(q * 3.0));
	float rough = matte;
	grime(c, rough, q * 0.8 + 2.0, 0.8);
	float m = smoothstep(1.0 - blood, 1.12 - blood, bcloud(q));
	stain(c, rough, m, smoothstep(0.35, 0.8, bnoise(q * 0.9 + 6.0)));
	ALBEDO = c;
	ROUGHNESS = rough;
	SPECULAR = 0.5;
}
