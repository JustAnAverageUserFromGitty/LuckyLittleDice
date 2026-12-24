shader_type spatial;
render_mode cull_disabled, diffuse_burley;
// Washed hair: a modelled hairstyle (MakeHuman, CC0) with a picture of its strands, coloured here. UV2.x: how far out it lies.
// UV2.y: how far this is from the edge of its lock (0 at the edge, 2 for a single loose hair). wet: rain, and it hangs in strings.
// It is cut out, not see-through: glass, fog and mirrors in the rooms only show what is solid.
uniform vec3 tone : source_color = vec3(.14, .09, .055);
uniform float grey = 0.0;
uniform float wet = 0.0;
uniform sampler2D strands : filter_linear_mipmap_anisotropic, repeat_disable;
void fragment() {
	vec2 s = texture(strands, UV).ra;
	float a = s.y;
	float one = clamp((s.x - .5) * 2.1 + .5, 0.0, 1.0);
	if (UV2.y > 1.5) { a = 1.0; one = .50; }
	if (a < mix(.78, .16, one)) discard;          // at the edge the hairs end one by one
	if (one < (1.0 - smoothstep(0.0, .60, UV2.y)) * mix(.44, .54, wet)) discard;
	vec3 c = (tone * 1.22 + .012) * mix(.38, 1.75, one) * mix(.62, 1.0, UV2.x);
	c = mix(c, vec3(.47, .455, .43) * mix(.66, 1.16, one) * mix(.7, 1.0, UV2.x), clamp(grey * 1.15 + (one - .5) * .55 * step(.02, grey), 0.0, 1.0));
	c *= 1.0 - .30 * wet;
	ALBEDO = c; ROUGHNESS = mix(.60 - .10 * one, .50 - .14 * one, wet); SPECULAR = mix(.30, .55 * smoothstep(.45, .95, one), wet);      // it shines along the hairs, never as one smooth ball AO = mix(.6, 1.0, UV2.x); BACKLIGHT = c * .22;
	if (!FRONT_FACING) NORMAL = -NORMAL;
}
