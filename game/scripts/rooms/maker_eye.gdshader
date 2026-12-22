shader_type spatial;
// r: angle from the pupil (0 to 1 is front to back), g: iris fibres.
varying vec4 mark;
void vertex() { mark = COLOR; }
void fragment() {
	float q = mark.r * 3.14159;
	float iris = 1.0 - smoothstep(0.46, 0.50, q);
	vec3 white = mix(vec3(0.60, 0.545, 0.50), vec3(0.46, 0.27, 0.23), smoothstep(0.75, 1.5, q) * 0.8);
	vec3 brown = mix(vec3(0.105, 0.050, 0.022), vec3(0.235, 0.125, 0.052), mark.g * smoothstep(0.18, 0.36, q));
	brown *= mix(1.0, 0.35, smoothstep(0.38, 0.49, q));
	vec3 c = mix(white, brown, iris);
	ALBEDO = mix(vec3(0.004), c, smoothstep(0.165, 0.20, q));
	ROUGHNESS = 0.07;
	SPECULAR = 0.6;
}
