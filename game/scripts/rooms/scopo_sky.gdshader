shader_type sky;
#include "res://scripts/rooms/people_noise_sky.gdshaderinc"
uniform float haze = .35;
float puff(vec2 q) { float s = 0.0, a = .5; for (int i = 0; i < 6; i++) { s += a * n3s(vec3(q, float(i) * 3.0)); q = q * 2.03 + 7.1; a *= .5; } return s; }
void sky() {
	float up = clamp(EYEDIR.y, 0.0, 1.0); vec3 c = mix(vec3(.55, .70, .86), vec3(.13, .32, .68), pow(up, .55)); c = mix(vec3(.80, .85, .88), c, smoothstep(.0, .22 * (1.0 + haze), up));
	float sun = max(dot(EYEDIR, LIGHT0_DIRECTION), 0.0);
	if (EYEDIR.y > .015) { vec2 q = EYEDIR.xz / (EYEDIR.y + .10) * .85 + vec2(TIME * .0030, 0.0); float d = puff(q), l = puff(q + LIGHT0_DIRECTION.xz * .10); float m = smoothstep(.50, .68, d) * smoothstep(.015, .16, EYEDIR.y); vec3 w = mix(vec3(.62, .68, .77), vec3(1.0, .985, .95), smoothstep(-.03, .07, d - l + .02)); c = mix(c, w * 1.05, m * .92); }
	c += vec3(1.0, .92, .75) * (pow(sun, 900.0) * 14.0 + pow(sun, 24.0) * .16); if (EYEDIR.y < 0.0) c = mix(c, vec3(.32, .36, .26), smoothstep(.0, -.10, EYEDIR.y));
	COLOR = c;
}
