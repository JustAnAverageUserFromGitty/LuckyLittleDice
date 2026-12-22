shader_type spatial;
render_mode cull_disabled, diffuse_burley;
#include "res://scripts/rooms/people_noise.gdshaderinc"
// kind 0: a spray of leaves on one card. 1: a tuft of grass blades (UV.y = height).
uniform int kind = 0;
uniform vec3 tone : source_color = vec3(.16, .27, .06);
uniform vec3 second : source_color = vec3(.33, .43, .12);
uniform float wind = 1.0;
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
		vec2 q = UV * 2.0 - 1.0; float best = 9.0; float v = 0.0; float shade = 0.0;
		for (int k = 0; k < 11; k++) {
			float f = float(k); vec2 at = vec2(h3(vec3(f, 1.0, floor(id * 6.0))), h3(vec3(f, 2.0, floor(id * 6.0)))) * 1.44 - .72; float a = h3(vec3(f, 3.0, floor(id * 6.0))) * 6.28; vec2 d = q - at; d = vec2(d.x * cos(a) + d.y * sin(a), -d.x * sin(a) + d.y * cos(a)); d /= .30;
			float leaf = abs(d.y) / max(.02, (1.0 - d.x * d.x) * .52 * (1.0 - .35 * d.x)); leaf = abs(d.x) > 1.0 ? 9.0 : leaf; if (leaf < 1.0) { best = leaf; v = smoothstep(.12, .0, abs(d.y)); shade = h3(vec3(f, 5.0, 1.0)); }
		}
		if (best > 1.0) discard;
		c *= mix(.62, 1.30, shade); c = mix(c, c * 1.4 + .02, v * .4); ROUGHNESS = .62;
		BACKLIGHT = c * vec3(.75, .9, .35);
		if (!FRONT_FACING) NORMAL = -NORMAL;
	} else { c *= mix(.42, 1.25, UV.y); NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz); BACKLIGHT = c * .5; ROUGHNESS = .85; }
	ALBEDO = c; SPECULAR = .2;
}
