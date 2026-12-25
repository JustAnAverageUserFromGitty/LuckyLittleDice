shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// A leg: horn with short hair on it, pale in the middle of each part and dark at the joints. COLOR r 1 = hair, g = how far out along the hair, b = which part (0 femur .. 1 tarsus)
#include "res://scripts/rooms/people_noise.gdshaderinc"
uniform vec3 pale : source_color = vec3(.42, .33, .24);
uniform vec3 dark : source_color = vec3(.060, .042, .034);
uniform float rim = 1.0;
instance uniform float seed = 0.0;
instance uniform float shown = 1.0;       // 0: gone into the dark above
varying vec3 p;
varying vec3 c;
void vertex() { p = VERTEX; c = COLOR.rgb; if (c.r > .5) { float k = 1.0 + .25 * sin(TIME * 2.3 + VERTEX.z * 40.0 + seed) * c.g; VERTEX += NORMAL * .0016 * c.g * k; } }
void fragment() {
	float u = UV.y, a = UV.x; vec3 q = p * 60.0 + seed * 7.0;
	float band = smoothstep(.30, .02, u) + smoothstep(.70, .98, u); band = clamp(band + .55 * smoothstep(.56, .74, n3(vec3(p.z * 21.0, c.b * 9.0, seed))) , 0.0, 1.0);
	vec3 col = mix(pale, dark, clamp(band * .86 + .25 * c.b, 0.0, .96)); float grain = n3(q * vec3(2.0, 2.0, .7)) * .6 + n3(q * 4.0) * .4; col *= .62 + .7 * grain;
	float fres = pow(clamp(1.0 - abs(dot(NORMAL, VIEW)), 0.0, 1.0), 3.0);
	if (c.r > .5) { col = mix(col * .9, vec3(.50, .42, .33), .45 * c.g); ROUGHNESS = .55; SPECULAR = .5; NORMAL = normalize(mix(NORMAL, VIEW, .35)); }
	else { ROUGHNESS = mix(.30, .55, grain); SPECULAR = .55; col += vec3(.10, .08, .06) * fres * rim; NORMAL = normalize(NORMAL + (vec3(n3(q * 5.0), n3(q * 5.0 + 4.0), n3(q * 5.0 + 8.0)) - .5) * .34); }
	ALBEDO = col * shown; BACKLIGHT = vec3(.22, .10, .05) * (1.0 - band) * shown; SPECULAR *= shown; AO = mix(1.0, .75, 1.0 - fres);
}
