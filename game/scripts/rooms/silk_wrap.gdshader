shader_type spatial;
render_mode cull_back, depth_draw_opaque, diffuse_burley;
// What has been spun round something: many layers one can nearly see through, with threads running every way over it.
#include "res://scripts/rooms/people_noise.gdshaderinc"
uniform float clock = 0.0;
instance uniform float spun = 1.0;        // 0 not there yet, 1 done
instance uniform float shake = 0.0;
instance uniform float girth = .12;       // metres from the middle: the threads are as close on a big one
varying vec3 p;
void vertex() { p = VERTEX; float l = n3(VERTEX * 19.0) - .5; VERTEX += NORMAL * (l * .010 + shake * sin(clock * 57.0 + VERTEX.y * 30.0)); }
float thread(vec2 q, float a, float n) { vec2 d = vec2(cos(a), sin(a)); float x = dot(q, d) * n + n3(vec3(q * 9.0, a)) * 1.6; float w = fwidth(x); return smoothstep(.10 + w, .0, abs(fract(x) - .5)) * (.5 + .5 * n3(vec3(floor(x), a, 2.0))); }
void fragment() {
	vec2 q = vec2(atan(p.x, p.z) * girth, p.y); float l = 0.0; for (int i = 0; i < 6; i++) l = max(l, thread(q + float(i) * .37, -1.25 + float(i) * .48 + .3 * h3(vec3(float(i))), 46.0 + 17.0 * float(i)));
	float body = n3(p * 26.0) * .5 + n3(p * 7.0) * .5; float a = clamp(.10 + .62 * body * body + l * .55, 0.0, 1.0); vec3 v = normalize(VIEW); float rim = pow(1.0 - abs(dot(NORMAL, v)), 1.6);
	a = clamp(a + rim * .42, 0.0, .93) * smoothstep(0.0, .25, spun * 1.3 - n3(p * 12.0) * .3 - clamp(p.y * .4, 0.0, .3));
	ALBEDO = mix(vec3(.20, .205, .20), vec3(.46, .465, .45), l) * (.65 + .5 * body); ROUGHNESS = .78; SPECULAR = .35; BACKLIGHT = vec3(.10, .097, .088); NORMAL = normalize(NORMAL + (l - .3) * .35 * TANGENT); ALPHA = a;
}
