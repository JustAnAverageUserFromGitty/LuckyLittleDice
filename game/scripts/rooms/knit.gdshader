shader_type spatial;
render_mode cull_disabled;
#include "res://scripts/rooms/people_noise.gdshaderinc"
// Hand-knitted wool. Every stitch is a V that sits in the one below it, and the stitches can be counted: they go round in whole numbers.
// own 0: a jumper, painted by where a point was on the first body (tools/build_people.py). own 1: a mitten, which keeps its own
// places: across, along, out of the back of the hand, in metres; UV2.y says whether it is the thumb.
uniform vec3 tone : source_color = vec3(.80, .56, .12);
uniform vec3 second : source_color = vec3(.90, .84, .72);
uniform int own = 0;
uniform vec2 gauge = vec2(.0092, .0068);      // one stitch: how wide, how tall
uniform float round_ = 34.0;                  // stitches in a round of the mitten
uniform float cuff = .062;                    // how far its ribbing goes
uniform float heart = 0.0;                    // 1: the cream heart on the back of the hand
uniform float wet = 0.0;                      // 0 dry, 1 dripping
uniform float low = .825;                      // the hem of the jumper, on the first body
varying vec3 p;
varying float thumb;
void vertex() { p = vec3(UV, UV2.x); thumb = UV2.y; }
const int HEART[8] = int[8](8, 28, 62, 127, 127, 127, 119, 34);        // from the point upwards, seven stitches wide
// The height of the yarn at q (stitches, rows): two legs that part on the way up.
float yarn(vec2 q) {
	vec2 c = floor(q), f = q - c; float ax = abs(f.x - .5), best = 0.0;
	for (int j = 0; j < 2; j++) {
		float y = f.y + float(j); float d = (ax - .055 - .30 * pow(clamp(y / 1.3, 0.0, 1.0), .75)) / .205;
		float h = sqrt(max(0.0, 1.0 - d * d)) * smoothstep(-.02, .22, y) * smoothstep(1.42, 1.05, y);
		best = max(best, (h + .07 * sin(6.283 * (y * 2.2 + d * .55)) * h) * (j == 0 ? 1.0 : .90));
	}
	return best;
}
void fragment() {
	vec2 q; float rib = 0.0, edge = 0.0; vec3 c = tone;
	if (own == 1) {
		float around = atan(p.x, p.z) / 6.2832 + .5, n = thumb > .5 ? 14.0 : round_;
		q = vec2(around * n, p.y / gauge.y);
		if (thumb < .5) rib = smoothstep(cuff + .003, cuff - .003, p.y);
		if (heart > .5 && thumb < .5 && p.z > 0.0) {
			ivec2 k = ivec2(int(floor(q.x - n * .5 + 3.5)), int(floor(q.y - (cuff + .034) / gauge.y)));
			if (k.x >= 0 && k.x < 7 && k.y >= 0 && k.y < 8 && ((HEART[k.y] >> k.x) & 1) == 1) c = second;
		}
		// two rounds of cream where the ribbing ends
		float row = floor(q.y - cuff / gauge.y);
		if (thumb < .5 && (row == 1.0 || row == 2.0)) c = second;
	} else {
		float s = p.x < 0.0 ? -1.0 : 1.0; vec3 a = vec3(p.x * s, p.yz), S = vec3(.176, 1.388, -.010), L = vec3(.279, 1.115, -.008), H = vec3(.376, .885, .064);
		if (a.x > .150 + (1.40 - a.y) * .21 && a.y < 1.42) {
			vec3 e = normalize(L - S), w = normalize(H - L); float u = dot(a - S, e), l1 = length(L - S); vec3 d = a - S - e * u, t = e;
			if (u > l1) { float v = dot(a - L, w); u = l1 + v; d = a - L - w * v; t = w; }
			vec3 x = normalize(cross(t, vec3(0, 0, 1))), z = cross(x, t);
			q = vec2((atan(dot(d, x), dot(d, z)) / 6.2832 + .5) * 38.0, -u / gauge.y);
			rib = smoothstep(.475, .485, u);
		} else {
			q = vec2((atan(p.x, p.z + .01) / 6.2832 + .5) * 128.0, p.y / gauge.y);
			rib = max(smoothstep(low + .062, low + .056, p.y), smoothstep(1.425, 1.435, p.y) * smoothstep(.12, .09, abs(p.x)));
		}
	}
	float px = max(fwidth(q.x) < .5 * 14.0 ? fwidth(q.x) : 0.0, fwidth(q.y)), sharp = 1.0 - smoothstep(.13, .34, px);
	// Two stitches knit, two purl. The purl ones lie at the bottom of the fold.
	float fold = smoothstep(-.25, .25, sin(q.x * 1.5708)), h = yarn(q);
	float size = own == 1 ? .0011 : .0015;
	float up = h * size * mix(1.0, mix(.45, 1.0, fold), rib) + rib * fold * size * 1.5;
	vec3 fine = own == 1 ? vec3(p.xy, p.z) * 1.5 : p;
	float fluff = n3(fine * 900.0), patch_ = n3(fine * 26.0);
	c *= mix(.80, mix(.42, 1.10, h), sharp) * mix(1.0, mix(.62, 1.06, fold), rib * mix(.6, 1.0, sharp));
	c *= (.92 + .16 * fluff) * (.90 + .18 * patch_);
	// Wet wool is darker and heavier, and shines a little where the water stands on it.
	float where = own == 1 ? .7 : .30 + .55 * smoothstep(1.10, 1.42, p.y) + .45 * smoothstep(low + .14, low, p.y);
	float soaked = wet * smoothstep(.30, 1.05, where + .45 * (n3(fine * 9.0) - .5) + .25 * (patch_ - .5));
	c *= mix(1.0, .60, soaked);
	NORMAL = raised(VERTEX, NORMAL, (up + fluff * .00012) * mix(.0, 1.0, sharp));
	ALBEDO = c * (FRONT_FACING ? 1.0 : .5); ROUGHNESS = mix(.96, .62, soaked); SPECULAR = mix(.15, .38, soaked); AO = mix(.75, mix(.35, 1.0, h), sharp); AO_LIGHT_AFFECT = .5;
	RIM = .22 * (1.0 - .6 * soaked); RIM_TINT = .85;
}
