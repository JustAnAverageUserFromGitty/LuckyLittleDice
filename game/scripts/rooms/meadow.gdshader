shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_schlick_ggx;
// Long grass round whoever looks. One patch of it goes with him: a tuft that falls out behind comes back in front, in a place of its own,
// so nothing is seen to move. It leans in the wind and gives way to his legs. See meadow.gd.
uniform float span = 16.0;
uniform vec3 low : source_color = vec3(.075, .115, .035);
uniform vec3 high : source_color = vec3(.44, .54, .19);
uniform vec3 straw : source_color = vec3(.62, .55, .32);
uniform vec4 bare[16];               // x, z, half width, half depth: nothing grows there
uniform int bares = 0;
uniform float wind = 1.0;
uniform vec3 feet = vec3(0.0, -99.0, 0.0);
varying float up;
varying vec3 own;
float h2(vec2 p) { vec3 q = fract(vec3(p.xyx) * .1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y); }
void vertex() {
	vec2 base = MODEL_MATRIX[3].xz; vec2 eye = CAMERA_POSITION_WORLD.xz;
	vec2 at = base + span * floor((eye - base) / span + .5);
	vec3 v = mat3(MODEL_MATRIX) * VERTEX; up = UV.y;
	float grow = 1.0 - smoothstep(span * .36, span * .485, distance(at, eye));
	float edge = 9.0;
	for (int i = 0; i < bares; i++) { vec2 d = abs(at - bare[i].xy) - bare[i].zw; edge = min(edge, max(d.x, d.y)); }
	edge += (h2(at * 3.7) - .5) * .16;
	grow *= smoothstep(.0, .10, edge) * mix(.42, 1.0, smoothstep(.1, .9, edge));
	float patchy = n2(at * .55 + 3.0); grow *= .50 + .85 * patchy;
	v *= grow; vec2 lean_ = vec2(0.0);
	float gust = n2(at * .22 - vec2(TIME * .55, TIME * .21)); lean_ += vec2(.8, .35) * (gust - .28) * .16 * wind + vec2(sin(TIME * 2.3 + at.x * 3.1 + at.y), cos(TIME * 1.9 + at.y * 2.7)) * .010 * wind;
	vec2 off = at - feet.xz; float near = 1.0 - smoothstep(.10, .55, length(off)); lean_ += normalize(off + vec2(.001)) * near * .20;
	v.xz += lean_ * up * up * grow; v.y *= 1.0 - .55 * near * up;
	vec3 w = vec3(at.x, MODEL_MATRIX[3].y, at.y) + v;
	own = vec3(patchy, h2(at * 5.1), h2(at.yx * 2.3));
	VERTEX = (inverse(MODEL_MATRIX) * vec4(w, 1.0)).xyz;
	NORMAL = normalize(inverse(mat3(MODEL_MATRIX)) * normalize(vec3(0.0, 1.0, 0.0) + .55 * vec3(v.x, 0.0, v.z) / max(length(v), .02)));
	if (grow < .02) VERTEX = vec3(0.0, -4.0, 0.0);
}
void fragment() {
	vec3 c = mix(low, high * mix(.72, 1.18, own.y), smoothstep(.0, .95, up));
	c = mix(c, straw, step(.86, own.z) * smoothstep(.2, .8, up) * .8 + .22 * own.x * up);
	ALBEDO = c; ROUGHNESS = .72; SPECULAR = .25; if (!FRONT_FACING) NORMAL = -NORMAL; NORMAL = normalize(mix(NORMAL, (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz, .75));
	BACKLIGHT = c * .55 * up; AO = mix(.42, 1.0, up); AO_LIGHT_AFFECT = .6;
}
