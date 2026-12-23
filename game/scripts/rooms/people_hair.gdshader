shader_type spatial;
render_mode cull_disabled, diffuse_burley;
// Washed hair: a modelled hairstyle (MakeHuman, CC0) with a picture of its strands, coloured here. UV2.x: how far out it lies.
// It is cut out, not see-through: glass, fog and mirrors in the rooms only show what is solid.
uniform vec3 tone : source_color = vec3(.14, .09, .055);
uniform float grey = 0.0;
uniform sampler2D strands : filter_linear_mipmap_anisotropic, repeat_disable;
void fragment() {
	vec2 s = texture(strands, UV).ra;
	float a = s.y;
	float one = clamp((s.x - .5) * 2.1 + .5, 0.0, 1.0);
	if (a < mix(.78, .16, one)) discard;          // at the edge the hairs end one by one
	vec3 c = (tone * 1.22 + .012) * mix(.38, 1.75, one) * mix(.62, 1.0, UV2.x);
	c = mix(c, vec3(.47, .455, .43) * mix(.66, 1.16, one) * mix(.7, 1.0, UV2.x), clamp(grey * 1.15 + (one - .5) * .55 * step(.02, grey), 0.0, 1.0));
	ALBEDO = c; ROUGHNESS = .60 - .10 * one; SPECULAR = .30; AO = mix(.6, 1.0, UV2.x); BACKLIGHT = c * .22;
	if (!FRONT_FACING) NORMAL = -NORMAL;
}
