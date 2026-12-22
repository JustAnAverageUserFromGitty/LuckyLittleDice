shader_type spatial;
render_mode cull_disabled, depth_prepass_alpha;
#include "res://scripts/rooms/people_noise.gdshaderinc"
// One lock is one ribbon: UV.x across it (whole numbers tell the locks apart), UV.y root to tip, UV2.x how far out it lies.
uniform vec3 tone : source_color = vec3(.14, .09, .055);
uniform float grey = 0.0;
varying vec3 way;
void vertex() { way = normalize((MODELVIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz); }
void fragment() {
	float id = floor(UV.x * .5) * 7.0 + floor(UV2.x * 97.0), u = fract(UV.x), t = UV.y, s = UV.x * 26.0;
	float one = h3(vec3(floor(s), id, 1.0)), fine = abs(fract(s) - .5) * 2.0;
	float a = smoothstep(1.0, .55, fine) * step(t, .62 + .38 * one); a = max(a, smoothstep(.45, .12, t) * .92);
	a *= smoothstep(one * .16, one * .16 + .05, t + .02);
	if (a < .32) discard;
	vec3 c = tone * mix(.62, 1.35, one) * mix(.72, 1.12, smoothstep(.0, .5, t)) * mix(.55, 1.05, UV2.x);
	c = mix(c, vec3(.40, .39, .375) * mix(.7, 1.1, one), step(1.0 - grey, h3(vec3(floor(s), id, 5.0))));
	ALBEDO = c; ROUGHNESS = .48 + .2 * one; SPECULAR = .38; ANISOTROPY = .55; BACKLIGHT = c * .25;
	if (!FRONT_FACING) NORMAL = -NORMAL;
}
