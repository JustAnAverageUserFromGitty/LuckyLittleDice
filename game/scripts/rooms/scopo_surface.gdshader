shader_type spatial;
render_mode cull_back;
#include "res://scripts/rooms/people_noise.gdshaderinc"
// What a neighbourhood and a hospital are made of, drawn from the place itself: no pictures, always sharp, fades with distance.
// 0 clapboard, 1 brick, 2 shingles, 3 concrete slabs, 4 asphalt, 5 painted wood, 6 lino tiles, 7 ceiling tiles, 8 plaster, 9 carpet, 10 floorboards, 11 bark, 12 wood chips, 13 lawn, 14 cloth
uniform int kind = 8;
uniform vec3 tone : source_color = vec3(.8);
uniform vec3 second : source_color = vec3(.5);
uniform float scale = 1.0;
uniform float rough = .8;
uniform float gloss = 0.0;
uniform float dirt = .3;
uniform bool still = false;          // true: glued to a thing that moves
varying vec3 p;
varying vec3 g;
void vertex() { p = still ? VERTEX : (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; g = still ? NORMAL : normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); }
float line_(float x, float w) { float f = abs(fract(x) - .5) * 2.0; float a = fwidth(x) * 2.0; return smoothstep(1.0 - w - a, 1.0 - w * .4 + a * .2, f); }
// how much of this pixel lies in the lowest w of each unit of x: a thin line that never breaks up, however far away
float strip(float x, float w) { float a = max(fwidth(x), .0005); vec2 e = vec2(x + a * .5, x - a * .5); e = floor(e) * w + min(fract(e), vec2(w)); return clamp((e.x - e.y) / a, 0.0, 1.0); }
void fragment() {
	vec3 a = abs(g); vec2 q = a.y > max(a.x, a.z) ? p.xz : (a.x > a.z ? vec2(p.z, p.y) : vec2(p.x, p.y)); q *= scale;
	float far = length(VERTEX), near = smoothstep(16.0, 2.0, far), mid = smoothstep(50.0, 10.0, far); vec3 c = tone; float h = 0.0, r = rough, s = .4;
	float big = n3(p * .9) * .6 + n3(p * 3.1) * .4, small = n3(p * 23.0);
	if (kind == 0) { float y = q.y / .13, f = fract(y); h = (1.0 - f) * .010 * clamp(1.0 - fwidth(y) * 14.0, 0.0, 1.0); c *= 1.0 - .50 * strip(y, .10); c *= .95 + .08 * h3(vec3(floor(y), floor(q.x / 3.2 + h3(vec3(floor(y))) * 7.0), 1.0)); h += n3(vec3(q.x * 6.0, q.y * 120.0, 2.0)) * .0004 * near; }
	else if (kind == 1) { float row = floor(q.y / .075); vec2 b = vec2(q.x / .215 + mod(row, 2.0) * .5, q.y / .075); vec2 id = floor(b); vec2 f = abs(fract(b) - .5) * 2.0; float m = max(smoothstep(.90, .97, f.x), smoothstep(.74, .90, f.y)); float k = h3(vec3(id, 4.0)); c = mix(tone * mix(.62, 1.28, k), second, step(.93, h3(vec3(id, 9.0))) * .6); c *= .85 + .3 * n3(p * 60.0); c = mix(c, vec3(.56, .53, .49), m * mix(.5, 1.0, mid)); h = (1.0 - m) * .006 + n3(p * 90.0) * .0012 * near; r = .93; }
	else if (kind == 2) { float row = floor(q.y / .14); vec2 b = vec2(q.x / .30 + h3(vec3(row)) * 5.0, q.y / .14); vec2 id = floor(b); float f = fract(b.y); c = tone * mix(.68, 1.22, h3(vec3(id, 2.0))) * (.85 + .3 * n3(p * 90.0)); c *= mix(1.0, .5, max(strip(b.y, .10), smoothstep(.95, .99, abs(fract(b.x) - .5) * 2.0) * mid)); h = (1.0 - f) * .008 * clamp(1.0 - fwidth(b.y) * 14.0, 0.0, 1.0); r = .96; }
	else if (kind == 3) { c *= .84 + .22 * big + .10 * small; float j = max(line_(q.x / 1.5, .014), line_(q.y / 1.5, .014)); c *= 1.0 - .55 * j; h = -j * .006 + n3(p * 140.0) * .0009 * near; c *= 1.0 - dirt * .5 * smoothstep(.55, .8, n3(p * 1.7)); r = .92; }
	else if (kind == 4) { float st = n3(p * 170.0) * near + .5 * (1.0 - near); c = tone * (.72 + .5 * st) * (.86 + .26 * big); float crack = 1.0 - smoothstep(.0, .012, abs(n3(p * 1.3) - .5)); c *= 1.0 - .45 * crack * step(.62, n3(p * .5)); h = st * .0024; r = .90; }
	else if (kind == 8 && dirt > .3) {
		// old plaster under paint: rolled on in strokes, settled, cracked, chipped at the edges of the cracks, dark where hands and coats went by
		c *= .84 + .24 * big;
		float stroke = n3(vec3(q.x * 7.0 + n3(p * 2.0) * 3.0, q.y * 22.0, 3.0)); c *= .95 + .10 * stroke;
		vec2 cq = q * 1.5 + vec2(n3(p * 4.0), n3(p * 3.3 + 7.0)) * .8;
		float line = abs(n3(vec3(cq, 5.0)) - .5), px = fwidth(cq.x) + fwidth(cq.y), where = smoothstep(.50, .66, n3(p * .8 + 11.0));
		float crack = (1.0 - smoothstep(.0, .0022 + px * .35, line)) * where * .8;
		float chip = smoothstep(.640, .648, n3(p * 9.0 + 3.0) * .7 + n3(p * 31.0) * .3) * where;
		c = mix(c, second * (.8 + .4 * small), chip); c *= 1.0 - .62 * crack;
		c *= 1.0 - dirt * .35 * smoothstep(.45, .8, n3(vec3(q.x * 1.3, q.y * 5.0, 8.0))) * smoothstep(1.7, .5, abs(p.y - .9));
		h = stroke * .0016 * near + n3(p * 120.0) * .0006 * near - crack * .002 - chip * .0022; r = mix(.80, .95, chip); }
	else if (kind == 5) { c *= .95 + .06 * small; h = n3(vec3(q.x * 5.0, q.y * 5.0, 1.0)) * .0008 + n3(p * 130.0) * .0002 * near; }
	else if (kind == 6) { vec2 b = q / .61; float j = max(line_(b.x, .006), line_(b.y, .006)) * mid; c = mix(tone, second, .30 * smoothstep(.45, .75, n3(p * 34.0)) * near + .10 * h3(vec3(floor(b), 1.0))); c *= 1.0 - .35 * j; r = rough + .16 * n3(p * vec3(2.6, 1.0, 2.6)) + .05 * small; h = n3(p * 5.0) * .0010; s = .5; }
	else if (kind == 7) { vec2 b = q / .61; float j = max(line_(b.x, .05), line_(b.y, .05)); float hole = smoothstep(.62, .72, n3(vec3(q * 95.0, 3.0))) * near; c = mix(tone * (1.0 - .35 * hole), vec3(.80, .81, .80), j); c *= 1.0 - dirt * smoothstep(.70, .86, n3(p * .8 + 7.0)) * vec3(.2, .32, .5); h = -hole * .0014 + j * .006; r = .96; }
	else if (kind == 8) { c *= .96 + .05 * big; h = n3(p * 44.0) * .0007 * near; c *= 1.0 - dirt * .28 * smoothstep(.62, .85, n3(p * 1.3)); }
	else if (kind == 9) { float f = n3(p * 310.0) * near + .5 * (1.0 - near); c *= .70 + .55 * f; c *= .92 + .14 * big; h = f * .0030; r = 1.0; s = .1; }
	else if (kind == 10) { float b = q.x / .095; float id = floor(b), len = q.y / 1.4 + h3(vec3(id)) * 9.0; float k = h3(vec3(id, floor(len), 3.0)); float grain = n3(vec3(q.x * 90.0, q.y * 3.0, k * 40.0)); c = mix(tone, second, .28 * k + .42 * grain); float j = max(line_(b, .03), line_(len, .004)) * mid; c *= 1.0 - .6 * j; h = -j * .0016 + grain * .0002; r = rough + .14 * grain; s = .5; }
	else if (kind == 11) { float b = n3(vec3(p.x * 26.0, p.y * 3.6, p.z * 26.0)); c = mix(tone * .55, second, b); h = b * .014; r = 1.0; }
	else if (kind == 12) { float b = n3(vec3(q * 24.0, 1.0)), d = n3(vec3(q.yx * vec2(50.0, 14.0), 6.0)); c = mix(tone * .55, second, b * .6 + d * .5) * (.85 + .3 * big); h = (b + d) * .010 * mid; r = 1.0; }
	else if (kind == 13) { float b = n3(p * 60.0) * near + .5 * (1.0 - near); float worn = smoothstep(.62, .80, n3(p * .55)); c = mix(tone, second, .55 * b + .35 * big) * (.80 + .34 * b); c = mix(c, vec3(.27, .25, .10), worn * .35); float mown = step(.5, fract(p.x / 1.1)) * .05; c *= .97 + mown; h = b * .012 * near; r = 1.0; s = .15; }
	else if (kind == 14) { float w = sin(q.x * 1700.0) * sin(q.y * 1700.0); h = w * .00004 * near + n3(p * 26.0) * .0011; c *= .9 + .14 * big; r = .95; s = .2; }
	if (kind < 3 || kind == 5) c *= 1.0 - dirt * .45 * smoothstep(.9, .0, p.y) * (.4 + .6 * n3(p * 4.0));
	NORMAL = raised(VERTEX, NORMAL, h); ALBEDO = c; ROUGHNESS = clamp(r, .04, 1.0); SPECULAR = s;
	if (gloss > 0.0) { CLEARCOAT = gloss; CLEARCOAT_ROUGHNESS = .12; }
}
