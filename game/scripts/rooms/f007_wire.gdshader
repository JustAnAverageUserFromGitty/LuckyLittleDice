shader_type spatial;
render_mode cull_disabled;
// Diamond wire of the storage cages (F007), on a flat panel: real holes, so that a lamp that swings throws the pattern over everything.
varying vec2 p;
void vertex() { p = VERTEX.xy; }
void fragment() {
	vec2 q = p / .062; vec2 e = vec2(q.x + q.y, q.x - q.y) * .5; vec2 f = .5 - abs(fract(e) - .5); float px = max(fwidth(e.x), fwidth(e.y));
	float d = min(f.x, f.y); float w = .045; float a = 1.0 - smoothstep(w, w + px, d);
	ALBEDO = vec3(.33, .34, .33); METALLIC = .5; ROUGHNESS = .5;
	// far away the wires are thinner than a dot of the picture: then a part of the dots is wire
	float far = smoothstep(.12, .35, px); float dots = step(.80, fract(sin(dot(floor(FRAGCOORD.xy), vec2(12.99, 78.2))) * 43758.5));
	ALPHA = mix(a, dots, far); ALPHA_SCISSOR_THRESHOLD = .5;
}
