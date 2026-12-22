shader_type canvas_item;
// The signal goes: the picture slips sideways, then drowns in snow.
uniform sampler2D picture : filter_nearest;
uniform float slip = 0.0;    // how badly the picture tears
uniform float snow = 0.0;    // 0 none, 1 nothing but static
uniform float tick = 0.0;    // steps on, so the noise changes
uniform float amount = 1.0;  // fades the whole layer away
uniform float contrast = 1.0;

float hash(vec2 p) { p = fract(p * vec2(443.897, 441.423)); p += dot(p, p.yx + 19.19); return fract((p.x + p.y) * p.x); }
void fragment() {
	vec2 cell = floor(UV * vec2(426.0, 240.0));
	float row = floor(UV.y * 240.0);
	float band = floor(UV.y * 17.0 + tick * .37);
	float torn = step(.62, hash(vec2(band, floor(tick * .5) + 2.0)));
	float shift = (hash(vec2(band, tick)) - .5) * .16 * torn * slip + (hash(vec2(row, tick + 7.0)) - .5) * .012 * slip;
	float split = .004 * slip;
	vec2 at = vec2(UV.x + shift, UV.y);
	vec3 game = vec3(texture(picture, fract(at + vec2(split, 0))).r, texture(picture, fract(at)).g, texture(picture, fract(at - vec2(split, 0))).b);
	// Snow is streaky: wider than it is tall, with some rows heavier than others.
	float grain = hash(vec2(floor(cell.x * .5), cell.y) + fract(tick * .1713) * 91.0);
	float heavy = .72 + .28 * hash(vec2(floor(row * .2), tick));
	float g = mix(.42, pow(grain, 1.7) * heavy, contrast) * .82;
	float roll = smoothstep(.10, 0.0, abs(fract(UV.y - tick * .021) - .5));
	vec3 tv = vec3(g * .93, g * .97, g) * (1.0 - .35 * roll);
	float here = clamp(snow * 1.35 - .35 * hash(vec2(band, 5.0)), 0.0, 1.0);
	vec3 c = mix(game, tv, here) * (.93 + .07 * sin(UV.y * 240.0 * 3.14159));
	COLOR = vec4(c, amount);
}
