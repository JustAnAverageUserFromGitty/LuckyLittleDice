shader_type spatial;
// Eight wet eyes. Behind the two big pairs lies a mirror, as in a cat's: what light there is near him comes straight back to him, green-white.
// That is how hunting spiders are found at night, and it is how he always knows where she is.
uniform float shine = 1.0;
void fragment() {
	float f = clamp(dot(NORMAL, normalize(VIEW)), 0.0, 1.0); ALBEDO = vec3(.004); ROUGHNESS = .04; SPECULAR = .9; CLEARCOAT = 1.0; CLEARCOAT_ROUGHNESS = .02;
	EMISSION = vec3(.42, .86, .62) * pow(f, 9.0) * 1.35 * shine;
}
