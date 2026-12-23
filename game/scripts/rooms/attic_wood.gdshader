shader_type spatial;
// Old boards and beams from Poly Haven pictures (CC0), laid along the grain in the piece's own space, so the same boards on a model
// an eighth as big have grain an eighth as fine.
uniform sampler2D diff : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D nor : hint_roughness_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D rough : repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec3 tone : source_color = vec3(1.0);
uniform vec3 grain = vec3(0.0, 0.0, 1.0);
uniform float size = .5;
uniform bool upright = false;       // the grain runs up the picture
uniform float dust = .35;
varying vec3 p;
varying vec3 m;
void vertex() { p = VERTEX; m = NORMAL; }
void fragment() {
	vec3 a = abs(m), n = normalize(m), g = grain; if (g.x != 0.0 && g.y != 0.0) g.x *= sign(p.x);
	if (abs(dot(n, g)) > .8) g = abs(n.y) > .8 ? vec3(1.0, 0.0, 0.0) : vec3(0.0, 1.0, 0.0);
	vec3 v = normalize(cross(n, g)); vec2 uv = vec2(dot(p, g), dot(p, v)) * size + vec2(dot(sign(n) * step(.5, a), vec3(.13, .37, .71)), dot(sign(n) * step(.5, a), vec3(.57, .21, .43)));
	if (upright) uv = uv.yx;
	vec3 c = texture(diff, uv).rgb * tone; float big = texture(diff, uv * .13 + .4).g;
	c *= mix(.72, 1.15, smoothstep(.05, .35, big)); c = mix(c, vec3(.30, .29, .27) * .55, dust * smoothstep(.7, 1.0, n.y) * (.35 + .5 * texture(diff, uv.yx * .31).r));
	ALBEDO = c; ROUGHNESS = clamp(texture(rough, uv).r + .1, .3, 1.0); SPECULAR = .35;
	vec3 t = texture(nor, uv).xyz * 2.0 - 1.0; NORMAL = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(normalize(n + (g * t.x + v * t.y) * .9), 0.0)).xyz) * (FRONT_FACING ? 1.0 : 1.0);
}
