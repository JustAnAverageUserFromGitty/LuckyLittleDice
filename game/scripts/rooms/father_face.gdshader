shader_type spatial;
render_mode cull_disabled;
// The father's skin (tools/build_father.py). The picture is a photographed face, laid on a sculpted one.
// COLOR: r how deep in a fold, g no face there, b beard, a under the hair.
uniform sampler2D skin : source_color, repeat_disable, filter_linear_mipmap_anisotropic;
uniform sampler2D pores : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform float pale = 0.0;          // 1: whoever is in there has no blood in him
varying vec4 mark;
float hash(vec2 p) { vec3 q = fract(vec3(p.xyx) * .1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float n2(vec2 q) { vec2 i = floor(q), f = fract(q); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y); }
void vertex() { mark = COLOR; }
void fragment() {
	vec3 c = texture(skin, UV).rgb;
	if (mark.g > .5) {                                       // the same skin, without what makes it a face: all of it is forehead
		vec2 q = abs(fract(UV * vec2(2.3, 4.1)) * 2.0 - 1.0);
		c = mix(texture(skin, vec2(.335, .46) + q * vec2(.050, .100)).rgb, vec3(.62, .43, .33), .35);
	}
	vec2 m = UV * vec2(150.0, 280.0);
	float far = smoothstep(.25, .9, fwidth(m.y));
	c *= mix(.93, 1.05, n2(m * .12)) ;
	float hairs = mix(smoothstep(.35, .75, n2(m * vec2(4.6, 4.3))), .48, smoothstep(.10, .35, fwidth(m.y)));
	c = mix(c, vec3(.050, .040, .036), mark.b * (.15 + .27 * hairs));
	c = mix(c, vec3(.028, .020, .016), smoothstep(.10, .70, mark.a) * .95);
	c *= mix(vec3(1.0), vec3(.40, .25, .21), clamp(mark.r, 0.0, 1.0) * .75);
	float g = dot(c, vec3(.3, .55, .15));
	c = mix(c, mix(vec3(g), vec3(.34, .345, .33) * (g * 2.2 + .25), .55), pale);
	ALBEDO = c;
	NORMAL_MAP = texture(pores, UV * vec2(17.0, 32.0)).rgb;
	NORMAL_MAP_DEPTH = .95 * (1.0 - .7 * far) * (1.0 - mark.a);
	ROUGHNESS = mix(.60, .47, n2(m * .20)) + .22 * mark.a + .08 * mark.b;
	SPECULAR = .42;
	SSS_STRENGTH = .28 * (1.0 - mark.a);
}
