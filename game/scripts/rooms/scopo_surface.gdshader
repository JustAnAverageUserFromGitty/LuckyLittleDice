shader_type spatial;
render_mode cull_back;
#include "res://scripts/rooms/people_noise.gdshaderinc"
// What a neighbourhood and a hospital are made of, drawn from the place itself: no pictures, always sharp, fades with distance.
// 0 clapboard, 1 brick, 2 shingles, 3 concrete slabs, 4 asphalt, 5 painted wood, 6 lino tiles, 7 ceiling tiles, 8 plaster, 9 carpet, 10 floorboards, 11 bark, 12 wood chips, 13 lawn, 14 cloth, 15 damask wallpaper, 16 veneer, 17 hotel carpet, 18 small wall tiles, 19 brushed steel, 20 cabin laminate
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
// Paint that comes off: the wall in small plates, and each of them is there or it isn't.
// x: how far to the next plate. y: this one is gone. z: the next one is gone. w: how bad it is here
float bad_(vec2 at, float y0) { return n3(vec3(at * 1.15, 11.0)) * .62 + n3(vec3(at * 4.2, 5.0)) * .38 + .10 * smoothstep(.9, .1, y0) + (min(dirt, .75) - .55) * .38; }
vec4 plates(vec2 x, float size, float y0, vec2 range, float most) {
	vec2 c = floor(x), one = vec2(0.0), two = vec2(0.0); float d1 = 9.0, d2 = 9.0;
	for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) {
		vec2 k = c + vec2(float(i), float(j)); vec2 o = k + vec2(h3(vec3(k, 1.0)), h3(vec3(k, 2.0))) * .86 + .07;
		float d = distance(x, o); if (d < d1) { d2 = d1; two = one; d1 = d; one = o; } else if (d < d2) { d2 = d; two = o; } }
	float w1 = bad_(one / size, y0), w2 = bad_(two / size, y0);
	return vec4(d2 - d1, step(h3(vec3(floor(one * 7.0), 4.0)), smoothstep(range.x, range.y, w1) * most), step(h3(vec3(floor(two * 7.0), 4.0)), smoothstep(range.x, range.y, w2) * most), w1); }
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
		vec2 cq = q + vec2(n3(p * 9.0), n3(p * 9.0 + 7.0)) * .035 + vec2(n3(p * 60.0), n3(p * 60.0 + 7.0)) * .006;
		vec4 big_ = plates(cq * 17.0, 17.0, p.y, vec2(.585, .74), 1.0), few = plates(cq * 46.0 + 5.0, 46.0, p.y, vec2(.56, .70), .75);
		float aw = clamp(fwidth(cq.x) * 17.0 + fwidth(cq.y) * 17.0, .0, .5);
		float off1 = big_.y, off2 = few.y;
		float chip = max(off1, off2) * smoothstep(60.0, 20.0, far);
		// a crack only runs where paint meets paint
		float crack = (1.0 - smoothstep(.015, .04 + aw, big_.x)) * smoothstep(.57, .68, big_.w) * near * .6 * (1.0 - chip) * (1.0 - big_.z);
		vec3 bare = second * (.70 + .20 * small + .20 * n3(p * 210.0) + .12 * n3(p * 7.0));
		// the paint has a thickness: its shadow on the plaster, and a pale lip where it lifts
		float rim1 = (1.0 - smoothstep(.0, .20, big_.x)) * off1 * (1.0 - big_.z), rim2 = (1.0 - smoothstep(.0, .24, few.x)) * off2 * (1.0 - few.z) * (1.0 - off1);
		bare *= 1.0 - .50 * max(rim1, rim2) * near;
		c *= 1.0 + .20 * (1.0 - smoothstep(.0, .20, big_.x)) * big_.z * (1.0 - off1) * near;
		c = mix(c, bare, chip); c *= 1.0 - .62 * crack;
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
	else if (kind == 15) {
		// An old pattern: pointed ovals, each row half a step on, with a flower in every one. Shiny on dull, as it is printed.
		vec2 b = q / vec2(.30, .42); float px = max(fwidth(b.x), fwidth(b.y)); float show = smoothstep(.34, .06, px);
		vec2 f = vec2(fract(b.x) - .5, fract(b.y) - .5); float edge = abs(f.x) - .25 * (1.0 + cos(6.28318 * f.y)); if (edge > 0.0) f = vec2(abs(f.x) - .5, fract(b.y + .5) - .5);
		float frame = 1.0 - smoothstep(.030, .030 + .02 + px, abs(abs(edge) - .045)); vec2 k = f * vec2(.30, .42); k.x = abs(k.x);
		float a1 = atan(k.y, k.x), l = length(k); float petals = 1.0 - smoothstep(0.0, .003 + px * .3, l - .052 * (.62 + .38 * cos(a1 * 6.0)));
		vec2 lf = k - vec2(.036, -.078); lf = vec2(lf.x * .82 - lf.y * .57, lf.x * .57 + lf.y * .82); float leaf = 1.0 - smoothstep(0.0, .003 + px * .3, length(lf * vec2(1.0, 2.6)) - .040);
		vec2 tp = k - vec2(0.0, .092); float bud = 1.0 - smoothstep(0.0, .003 + px * .3, length(tp * vec2(1.9, 1.0)) - .030); float stem = (1.0 - smoothstep(.002, .004 + px * .3, k.x)) * step(-.12, k.y) * step(k.y, .07);
		float fig = clamp(max(max(petals, leaf), max(max(bud, stem), frame * .8)), 0.0, 1.0) * show; fig *= 1.0 - .8 * (1.0 - smoothstep(.007, .010 + px * .3, l)) * petals;
		float weave = n3(vec3(q * vec2(900.0, 260.0), 2.0)) * near; float seam = strip(q.x / .53, .004) * mid;
		c = mix(tone, second, fig * .85) * (.90 + .10 * weave + .12 * (big - .5)); c *= 1.0 - .30 * seam;
		float hands = smoothstep(.50, .80, n3(vec3(q * vec2(2.2, 5.0), 9.0))) * smoothstep(1.55, 1.0, p.y); c *= 1.0 - dirt * .55 * hands;
		c = mix(c, c * vec3(.70, .60, .48), dirt * smoothstep(.62, .80, n3(p * .8 + 5.0)) * smoothstep(1.5, 2.4, p.y));
		h = fig * .00035 + weave * .00010 - seam * .0004; r = mix(.86, .46, fig) - .10 * hands; s = .45; }
	else if (kind == 16) {
		// Two sheets of veneer, one the mirror of the other, under old lacquer.
		vec2 v = vec2(abs(q.x - floor(q.x / .9 + .5) * .9), q.y); float wv = n3(vec3(v.x * 6.0, v.y * .9, 3.0)); float ring = v.x * 34.0 + 9.0 * wv + 1.6 * v.y * v.y * (.4 + v.x); float gr = .5 + .5 * sin(ring * 3.0);
		float pore = n3(vec3(v.x * 620.0, v.y * 14.0, 1.0)) * near; c = mix(tone, second, .55 * gr * gr + .30 * pore) * (.92 + .16 * big);
		float rub = smoothstep(.62, .85, n3(vec3(q * vec2(3.0, 1.4), 4.0))); c *= 1.0 - dirt * .4 * rub; h = -pore * .00010; r = rough + .10 * pore + .14 * rub * n3(p * 40.0); s = .5; }
	else if (kind == 17) {
		// Cut pile with a net of diamonds and a small flower in each, trodden down along the middle.
		vec2 b = q / vec2(.24, .32); float px = max(fwidth(b.x), fwidth(b.y)); float show = smoothstep(.40, .08, px); vec2 e = vec2(b.x + b.y, b.x - b.y); vec2 f = abs(fract(e) - .5); float net = smoothstep(.435 - px, .455, max(f.x, f.y)); vec2 m = fract(e) - .5;
		float an = atan(m.y, m.x), l = length(m); float fl = 1.0 - smoothstep(0.0, .03 + px, l - .19 * (.66 + .34 * cos(an * 4.0))); float knot = smoothstep(.40, .43, min(f.x, f.y)); float pile = n3(p * 330.0) * near + .5 * (1.0 - near);
		vec3 gold = vec3(.36, .22, .085); c = mix(tone, second, fl * show); c = mix(c, gold, max(net * .42, knot * .8) * show); c *= (.52 + .80 * pile) * (.86 + .24 * big);
		h = pile * .0034; r = 1.0; s = .1; }
	else if (kind == 18) {
		vec2 b = q / .108; vec2 id = floor(b); vec2 f = min(fract(b), 1.0 - fract(b)) * .108; float d = min(f.x, f.y); float px = fwidth(q.x) + fwidth(q.y); float j = 1.0 - smoothstep(.0014, .0024 + px, d); float k = h3(vec3(id, 6.0));
		c = tone * (.92 + .10 * k + .06 * small); c = mix(c, c * vec3(.80, .74, .60), dirt * smoothstep(.50, .80, n3(p * 2.6)) * .8); c = mix(c, second * (.7 + .5 * n3(p * 12.0)), j * .8 * mid);
		h = -j * .0012 * mid + (sin(q.x * 40.0 + k * 9.0) * sin(q.y * 34.0 + k * 5.0)) * .00012 + smoothstep(.006, .0, d) * -.0004; r = mix(rough + .08 * small, .9, j); s = .5; }
	else if (kind == 19) {
		float st = n3(vec3(q.x * 9.0, q.y * 1100.0, 2.0)) * near + .5 * (1.0 - near); float finger = smoothstep(.56, .78, n3(p * 7.0)) * (.5 + .5 * small); c *= .86 + .20 * st; c *= 1.0 - .16 * finger; h = st * .00005; METALLIC = .30; r = rough + .10 * (st - .5) + .18 * finger; s = .5;
		float scr = smoothstep(.975, .995, n3(vec3(q.x * 5.0 + q.y * 30.0, q.y * 160.0 - q.x * 20.0, 3.0))) * near; c = mix(c, vec3(.75), scr * .35); }
	else if (kind == 20) {
		// Pressed plastic sheet: a grain like leather, thin threads printed on it, joints between the sheets, and thirty years of trolleys, hips and hands.
		float gr = n3(p * vec3(330.0, 300.0, 330.0)) * near; float px = fwidth(q.x); float th = strip(q.x / .021 + .16 * sin(q.y * 9.0), .16) * smoothstep(.016, .004, px);
		c *= .965 + .05 * gr + .04 * (big - .5); c = mix(c, second, th * .16); float joint = strip(q.x / .8 + .37, .0042) * mid; c *= 1.0 - .55 * joint;
		float low = smoothstep(1.05, .15, p.y); float streak = smoothstep(.66, .80, n3(vec3(q.x * 5.0, q.y * 46.0, 7.0))) * smoothstep(.5, .7, n3(vec3(q * vec2(2.2, 3.0), 3.0)));
		c = mix(c, vec3(.17, .17, .18), clamp(streak * low * .55 * (.4 + dirt), 0.0, 1.0)); c *= 1.0 - dirt * .30 * smoothstep(.52, .80, n3(p * vec3(3.0, 1.6, 3.0))) * mix(.4, 1.0, low); c = mix(c, c * vec3(.93, .87, .72), .5 * smoothstep(.40, .80, big));
		h = gr * .00022 - joint * .0010 - streak * low * .00008; r = rough - .10 * gr + .16 * streak; s = .45; }
	if (kind < 3 || kind == 5) c *= 1.0 - dirt * .45 * smoothstep(.9, .0, p.y) * (.4 + .6 * n3(p * 4.0));
	NORMAL = raised(VERTEX, NORMAL, h); ALBEDO = c; ROUGHNESS = clamp(r, .04, 1.0); SPECULAR = s;
	if (gloss > 0.0) { CLEARCOAT = gloss; CLEARCOAT_ROUGHNESS = .12; }
}
