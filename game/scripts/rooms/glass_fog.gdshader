shader_type spatial;
render_mode cull_disabled, depth_draw_never, shadows_disabled;
// Greenhouse glass at dusk: breath and wet on the inside, rain on the outside. What stands close behind it keeps its edges, what is further off is only a tone.
#include "res://scripts/rooms/people_noise.gdshaderinc"
uniform sampler2D behind : hint_screen_texture, filter_linear_mipmap, repeat_disable;
uniform float rain = 0.0;          // 0 dry, 1 pouring
uniform float wet = .55;           // how fogged it is
uniform float clock = 0.0;
uniform vec3 night : source_color = vec3(.10, .13, .17);
instance uniform float jolt = 0.0;
instance uniform float clear = 0.0;       // 1: rain and hands have washed the breath off it
varying float pane;
void vertex() { pane = UV2.x; }

// drops that stay, in cells: x, y the way they bend the light, z how much of one is here
vec3 beads(vec2 p, float size, float many) {
	vec2 c = p / size, id = floor(c), f = fract(c) - .5;
	float a = h3(vec3(id, 3.0 + pane)), b = h3(vec3(id, 7.0 + pane));
	vec2 d = f - (vec2(a, b) - .5) * .6; d.y *= .86; float r = mix(.12, .34, h3(vec3(id, 11.0))) * step(h3(vec3(id, 19.0 + pane)), many);
	float k = smoothstep(r, r * .72, length(d)); return vec3(d / max(r, .01) * k, k);
}
// and drops that run: a head and the clean line behind it
vec3 runs(vec2 p, float size) {
	vec2 c = vec2(p.x / size, p.y); float col = floor(c.x), s = h3(vec3(col, pane, 5.0)); float speed = mix(.10, .55, h3(vec3(col, pane, 6.0)));
	float x = (fract(c.x) - .5) + .22 * sin(p.y * 23.0 + s * 40.0) * .6; float y = fract(p.y * .55 + clock * speed + s * 9.0);
	float head = smoothstep(.05, .0, length(vec2(x * size, y * 1.8 - .02)) * 7.0), tail = smoothstep(.16, .05, abs(x)) * smoothstep(1.0, .02, y) * step(.02, y);
	return vec3(x * tail * 2.0, head * -.6, max(head, tail * .7)) * step(s, .55);
}
void fragment() {
	vec2 p = UV; float low = 1.0 - UV2.y;                       // UV in metres on the pane, UV2.y from its foot to its top
	float far = length(VERTEX), near = smoothstep(5.0, 1.0, far);
	float cloud = n3(vec3(p * 2.1, pane * 3.7)) * .6 + n3(vec3(p * 7.0, pane)) * .4;
	float fog = clamp(wet * (.45 + .9 * cloud + .55 * low * low), 0.0, 1.0);
	vec3 a = beads(p, .021, .10 + .55 * cloud * cloud) * near + beads(p + 3.3, .0095, .12 + .5 * low * low) * near * .6; vec3 r = runs(p, .085) * rain + runs(p + 7.7, .05) * rain * .8;
	fog = clamp(fog - r.z * .8 - a.z * .20, 0.0, 1.0) * (1.0 - clear * (.80 + .20 * cloud));
	vec2 bend = a.xy * .009 + r.xy * .030 + (vec2(n3(vec3(p * 3.0, pane)), n3(vec3(p * 3.0, pane + 9.0))) - .5) * (.006 + .05 * jolt * sin(clock * 90.0));
	vec3 b = textureLod(behind, SCREEN_UV + bend, fog * 4.6).rgb;
	vec3 grime = mix(vec3(1.0), vec3(.62, .70, .60), .5 * smoothstep(.55, .85, n3(vec3(p * vec2(1.3, .7), pane + 2.0))) + .3 * smoothstep(.75, 1.0, low));
	ALBEDO = vec3(.60, .66, .70) * fog * .30 * grime; EMISSION = b * mix(.94, .66, fog) * grime + night * fog * .10;
	NORMAL = normalize(NORMAL + TANGENT * bend.x * 9.0 + BINORMAL * bend.y * 9.0); ROUGHNESS = mix(.06, .55, fog); SPECULAR = .5; ALPHA = 1.0;
}
