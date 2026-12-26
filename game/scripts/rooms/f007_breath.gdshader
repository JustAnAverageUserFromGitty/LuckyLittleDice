shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_never;
#include "res://scripts/rooms/people_noise.gdshaderinc"
// Number three's window, from outside (F007): somebody has just breathed on it from in there, and knocked. Four knuckles are wiped clear in it.
uniform float much = 0.0;
varying vec2 q;
void vertex() { q = VERTEX.xy; }
void fragment() {
	float l = length(q * vec2(1.0, 1.15) - vec2(.0, .012)) + (n3(vec3(q * 30.0, 2.0)) - .5) * .03; float fog = smoothstep(.118, .055, l) * (.55 + .45 * n3(vec3(q * 90.0, 5.0)));
	for (int i = 0; i < 4; i++) { vec2 k = q - vec2(-.036 + .024 * float(i), .018 - .004 * float(i * i - 3 * i)); fog *= smoothstep(.0085, .0125, length(k * vec2(1.0, .82))); }
	// and from each of them a drop runs down
	for (int i = 0; i < 4; i++) { float x = -.036 + .024 * float(i); fog *= 1.0 - .8 * smoothstep(.0024, .0012, abs(q.x - x - .002 * sin(q.y * 90.0 + float(i)))) * step(q.y, .012) * step(-.030 - .016 * float((i * 7) % 4), q.y); }
	ALBEDO = vec3(.72, .77, .78); ALPHA = fog * much * .82; ROUGHNESS = .9; SPECULAR = .1;
}
