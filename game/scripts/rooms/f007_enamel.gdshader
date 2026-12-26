shader_type spatial;
#include "res://scripts/rooms/people_noise.gdshaderinc"
// White enamel that has stood in a cellar for twenty years (F007): yellowed, chipped at the edges, rust running down, grease where hands go.
// kind 0: the row of washers, all in one mesh, in the room's own metres. 1: the one that can walk, in its own. 2: anything else.
uniform int kind = 0;
uniform vec3 tone : source_color = vec3(.79, .78, .72);
varying vec3 v;
varying vec3 g;
void vertex() { v = VERTEX; g = NORMAL; }
void fragment() {
	vec3 p = v; float no = 7.0; vec3 a = abs(g);
	if (kind == 0) { no = round((-1.6 - v.z) / .8); p = vec3(-(v.z + 1.6 + .8 * no), v.y - .12, v.x + 3.0); a = abs(vec3(g.z, g.y, g.x)); }
	else if (kind == 1) p = v;
	float front = kind < 2 ? step(.5, a.z) : 0.0; vec3 s = p + vec3(no * 3.7, 0.0, no * 1.3);
	float big = n3(s * 2.3), mid = n3(s * 9.0), fine = n3(s * 60.0);
	vec3 c = tone * mix(vec3(1.0), vec3(.93, .88, .75), smoothstep(.35, .85, big) * .6); c *= .90 + .14 * mid;
	float rough = .30 + .22 * mid;
	// dirt that has been wiped at but never off: more of it low down
	float low = smoothstep(.34, .0, p.y); c = mix(c, vec3(.25, .22, .16), low * .55 * smoothstep(.25, .75, mid * .6 + fine * .4)); rough += low * .3;
	// rust: it starts at the edges and the feet, and runs
	float edge = kind < 2 ? max(max(smoothstep(.326, .339, abs(p.x)) * step(a.x, .5), smoothstep(.030, .0, p.y)), smoothstep(.300, .318, abs(p.z)) * step(a.z, .5) * .9) : smoothstep(.10, .0, p.y);
	float chip = smoothstep(.72, .76, n3(s * vec3(70.0, 90.0, 70.0)) * .45 + mid * .25 + edge * .24 + (big - .5) * .22);
	float run = smoothstep(.66, .90, n3(vec3((a.x > .5 ? s.z : s.x) * 34.0, s.y * 1.1, no * 5.0 + 2.0))) * smoothstep(.9, .1, p.y + .25 * big) * (1.0 - step(.5, a.y));
	vec3 rust = mix(vec3(.20, .125, .075), vec3(.40, .27, .16), fine);
	c = mix(c, c * vec3(.68, .54, .38), run * .5);
	if (front > .5) {
		// what the soap drawer has let down over the years, and what comes out under the round door
		float d = smoothstep(.095, .06, abs(p.x + .22)) * smoothstep(.77, .74, p.y) * smoothstep(.35, .76, p.y) * smoothstep(.35, .7, n3(vec3(s.x * 60.0, s.y * 2.5, 3.0))); c = mix(c, vec3(.70, .74, .74), d * .5);
		float u = smoothstep(.13, .05, abs(p.x)) * smoothstep(.24, .20, p.y) * smoothstep(.42, .75, n3(vec3(s.x * 45.0, s.y * 1.6, 8.0))); c = mix(c, rust * 1.15, u * .8);
		// hands
		float h = smoothstep(.13, .02, length((p.xy - vec2(.245, .46)) * vec2(1.0, .8))) * (.4 + .6 * mid); c = mix(c, c * vec3(.42, .39, .32), h * .85); rough = mix(rough, .22, h);
		// the plate with the programmes: a blue head and lines nobody has read for years
		if (p.z > .318 && abs(p.x + .22) < .085 && abs(p.y - .83) < .045) {
			vec2 q = (p.xy - vec2(-.305, .785)) / vec2(.17, .09); float row = floor(q.y * 9.0); float ink = step(.05, q.x) * step(.12, h3(vec3(floor(q.x * 46.0), row, 1.0))) * step(q.x, .52 + .4 * h3(vec3(row, 5.0, 2.0))) * step(.30, fract(q.y * 9.0)) * step(fract(q.y * 9.0), .72) * step(1.0, row) * step(row, 6.0);
			c = mix(c * 1.03, vec3(.10, .14, .20), ink * .75); if (row >= 7.0) c = vec3(.07, .15, .27) * (.8 + .3 * mid); chip *= .3; }
	}
	c = mix(c, rust, chip); rough = mix(rough, .92, chip);
	// scratches
	float l = smoothstep(.93, .97, n3(vec3(s.x * 9.0 + s.y * 70.0, s.y * 11.0 - s.x * 4.0, s.z * 9.0 + 4.0))); c = mix(c, c * .72, l * .6);
	ALBEDO = c * c * 1.12; ROUGHNESS = clamp(rough, .1, 1.0); SPECULAR = .45;
}
