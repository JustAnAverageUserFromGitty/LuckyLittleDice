shader_type spatial;
// A shop dummy (F031): a smooth shell with a little wear. Painted by place like people_skin.gdshader: p is where the point was on the first body.
uniform vec3 tone : source_color = vec3(.80, .70, .60);
uniform float worn = .5;
#include "res://scripts/rooms/people_noise.gdshaderinc"
varying vec3 p;
void vertex() { p = vec3(UV, UV2.x); }
void fragment() {
	float big = n3(p * 7.0), fine = n3(p * 160.0);
	vec3 c = tone * (.93 + .10 * big);
	// Where people have handled it for years: the paint is thinner and a little yellow on what sticks out.
	float rub = smoothstep(.62, .80, n3(p * 23.0) * .6 + n3(p * 61.0) * .4) * worn;
	c = mix(c, tone * vec3(.80, .72, .60), rub * .55);
	float chip = smoothstep(.80, .83, n3(p * 88.0) * .7 + big * .25) * worn;
	c = mix(c, vec3(.55, .52, .47), chip);
	ALBEDO = c;
	ROUGHNESS = mix(.30, .55, rub) + .06 * fine;
	SPECULAR = .5;
	CLEARCOAT = .35;
	CLEARCOAT_ROUGHNESS = .25;
}
