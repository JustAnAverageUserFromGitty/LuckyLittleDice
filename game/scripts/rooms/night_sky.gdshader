shader_type sky;
// Snow clouds over a small town: no stars, and a dull light from below them.
#include "res://scripts/rooms/people_noise_sky.gdshaderinc"
uniform float lit = 1.0;
void sky() {
	float up = clamp(EYEDIR.y, 0.0, 1.0); vec2 q = EYEDIR.xz / (max(EYEDIR.y, 0.0) + .22) * .7 + vec2(TIME * .004, 0.0);
	float c = n3s(vec3(q, 0.0)) * .55 + n3s(vec3(q * 2.3, 4.0)) * .3 + n3s(vec3(q * 5.1, 9.0)) * .15;
	float town = pow(max(0.0, dot(normalize(vec3(EYEDIR.x, 0.0, EYEDIR.z) + vec3(.0001)), normalize(vec3(-.7, 0.0, .7)))), 2.0) * exp(-up * 5.0);
	COLOR = (mix(vec3(.085, .098, .128), vec3(.030, .036, .052), smoothstep(0.0, .55, up)) * mix(.72, 1.18, c) + vec3(.085, .058, .032) * town) * lit;
}
