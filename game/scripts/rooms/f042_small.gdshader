shader_type spatial;
render_mode cull_disabled, diffuse_burley;
// The small ones, many at once. UV x: which leg, y: how far out along it. INSTANCE_CUSTOM x: which one, y: how far it has gone (in steps), z: how dark, w: 1 it feels about
#include "res://scripts/rooms/people_noise.gdshaderinc"
varying vec3 p; varying float who;
void vertex() {
	p = VERTEX; who = INSTANCE_CUSTOM.z; if (UV.y > .001 && UV.x > 0.0) {
		float leg = floor(UV.x * 8.0), pair = floor(leg * .5), side = mod(leg, 2.0); float ph = fract(INSTANCE_CUSTOM.y + .5 * mod(pair + side, 2.0) + .06 * pair + INSTANCE_CUSTOM.x) * 6.2832;
		float k = UV.y * UV.y; VERTEX.z += cos(ph) * .42 * k; VERTEX.y += max(0.0, sin(ph)) * .50 * k;
		float idle = sin(TIME * (5.0 + 3.0 * INSTANCE_CUSTOM.x) + leg * 1.9 + INSTANCE_CUSTOM.x * 40.0); VERTEX.y += (.05 + .22 * INSTANCE_CUSTOM.w) * idle * k * step(pair, .5 + INSTANCE_CUSTOM.w * 3.0);
	}
}
void fragment() {
	vec3 n = FRONT_FACING ? NORMAL : -NORMAL; float g = n3(p * 9.0) * .6 + n3(p * 24.0) * .4; ALBEDO = COLOR.rgb * (.45 + 1.0 * g) * mix(.55, 1.5, who);
	ROUGHNESS = .5; SPECULAR = .45; NORMAL = normalize(n + (vec3(n3(p * 30.0), n3(p * 30.0 + 7.0), n3(p * 30.0 + 13.0)) - .5) * .5); BACKLIGHT = vec3(.05, .03, .02);
}
