shader_type spatial;
render_mode cull_disabled;
#include "res://scripts/rooms/people_noise.gdshaderinc"
#include "res://scripts/rooms/people_real.gdshaderinc"
// weave: 0 jersey, 1 cotton shirt, 2 denim, 3 wool, 4 leather, 5 a shoe (tools/build_shoes.py says where every point of it is).
// pattern: 0 plain, 1 stripes across, 2 stripes down, 3 checks, 4 small flowers, 5 small dots
uniform vec3 tone : source_color = vec3(.3, .35, .4);
uniform vec3 second : source_color = vec3(.9);
uniform int weave = 0;
uniform int pattern = 0;
uniform float grid = .02;
uniform float worn = .3;
uniform float buttons = 0.0;
uniform int cut = 0;                // a shoe: 0 laced leather, 1 trainer, 2 loafer, 3 child's shoe with a strap
uniform float stain = 0.0;          // what ran down his chin (maw.gd)
varying vec3 p;
varying float of;                   // which part of a shoe: 0 upper, 1 sole, 2 laces, 3 lining
void vertex() { p = vec3(UV, UV2.x); of = UV2.y; }
// A seam: how near it is (0..1) and how far along it. x: distance in metres, y: length along it.
float seam(float d, float wide) { return smoothstep(wide, wide * .3, abs(d)); }
float stitch(float d, float along) { return smoothstep(.0009, .0004, abs(d)) * smoothstep(.30, .42, abs(fract(along * 330.0) - .5)); }
void shoe(vec3 q, float near, inout vec3 c, inout float h, inout float rough) {
	float w = q.x - .003, y = q.y, u = q.z, n = n3(q * 60.0), fine = n3(q * 420.0);
	if (of < .5) {
		float crease = smoothstep(.088, .105, u) * smoothstep(.150, .128, u) * smoothstep(.022, .045, y), fold = sin(u * 620.0 + w * w * 9000.0 + 3.0 * n3(vec3(w * 90.0, 2.0, u * 60.0)));
		h = -.00035 * crease * smoothstep(.35, 1.0, fold); rough = .36 + .16 * n; h += fine * .00008 * near;
		float edge = 0.0, thread = 0.0;
		if (cut == 0) {
			float f = u > .112 ? length(vec2(w, (u - .112) * 1.3)) - .019 : abs(w) - .019; edge = seam(f, .0010) * step(u, .14); thread = stitch(f - .0032, u + abs(w)) * step(u, .14);
			float cap = u - .168 + w * w * 5.0; edge = max(edge, seam(cap, .0010)); thread = max(thread, stitch(cap + .0030, w));
			float back = u + .012 - (y - .03) * .35; edge = max(edge, seam(back, .0009)); thread = max(thread, stitch(back + .0030, y));
			float gap = step(u, .112) * step(.035, u) * smoothstep(.0050, .0030, abs(w)); c *= 1.0 - .55 * gap; h -= .0012 * gap;
			rough -= .10 * smoothstep(.15, .19, u);
		} else if (cut == 1) {
			float knit = sin(q.x * 2300.0) * sin((q.z + q.y) * 2300.0), f = u > .118 ? length(vec2(w, (u - .118) * 1.3)) - .021 : abs(w) - .021, guard = u - .172 + w * w * 4.0 + (y - .03) * .7, heel = -(u + .010) + (y - .03) * .45, band = abs(u - .062 + (y - .06) * .55) - .013;
			float laid = max(max(smoothstep(.0008, -.0008, f) * step(u, .15), smoothstep(-.0008, .0008, guard)), smoothstep(-.0008, .0008, heel)), sideways = smoothstep(.026, .030, abs(w)) * smoothstep(.0008, -.0008, band);
			rough = .86; h += knit * .00010 * near * (1.0 - laid); c *= mix(.90 + .12 * knit * near, .80, laid); c = mix(c, c * .55 + .06, sideways); h += .0008 * max(laid, sideways);
			thread = max(stitch(f + .0030, u + abs(w)) * step(u, .15), max(stitch(guard - .0030, w), stitch(heel - .0030, y)));
			float gap = step(u, .120) * step(.035, u) * smoothstep(.0085, .0065, abs(w)); c *= 1.0 - .28 * gap; h -= .0016 * gap;
		} else if (cut == 2) {
			float f = length(vec2(w / .030, (u - .098) / .082)) - 1.0, on = smoothstep(.085, .100, u); edge = seam(f * .028, .0016) * on; h += .0011 * edge; thread = stitch(f * .028 - .0002, u + abs(w) * .7) * on; edge *= .45;
			float strap = abs(u - .122 + w * w * 6.0) - .0085, over = smoothstep(.0006, -.0006, strap) * smoothstep(.022, .030, y); h += .0011 * over; c *= 1.0 - .10 * over; edge = max(edge, seam(strap, .0008) * smoothstep(.022, .030, y));
		} else { edge = seam(u + .012 - (y - .03) * .3, .0009); rough = .20 + .14 * n; }
		c *= 1.0 - .55 * edge; h -= .0004 * edge * (cut == 2 ? 0.0 : 1.0); c = mix(c, c * 1.5 + .05, thread * .7 * near);
		c = mix(c, vec3(.17, .145, .115), smoothstep(.034, .016, y) * (.18 + .45 * n) * (cut == 3 ? .5 : 1.0)); rough = mix(rough, .85, smoothstep(.030, .014, y) * .6);
	} else if (of < 1.5) {
		if (cut == 1) {
			c = vec3(.74, .725, .68) * (.93 + .1 * n); float line = max(seam(y - .0115, .0010), seam(y - .0065, .0008)); c *= 1.0 - .45 * line; h = -.0006 * line; rough = .74;
			c = mix(c, vec3(.27, .24, .20), clamp(smoothstep(.013, .002, y) * (.35 + .8 * n) + .25 * smoothstep(.55, .85, n3(q * 26.0)), 0.0, .85));
		} else { c = mix(vec3(.030, .024, .019), tone * .22, .4); rough = .55; float lift = fract(y / .0052); h = -.00016 * smoothstep(.12, .0, min(lift, 1.0 - lift)) * step(u, .02); c = mix(c, vec3(.15, .13, .10), smoothstep(.010, .0, y) * (.25 + .55 * n)); }
	} else if (of < 2.5) { c = cut == 1 ? vec3(.70, .69, .65) : tone * .42 + .008; rough = .92; h = sin((q.x + q.z) * 3400.0) * sin((q.x - q.z) * 3400.0) * .00008 * near; c *= .85 + .2 * n; }
	else { c = cut == 1 ? vec3(.24, .25, .27) : vec3(.33, .24, .155); c *= .8 + .3 * n; rough = .88; }
}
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
	else if (weave < 4) h = 0.0;
	else if (weave == 5) shoe(p, near, c, h, rough);
	else { rough = .42; h = n3(p * 420.0) * .00016 * near; c = mix(c, vec3(.055, .05, .045), smoothstep(.010, .002, p.y)); c = mix(c, c * .6 + .04, smoothstep(.03, .008, p.y) * n3(p * 60.0)); }
	if (weave < 4) h += (n3(p * vec3(34.0, 58.0, 34.0)) * .0016 + n3(p * vec3(80.0, 120.0, 80.0)) * .0006) * .22;       // the big folds are in the cloth itself (tools/build_folds.py)
	c *= .93 + .12 * n3(p * 11.0);
	if (buttons > .5 && p.z > .02 && abs(p.x) < .02) { float s = smoothstep(.0012, .0, abs(p.x - .014)); c *= 1.0 - .35 * s; vec2 b = vec2(p.x, (fract(p.y / .085) - .5) * .085); float l = length(b); c = mix(c, vec3(.82, .80, .74), smoothstep(.0052, .0046, l) * step(p.y, 1.42)); h += smoothstep(.0056, .0040, l) * .0010; }
	if (stain > 0.0 && p.z > .02) {
		float down = 1.42 - p.y, r = n3(vec3(p.x * 60.0, p.y * 7.0, 2.0)) * .7 + n3(p * 38.0) * .5;
		float s = smoothstep(.42, .62, r + .30 * smoothstep(.16, .0, down) - .9 * max(0.0, down - .12)) * smoothstep(.10, .045, abs(p.x) + .06 * n3(p * 20.0)) * step(0.0, down) * stain;
		c = mix(c, vec3(.13, .006, .006), s * .9);
		rough = mix(rough, .35, s);
	}
	NORMAL = raised(VERTEX, n, h);
	if (weave < 4) {
		float size = weave == 3 ? 3.2 : weave == 2 ? 4.5 : 5.5; vec2 w = at * size;
		c *= .5 + texture(cloth_d, w).r; NORMAL = woven(NORMAL, VERTEX, w, texture(cloth_n, w).rgb, weave == 3 ? 1.7 : 2.2);
		// where it has been worn it is lighter, and along an edge a little dirty
		c = mix(c, c * 1.16 + .006, smoothstep(.50, .75, n3(p * vec3(7.0, 5.0, 7.0))) * worn);
	}
	ALBEDO = c * (FRONT_FACING ? 1.0 : .55); ROUGHNESS = rough; SPECULAR = weave >= 4 ? .5 : .22; RIM = weave >= 4 ? 0.0 : .10; RIM_TINT = .7;
}
