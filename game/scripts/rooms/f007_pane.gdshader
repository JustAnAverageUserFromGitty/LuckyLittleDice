shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://scripts/rooms/people_noise.gdshaderinc"
// The last thing he sees (F007): the round window, from inside. Steam and drops on it, the room behind it only as light, and two people as dark places in it.
uniform float lit = 0.0;              // the lamps out there
uniform vec2 who = vec2(-.05, .06);   // where the two of them stand
uniform float there = 0.0;            // how clearly they can be seen
uniform float bends = 0.0;            // one of them bends down to it
uniform float note = 1.0;             // the sheet that is stuck over it
varying vec2 q;
void vertex() { q = VERTEX.xy; }
float body(vec2 p, float x, float big) { p = (p - vec2(x, .0)) / big; float head = length(p - vec2(0.0, .062)) - .022, trunk = max(abs(p.x) - .042 + max(p.y - .02, 0.0) * 1.2, p.y - .036); return 1.0 - smoothstep(-.012, .024, min(head, trunk)); }
void fragment() {
	float steam = n3(vec3(q * 38.0, 1.0)) * .5 + n3(vec3(q * 9.0, 2.0)) * .5; vec2 c = q * 170.0; vec2 id = floor(c); float h = h3(vec3(id, 5.0));
	vec2 f = fract(c) - .5 - (vec2(h3(vec3(id, 6.0)), h3(vec3(id, 7.0))) - .5) * .4; float drop = step(.70, h) * (1.0 - smoothstep(.12, .30, length(f)));
	float runs = smoothstep(.70, .78, n3(vec3(q.x * 120.0, q.y * 5.0, 9.0))) * .5;
	vec2 p = q + (vec2(n3(vec3(q * 60.0, 3.0)), n3(vec3(q * 60.0, 4.0))) - .5) * .014; vec3 light = mix(vec3(.62, .70, .58), vec3(.80, .86, .74), smoothstep(-.1, .16, p.y)) * (.55 + .5 * steam);
	float a = max(body(p, who.x, 1.0 + bends * 1.3), body(p, who.y, .92)); light *= 1.0 - .80 * a * there; light += drop * .25 - runs * .18;
	float paper = note * step(q.y, .052 + .004 * sin(q.x * 30.0)) * step(abs(q.x), .135); vec3 sheet_ = vec3(.74, .66, .48) * (.42 + .16 * n3(vec3(q * 24.0, 8.0))) * (1.0 - .62 * a * there); light = mix(light, sheet_, paper);
	ALBEDO = light * lit; }
