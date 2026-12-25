shader_type spatial;
render_mode diffuse_burley;
#include "res://scripts/rooms/gorge_air.gdshaderinc"
// The stone of the gorge (tools/build_gorge.py). COLOR: r sky, g sun, b earth. Two scanned cliffs in beds, scanned moss and rock where it is flat.
uniform sampler2D beds_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D beds_a_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D beds_b : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D beds_b_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D earth : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D earth_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
varying vec3 at;
varying vec3 facing;
varying float sunlit;
void vertex() {
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; facing = NORMAL; VERTEX.y = sunk(VERTEX.y);
}
vec3 side(sampler2D s, vec3 p, vec3 w, float size) { return texture(s, vec2(p.z, -p.y) / size).rgb * w.x + texture(s, vec2(p.x, -p.y) / size).rgb * w.z; }
void fragment() {
	vec3 n = normalize(facing), w = pow(abs(n), vec3(5.0)); w /= w.x + w.y + w.z + 1e-4; vec2 h = vec2(w.x, w.z) / max(1e-3, w.x + w.z); vec3 s = vec3(h.x, 0.0, h.y);
	float m = gn(at.xz * .035 + at.y * .011), m2 = gn(vec2(at.x + at.z, at.y * .18) * .12), far = length(VERTEX);
	float bed = smoothstep(.36, .62, gn(vec2(at.y * .055, 3.0) + at.xz * .006)), size = mix(11.0, 34.0, smoothstep(60.0, 240.0, far));
	vec3 a = side(beds_a, at + m * 3.0, s, size), b = side(beds_b, at + m * 5.0, s, size * 1.35), c = mix(a, b, bed);
	c = mix(vec3(dot(c, vec3(.33))) * vec3(1.06, 1.0, .90), c, mix(.62, .34, bed)) * mix(1.0, 1.5, bed) * mix(vec3(.86, .80, .72), vec3(1.02, .94, .84), m2);
	// water has run down it, lichen sits in the shade
	float streak = smoothstep(.50, .86, gn(vec2((at.x + at.z) * .55, at.y * .018))) * smoothstep(.2, .7, gn(at.xz * .07 + 4.0)); c *= 1.0 - .52 * streak;
	c = mix(c, vec3(.115, .135, .070) * (.7 + .6 * m), .42 * smoothstep(.55, .85, gn(vec2((at.x - at.z) * .16, at.y * .10))) * (1.0 - .5 * COLOR.g));
	vec3 e = texture(earth, at.xz / 9.0).rgb * vec3(.62, .74, .52); e = mix(e, vec3(.052, .070, .030), .45 * smoothstep(40.0, 160.0, far));
	float k = smoothstep(.30, .70, COLOR.b + .35 * (gn(at.xz * .6) - .5)); c = mix(c, e, k);
	vec3 na = (texture(beds_a_n, vec2(at.z + m * 3.0, -at.y - m * 3.0) / size).rgb * h.x + texture(beds_a_n, vec2(at.x + m * 3.0, -at.y - m * 3.0) / size).rgb * h.y) * 2.0 - 1.0;
	vec3 nb = (texture(beds_b_n, vec2(at.z + m * 5.0, -at.y - m * 5.0) / (size * 1.35)).rgb * h.x + texture(beds_b_n, vec2(at.x + m * 5.0, -at.y - m * 5.0) / (size * 1.35)).rgb * h.y) * 2.0 - 1.0, ne = texture(earth_n, at.xz / 9.0).rgb * 2.0 - 1.0;
	vec3 nt = mix(mix(na, nb, bed), ne, k), t = normalize(cross(vec3(0.0, 1.0, 0.0), n) + vec3(1e-4, 0.0, 0.0)), u = normalize(cross(n, t));
	vec3 world = normalize(n + (t * nt.x + u * nt.y) * 1.15); NORMAL = normalize((VIEW_MATRIX * vec4(world, 0.0)).xyz);
	ALBEDO = c * .92; ROUGHNESS = .93; SPECULAR = .18; AO = mix(.12, 1.0, COLOR.r); AO_LIGHT_AFFECT = 0.0; sunlit = COLOR.g;
	vec4 g = air(at, CAMERA_POSITION_WORLD, TIME); FOG = g;
}
void light() {
	float l = max(0.0, dot(NORMAL, LIGHT)); DIFFUSE_LIGHT += LIGHT_COLOR * ATTENUATION * l * (LIGHT_IS_DIRECTIONAL ? sunlit : 1.0) / PI;
}
