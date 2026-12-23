shader_type spatial;
render_mode cull_disabled, depth_draw_never, shadows_disabled, blend_mix;
// A spider's thread: a line that always has at least a pixel, and fades instead of breaking up. Dew sits on it in rows.
// VERTEX the middle of the thread, NORMAL which way it runs, UV x: the side (-1, 1), y: metres along it. COLOR r: how much of a shake reaches here, g: dew, b: how thick
#include "res://scripts/rooms/people_noise.gdshaderinc"
uniform float thick = .0011;
uniform float clock = 0.0;
instance uniform float shake = 0.0;       // metres
instance uniform float pitch_ = 9.0;      // times a second
instance uniform float wet = 1.0;
varying float wide;
varying float real;
varying float shown;
void vertex() {
	vec3 c = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz, d = normalize((MODELVIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec3 up = normalize(cross(d, normalize(c) + vec3(.0001))), out_ = normalize(cross(d, up));
	c += (up * sin(clock * pitch_ * 6.2832 + UV.y * 2.1) + out_ * cos(clock * pitch_ * 5.1 + UV.y * 1.7)) * shake * COLOR.r;
	real = thick * COLOR.b * smoothstep(.0, .55, -c.z); float px = -c.z / PROJECTION_MATRIX[1][1] * 2.0 / VIEWPORT_SIZE.y;
	float bead = .0021 * COLOR.g * wet; wide = max(max(real, bead * 2.2), px * .85); shown = min(1.0, max(real * 1.5, bead * .55) / wide);
	c += up * UV.x * wide; VERTEX = c; NORMAL = normalize(-c); POSITION = PROJECTION_MATRIX * vec4(c, 1.0);
}
void fragment() {
	float x = UV.x * wide, a = smoothstep(real, real * .5, abs(x)); float px = fwidth(x);
	// dew: a drop every centimetre or so, never quite evenly
	float s = UV.y / .0125, id = floor(s), r = .0021 * COLOR.g * wet * mix(.35, 1.0, h3(vec3(id, 1.0, 2.0))) * step(.22, h3(vec3(id, 5.0, 2.0)));
	vec2 q = vec2(x, (fract(s) - .5 + (h3(vec3(id, 3.0, 3.0)) - .5) * .4) * .0125); float bead = r > .0002 ? smoothstep(r, r * .8, length(q)) : 0.0;
	float far = smoothstep(.6, 1.6, px / .0011); float line = mix(max(a, 0.0), shown, far);
	vec3 n = normalize(vec3(q / max(r, .0002) * .9, .5)); vec3 up = normalize(cross(vec3(0.0, 0.0, 1.0), vec3(0.0, 1.0, 0.0)));
	ALBEDO = mix(vec3(.80, .83, .86), vec3(.55, .62, .68), bead); NORMAL = normalize(mix(NORMAL, n, bead * (1.0 - far))); ROUGHNESS = mix(.42, .05, bead * (1.0 - far)); SPECULAR = .7;
	BACKLIGHT = vec3(.55); ALPHA = clamp(max(line * .62, bead * (1.0 - far) * .8), 0.0, 1.0);
}
