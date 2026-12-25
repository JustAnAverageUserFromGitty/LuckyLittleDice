shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// Her shell and her hair (assets/spider/spider.glb). COLOR rgb: its paint, a: 0 shell, above 0 a hair, by how far out along it.
#include "res://scripts/rooms/people_noise.gdshaderinc"
instance uniform float dust = 0.35;
varying vec3 p;
void vertex() { p = VERTEX; }
void fragment() {
	vec3 n = FRONT_FACING ? NORMAL : -NORMAL; vec3 v = normalize(VIEW);
	if (COLOR.a > .02) {
		// a hair: light runs along it, and the outer half lets some through
		float k = COLOR.a; ALBEDO = COLOR.rgb * mix(.55, 1.25, k); ROUGHNESS = .48; SPECULAR = .45; NORMAL = normalize(mix(n, v, .45)); BACKLIGHT = vec3(.16, .10, .06) * k; AO = mix(.45, 1.0, k);
	} else {
		float g = n3(p * 260.0) * .6 + n3(p * 90.0) * .4; vec3 c = COLOR.rgb * (.45 + .55 * g); float up = clamp((INV_VIEW_MATRIX * vec4(n, 0.0)).y, 0.0, 1.0);
		c = mix(c, vec3(.17, .15, .125), dust * .28 * up * n3(p * 40.0)); float f = pow(1.0 - clamp(dot(n, v), 0.0, 1.0), 3.0);
		ALBEDO = c + vec3(.05, .036, .024) * f; ROUGHNESS = mix(.34, .62, g); SPECULAR = .5; NORMAL = normalize(n + (vec3(n3(p * 420.0), n3(p * 420.0 + 7.0), n3(p * 420.0 + 13.0)) - .5) * .30); AO = mix(.6, 1.0, g);
	}
}
