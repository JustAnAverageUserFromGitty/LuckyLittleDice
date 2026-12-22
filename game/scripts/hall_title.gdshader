shader_type canvas_item;
// Old print: the ink has cracked, flaked and worn thin. Nothing drips.
uniform float seed = 0.0;
varying vec2 at;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7)) + seed * 17.3) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
void vertex() { at = VERTEX; }
void fragment() {
	// Ragged edges: each scrap of ink is nudged a little.
	vec2 nudge = vec2(noise(at * .55) - .5, noise(at * .55 + 40.0) - .5);
	float ink = texture(TEXTURE, UV + nudge * TEXTURE_PIXEL_SIZE * 3.2).a;
	float flakes = noise(at * vec2(.42, .30)) * .6 + noise(at * 1.3) * .4;
	float cracks = abs(noise(at * vec2(.16, .07) + 9.0) - .5);
	float wear = smoothstep(.30, .46, flakes) * smoothstep(.006, .03, cracks);
	float shade = mix(.5, 1.12, noise(at * .09 + 3.0));
	COLOR = vec4(COLOR.rgb * shade, COLOR.a * ink * mix(.26, 1.0, wear));
}
