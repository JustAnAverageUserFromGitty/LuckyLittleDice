shader_type spatial;
// White paint on old timber, coming off along the grain. The picture (Poly Haven, CC0) says where the wood shows; the paint is ours.
uniform sampler2D diff : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D nor : hint_roughness_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec3 paint : source_color = vec3(.80, .80, .75);
uniform int along = 0;        // 0 beams, 1 posts, 2 rafters, 3 the parts of a leaf, along x
uniform float size = 1.25;
varying vec3 p;
varying vec3 m;
void vertex() { p = VERTEX; m = NORMAL; }
void fragment() {
	vec3 a = abs(m), n = a.y > a.x && a.y > a.z ? vec3(0.0, sign(m.y), 0.0) : a.x > a.z ? vec3(sign(m.x), 0.0, 0.0) : vec3(0.0, 0.0, sign(m.z));
	vec3 g = along == 1 ? vec3(0.0, 1.0, 0.0) : along == 3 ? vec3(1.0, 0.0, 0.0) : along == 2 ? vec3(.875 * sign(p.x), -.483, 0.0) : a.z > .5 ? vec3(1.0, 0.0, 0.0) : vec3(0.0, 0.0, 1.0);
	if (abs(dot(n, g)) > .9) g = n.x == 0.0 ? vec3(1.0, 0.0, 0.0) : vec3(0.0, 0.0, 1.0);
	vec3 v = normalize(cross(n, g)); vec2 uv = vec2(dot(p, g), dot(p, v)) * size + vec2(dot(n, vec3(.13, .37, .71)), dot(n, vec3(.57, .21, .43)));
	vec3 c = texture(diff, uv).rgb; float l = dot(c, vec3(.333)), bare = smoothstep(.015, .075, c.r - c.b);
	float old = texture(diff, uv * .11 + .3).g, damp = texture(diff, uv.yx * .07 + .6).r;
	vec3 coat = paint * clamp(.66 + l * 5.0, .5, 1.0) * mix(.62, 1.0, smoothstep(.02, .09, old)); coat = mix(coat, coat * vec3(.74, .80, .62), smoothstep(.10, .03, damp) * .6);
	ALBEDO = mix(coat, mix(c * 1.35, vec3(l * 1.7), .45), bare); ROUGHNESS = mix(.46, .92, bare); SPECULAR = .4;
	vec3 t = texture(nor, uv).xyz * 2.0 - 1.0; NORMAL = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(normalize(m) + (g * t.x + v * t.y) * .8, 0.0)).xyz);
}
