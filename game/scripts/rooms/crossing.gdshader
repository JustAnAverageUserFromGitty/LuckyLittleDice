shader_type canvas_item;
// From the drawn table to the real room: his eyes let go of the one and find the other.
// Both sides go out of focus until only soft discs of light are left, and one becomes the other there.
uniform sampler2D picture : filter_linear_mipmap, repeat_disable;
uniform sampler2D frame : hint_screen_texture, filter_linear_mipmap, repeat_disable;
uniform float loose_a = 0.0;   // how far out of focus the picture is, 0 to 1
uniform float loose_b = 1.0;   // and the room
uniform float room = 0.0;      // 0 the picture, 1 the room
uniform float light = 1.0;
uniform float near_a = 1.0;    // he leans in
uniform float near_b = 1.0;
const float WIDE = .062;       // the largest disc, as a part of the height

// The screen can't be handed to a function, so there is one for each.
vec3 look_a(vec2 uv, float loose, vec2 px, float turn) {
	if (loose < .004) return textureLod(picture, uv, 0.0).rgb;
	float r = WIDE * loose;
	vec2 fit = vec2(px.x / px.y, 1.0);
	float lod = max(0.0, log2(r / px.y / 4.2));
	vec3 sum = vec3(0.0);
	float all = 0.0;
	for (int i = 0; i < 40; i++) {
		float k = (float(i) + .5) / 40.0;
		float a = float(i) * 2.39996 + turn;
		vec3 c = textureLod(picture, uv + vec2(cos(a), sin(a)) * sqrt(k) * r * fit, lod).rgb;
		// Bright things keep their brightness, so they open into discs. The rim is a little stronger, as in a lens.
		float w = 1.0 + 7.0 * pow(max(c.r, max(c.g, c.b)), 4.0) * (.7 + .6 * k);
		sum += c * w;
		all += w;
	}
	return sum / all;
}
vec3 look_b(vec2 uv, float loose, vec2 px, float turn) {
	if (loose < .004) return textureLod(frame, uv, 0.0).rgb;
	float r = WIDE * loose;
	vec2 fit = vec2(px.x / px.y, 1.0);
	float lod = max(0.0, log2(r / px.y / 4.2));
	vec3 sum = vec3(0.0);
	float all = 0.0;
	for (int i = 0; i < 40; i++) {
		float k = (float(i) + .5) / 40.0;
		float a = float(i) * 2.39996 + turn;
		vec3 c = textureLod(frame, uv + vec2(cos(a), sin(a)) * sqrt(k) * r * fit, lod).rgb;
		// Bright things keep their brightness, so they open into discs. The rim is a little stronger, as in a lens.
		float w = 1.0 + 7.0 * pow(max(c.r, max(c.g, c.b)), 4.0) * (.7 + .6 * k);
		sum += c * w;
		all += w;
	}
	return sum / all;
}
void fragment() {
	vec2 px = SCREEN_PIXEL_SIZE;
	float turn = fract(sin(dot(floor(FRAGCOORD.xy), vec2(12.9898, 78.233))) * 43758.5453) * .5;
	vec3 a = vec3(0.0);
	vec3 b = vec3(0.0);
	if (room < .999) a = look_a((UV - .5) / near_a + .5, loose_a, px, turn);
	if (room > .001) b = look_b((SCREEN_UV - .5) / near_b + .5, loose_b, px, turn);
	// The lights of the one hold on longest in the other.
	float hold = clamp(room * 1.3 - .3 * max(a.r, max(a.g, a.b)) * (1.0 - room), 0.0, 1.0);
	vec3 c = mix(a, b, room < .999 ? hold : 1.0);
	float edge = length((UV - .5) * vec2(1.0, .8));
	c *= light * mix(1.0, 1.0 - smoothstep(.25, .75, edge) * .75, clamp(max(loose_a * (1.0 - room), loose_b * room), 0.0, 1.0));
	COLOR = vec4(c, 1.0);
}
