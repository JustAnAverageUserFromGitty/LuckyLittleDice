shader_type spatial;
// The safety wire (F013): it sags by its own weight, goes down to a point under whatever hangs on it, and hums. f013_gantry.gd dip() is the same sum.
uniform float a = 1.;
uniform float b = 0.;
uniform float at = .5;
uniform float load = 0.;
uniform float hum = 0.;
varying float along;

void vertex() {
	float u = clamp((VERTEX.x - b) / (a - b), 0., 1.);
	float l = clamp((at - b) / (a - b), .02, .98);
	VERTEX.y += -.075 * u * (1. - u) - load * min(u / l, (1. - u) / (1. - l));
	VERTEX.y += hum * .012 * sin(u * 9.42478) * sin(TIME * 71.);
	VERTEX.z += hum * .009 * sin(u * 12.56637) * sin(TIME * 53.);
	along = VERTEX.x * 260. + atan(NORMAL.y, NORMAL.z) * 3.;
}

void fragment() {
	float strand = .5 + .5 * sin(along);
	ALBEDO = mix(vec3(.10, .105, .11), vec3(.42, .44, .46), strand);
	METALLIC = .55;
	ROUGHNESS = .42;
}
