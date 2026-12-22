shader_type canvas_item;
// One pretend window: pushed up from below by whatever is under it, and torn from the top down.
// The quad is larger than the window by `edge` on every side, so nothing is cut off when it moves.
uniform sampler2D page : filter_linear;
uniform vec2 size = vec2(200., 120.);
uniform float edge = 40.;
uniform vec3 under[3];            // x, y in the window's units, and how much is under there
uniform float tear = 0.;          // how far down the rip has come, 0..1.2
uniform float open = 0.;          // how far the two sides are held apart
uniform float seam = .5;          // where it starts, across
uniform int part = 0;             // 0 the whole window, 1 the left piece, 2 the right
uniform float seed = 0.;
uniform float shade = .35;
varying vec4 tint;                // COLOR in fragment() already has the page multiplied in
void vertex() { tint = COLOR; }
float h1(float x) { return fract(sin(x * 91.17 + seed * 7.3) * 43758.5); }
float n1(float x) { float i = floor(x), f = fract(x); f = f * f * (3. - 2. * f); return mix(h1(i), h1(i + 1.), f); }
float line(float y) { return size.x * seam + (n1(y * .045) - .5) * 46. * smoothstep(0., 30., y) + (n1(y * .21) - .5) * 11. + (n1(y * .9) - .5) * 3.; }
float lift(vec2 p) { float h = 0.; for (int i = 0; i < 3; i++) { vec2 d = p - under[i].xy; h += under[i].z * exp(-dot(d, d) / 420.); } return h; }
vec4 at(vec2 p, int side) {
	float apart = open * max(0., tear * size.y - p.y) * .34;
	vec2 q = p;
	if (side == 1) q.x += apart; else if (side == 2) q.x -= apart;
	if (q.x < 0. || q.y < 0. || q.x > size.x || q.y > size.y) return vec4(0.);
	float from = q.x - line(q.y);
	bool ripped = part != 0 || q.y < tear * size.y;
	if (ripped && ((side == 1 && from > 0.) || (side == 2 && from < 0.))) return vec4(0.);
	if (!ripped && side == 2) return vec4(0.);
	float h = lift(q);
	vec2 slope = vec2(lift(q + vec2(1., 0.)) - h, lift(q + vec2(0., 1.)) - h);
	vec4 c = texture(page, clamp((q + slope * 5.5) / size, vec2(.001), vec2(.999)));
	c.rgb *= 1. - clamp(dot(slope, vec2(.7, .8)) * 2.1, -.16, .30);
	if (ripped) {
		// The core shows along the rip, with a few fibres.
		float w = 1.6 + 2.2 * n1(q.y * 1.7 + float(side) * 40.);
		c.rgb = mix(c.rgb, vec3(.93, .91, .88) * (.85 + .15 * n1(q.y * 5.)), step(abs(from), w));
		c.rgb *= mix(1., .80, smoothstep(26., 0., abs(from)) * step(.02, open + float(part)));
	}
	return c;
}
void fragment() {
	vec2 p = UV * (size + 2. * edge) - edge;
	vec4 c = vec4(0.);
	if (part != 2) c = at(p, 1);
	if (c.a < .5 && part != 1) c = at(p, 2);
	if (c.a < .5) {
		// Its shadow on the desktop, softer the further from the edge.
		vec2 s = p - vec2(3., 5.);
		vec2 d = max(vec2(0.), max(-s, s - size));
		float a = part == 0 ? shade * exp(-dot(d, d) / 40.) : 0.;
		if (part == 0 && tear * size.y > p.y && open > .05 && d.x + d.y == 0.) a *= .6;
		c = vec4(.03, .02, .05, a);
	}
	COLOR = c * tint;
}
