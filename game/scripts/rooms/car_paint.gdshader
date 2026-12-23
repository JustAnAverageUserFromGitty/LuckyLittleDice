shader_type spatial;
render_mode diffuse_burley;
#include "res://scripts/rooms/people_noise.gdshaderinc"
// Car paint: lacquer over colour, and the dust of a car that is driven every day: most of it low down and behind the wheels.
uniform vec3 tone : source_color = vec3(.2, .02, .02);
uniform float seed = 0.0;
varying vec3 at;
void vertex() { at = VERTEX; }
void fragment() {
	float n = .55 * n3(at * 5.0 + seed) + .30 * n3(at * vec3(17.0, 6.0, 17.0) + seed) + .15 * n3(at * 61.0);
	float low = smoothstep(.62, .22, at.y + (n - .5) * .35), dust = clamp(low * .55 + smoothstep(.55, .9, n) * .10, 0.0, .6);
	ALBEDO = mix(tone, vec3(.33, .29, .24), dust);
	METALLIC = .18 * (1.0 - dust); ROUGHNESS = mix(.34, .85, dust); SPECULAR = .5;
	CLEARCOAT = .9 * (1.0 - dust); CLEARCOAT_ROUGHNESS = .06 + .3 * dust;
}
