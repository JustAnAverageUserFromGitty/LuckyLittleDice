shader_type spatial;
render_mode cull_disabled;
#include "res://scripts/rooms/people_noise.gdshaderinc"
// Gums, palate, tongue and teeth. The colour is in the vertices; alpha is how much of it is bone.
varying vec3 q;
void vertex() { q = VERTEX; }
void fragment() {
	float bone = COLOR.a, blot = n3(q * 190.0), fine = n3(q * 900.0), run = n3(vec3(q.x * 700.0, q.y * 60.0, q.z * 700.0));
	vec3 flesh = COLOR.rgb * mix(.62, 1.30, blot) * mix(.85, 1.12, fine);
	// teeth: stained in lines from the root, with old blood in them
	vec3 tooth = COLOR.rgb * mix(.80, 1.06, run);
	tooth = mix(tooth, vec3(.12, .008, .006), smoothstep(.56, .72, n3(q * 260.0) * .6 + run * .45) * .70);
	float wet = mix(.55 + .45 * blot, .5, bone);
	NORMAL = raised(VERTEX, dot(NORMAL, VIEW) < 0.0 ? -NORMAL : NORMAL, mix(blot * .0010 + fine * .0003, run * .00016, bone));
	ALBEDO = mix(flesh, tooth, bone); ROUGHNESS = mix(mix(.55, .16, wet), .30, bone); SPECULAR = mix(.45, .5, bone);
	SSS_STRENGTH = .12;
}
