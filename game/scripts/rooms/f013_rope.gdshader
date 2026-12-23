shader_type spatial;
// A climber's rope (F013): a woven sleeve, orange, with a dark thread that goes round it. UV.x once round, UV.y in metres.
void fragment() {
	float a = UV.x * 6.28318;
	float s1 = sin(a * 6. + UV.y * 620.);
	float s2 = sin(a * 6. - UV.y * 620.);
	float weave = max(s1, s2);
	float thread = smoothstep(.72, .95, sin(a + UV.y * 78.)) + smoothstep(.72, .95, sin(a - UV.y * 78. + 2.));
	vec3 tone = mix(vec3(.34, .115, .035), vec3(.62, .24, .07), smoothstep(-.2, 1., weave));
	tone = mix(tone, vec3(.03, .03, .035), clamp(thread, 0., 1.) * .85);
	ALBEDO = tone * .8;
	ROUGHNESS = .92;
	NORMAL = normalize(NORMAL + (s1 - s2) * .10 * TANGENT);
}
