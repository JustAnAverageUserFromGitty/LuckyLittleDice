shader_type spatial;
render_mode cull_disabled, diffuse_burley;
#include "res://scripts/rooms/people_noise.gdshaderinc"
// kind 0: a spray of leaves on one card. 1: a tuft of grass blades (UV.y = height).
uniform int kind = 0;
uniform vec3 tone : source_color = vec3(.16, .27, .06);
uniform vec3 second : source_color = vec3(.33, .43, .12);
uniform float wind = 1.0;
uniform sampler2DArray leaves : filter_linear_mipmap, repeat_disable;
varying float id;
varying vec3 wp;
void vertex() {
	id = INSTANCE_CUSTOM.x; wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; float gust = .5 + .5 * sin(TIME * .37 + wp.x * .06 + wp.z * .05);
	if (kind == 0) { float s = sin(TIME * (1.1 + id) + wp.x * 1.7 + wp.y) * .5 + sin(TIME * 3.7 + id * 40.0 + wp.z * 3.0) * .22; VERTEX += vec3(s, .4 * s, s * .6) * .050 * wind * (.4 + gust); }
	else VERTEX.xz += UV.y * UV.y * vec2(.030, .018) * wind * (sin(TIME * 1.7 + wp.x * 1.3 + wp.z) + .5 * gust);
}
void fragment() {
	vec3 c = mix(tone, second, id);
	if (kind == 0) {
		// Which leaf is where: tools/leaf_cards.py. Never coarser than 64 to a card, or the thin ones would go.
		vec3 leaf = textureLod(leaves, vec3(UV, floor(id * 6.0)), min(textureQueryLod(leaves, UV).x, 3.0)).rgb;
		if (leaf.r > .5) discard;
		float v = leaf.g, shade = leaf.b;
		c *= mix(.62, 1.30, shade); c = mix(c, c * 1.4 + .02, v * .4); ROUGHNESS = .62;
		BACKLIGHT = c * vec3(.75, .9, .35);
		if (!FRONT_FACING) NORMAL = -NORMAL;
	} else { c *= mix(.42, 1.25, UV.y); NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz); BACKLIGHT = c * .5; ROUGHNESS = .85; }
	ALBEDO = c; SPECULAR = .2;
}
