shader_type canvas_item;
// The way into the laundry (F007): the table is in a machine. A round door shuts over it, water comes, and it is turned over and over (ui_in.gd "drum").
#include "res://scripts/rooms/people_noise.gdshaderinc"
uniform sampler2D table : source_color, filter_linear;
uniform float now = 0.0;
uniform float shut = 0.0;             // 0: the whole table, 1: a round window
uniform float angle = 0.0;
uniform float water = 0.0;            // 0..1 how high
uniform float smear = 0.0;
void fragment() {
	vec2 p = UV * vec2(640.0, 360.0) - vec2(320.0, 180.0); float l = length(p); float rad = mix(400.0, 142.0, shut);
	float bend = shut * .22 * pow(clamp(l / rad, 0.0, 1.0), 3.0);                   // through thick glass
	vec3 c = vec3(0.0);
	for (int i = 0; i < 7; i++) {
		float a = angle - smear * float(i) * .035; mat2 r = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))); vec2 q = r * p * (1.0 + bend) * mix(1.0, 1.18, shut);
		vec2 uv = q / vec2(640.0, 360.0) + .5; c += texture(table, 1.0 - abs(1.0 - mod(uv, 2.0))).rgb; }
	c /= 7.0;
	float top = 150.0 - 215.0 * water + 9.0 * sin(p.x * .024 + now * 6.0) + 4.0 * sin(p.x * .07 - now * 9.0) + p.x * .22 * sin(now * 3.1) * water;
	float under = smoothstep(top - 1.5, top + 1.5, p.y) * step(.01, water); vec3 grey = vec3(.36, .46, .48); float foam = smoothstep(16.0, .0, abs(p.y - top)) * n3(vec3(p * .13, now * 2.0));
	c = mix(c, c * grey * 1.35 + grey * .10, under * .85) + foam * .55 * step(.01, water);
	c *= 1.0 - .55 * shut * smoothstep(rad * .62, rad, l);
	// rubber, chrome, and the front of the machine
	float d = l - rad; float px = .8; float body = smoothstep(-px, px, d);
	vec3 front = vec3(.70, .70, .66) * (.80 + .16 * n3(vec3(p * .02, 1.0))) * (1.0 - .25 * smoothstep(60.0, 0.0, d - 34.0));
	float w = atan(p.y, p.x); vec3 chrome = mix(vec3(.16, .18, .20), vec3(.88, .92, .94), pow(.5 + .5 * sin(w * 2.0 + 1.0 + d * .10), 2.0));
	vec3 out_ = d < 7.0 ? vec3(.035) : (d < 31.0 ? chrome : (d < 34.0 ? vec3(.06) : front));
	COLOR = vec4(mix(c, out_, body), 1.0) * COLOR;
}
