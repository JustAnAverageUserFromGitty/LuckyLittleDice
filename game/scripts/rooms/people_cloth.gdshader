shader_type spatial;
render_mode cull_disabled;
#include "res://scripts/rooms/people_noise.gdshaderinc"
// weave: 0 jersey, 1 cotton shirt, 2 denim, 3 wool, 4 leather. pattern: 0 plain, 1 stripes across, 2 stripes down, 3 checks, 4 small flowers, 5 small dots
uniform vec3 tone : source_color = vec3(.3, .35, .4);
uniform vec3 second : source_color = vec3(.9);
uniform int weave = 0;
uniform int pattern = 0;
uniform float grid = .02;
uniform float worn = .3;
uniform float buttons = 0.0;
uniform float stain = 0.0;          // what ran down his chin (maw.gd)
varying vec3 p;
void vertex() { p = vec3(UV, UV2.x); }
void fragment() {
	vec3 n = NORMAL * (FRONT_FACING ? 1.0 : 1.0); vec3 g = normalize(cross(dFdx(p), dFdy(p)) + 1e-9); g = abs(g);
	vec2 at = g.z > max(g.x, g.y) ? p.xy : (g.x > g.y ? p.zy : p.xz); vec3 c = tone; float far = length(VERTEX), near = smoothstep(3.0, .7, far), h = 0.0, rough = .9;
	if (pattern == 1) c = mix(tone, second, smoothstep(.45, .55, abs(fract(p.y / grid) - .5) * 2.0));
	else if (pattern == 2) c = mix(tone, second, smoothstep(.62, .70, abs(fract(at.x / grid) - .5) * 2.0));
	else if (pattern == 3) { float a = smoothstep(.45, .55, abs(fract(at.x / grid) - .5) * 2.0), b = smoothstep(.45, .55, abs(fract(p.y / grid) - .5) * 2.0); c = mix(tone, second, (a + b) * .5); }
	else if (pattern == 4 || pattern == 5) {
		vec2 cell = floor(at / grid), f = fract(at / grid) - .5; float r = h3(vec3(cell, 3.0)); f += (vec2(r, h3(vec3(cell, 8.0))) - .5) * .45; float a = atan(f.y, f.x), l = length(f);
		float petal = pattern == 4 ? smoothstep(.02, -.02, l - .22 - .07 * cos(a * 5.0 + r * 6.0)) : smoothstep(.02, -.02, l - .13); c = mix(c, second * mix(.8, 1.1, r), petal * step(.25, r)); if (pattern == 4) c = mix(c, vec3(.85, .65, .2), smoothstep(.08, .05, l) * step(.25, r));
	}
	vec2 k = at * (weave == 2 ? 1500.0 : weave == 3 ? 700.0 : 1900.0);
	if (weave == 2) { float twill = sin(k.x + k.y); c = mix(c, vec3(.72, .77, .82), (smoothstep(.55, 1.0, twill) * .16) * near); float leg = smoothstep(.92, .75, p.y); c = mix(c, c * 1.55 + .03, worn * leg * n3(vec3(p.xy * vec2(26.0, 9.0), p.z * 26.0)) * .75); h = twill * .00006 * near; }
	else if (weave == 3) { h = (sin(k.x) * sin(k.y * .6 + 1.2 * sin(k.x))) * .00022 * near; c *= .92 + .16 * n3(p * 600.0) * near; }
	else if (weave < 2) h = sin(k.x) * sin(k.y) * .00003 * near;
	else { rough = .42; h = n3(p * 420.0) * .00016 * near; c = mix(c, vec3(.055, .05, .045), smoothstep(.010, .002, p.y)); c = mix(c, c * .6 + .04, smoothstep(.03, .008, p.y) * n3(p * 60.0)); }
	if (weave < 4) h += (n3(p * vec3(34.0, 58.0, 34.0)) * .0016 + n3(p * vec3(80.0, 120.0, 80.0)) * .0006) * .8;
	c *= .93 + .12 * n3(p * 11.0);
	if (buttons > .5 && p.z > .02 && abs(p.x) < .02) { float s = smoothstep(.0012, .0, abs(p.x - .014)); c *= 1.0 - .35 * s; vec2 b = vec2(p.x, (fract(p.y / .085) - .5) * .085); float l = length(b); c = mix(c, vec3(.82, .80, .74), smoothstep(.0052, .0046, l) * step(p.y, 1.42)); h += smoothstep(.0056, .0040, l) * .0010; }
	if (stain > 0.0 && p.z > .02) {
		float down = 1.42 - p.y, r = n3(vec3(p.x * 60.0, p.y * 7.0, 2.0)) * .7 + n3(p * 38.0) * .5;
		float s = smoothstep(.42, .62, r + .30 * smoothstep(.16, .0, down) - .9 * max(0.0, down - .12)) * smoothstep(.10, .045, abs(p.x) + .06 * n3(p * 20.0)) * step(0.0, down) * stain;
		c = mix(c, vec3(.13, .006, .006), s * .9);
		rough = mix(rough, .35, s);
	}
	NORMAL = raised(VERTEX, n, h); ALBEDO = c * (FRONT_FACING ? 1.0 : .55); ROUGHNESS = rough; SPECULAR = weave == 4 ? .5 : .22; RIM = weave == 4 ? 0.0 : .10; RIM_TINT = .7;
}
