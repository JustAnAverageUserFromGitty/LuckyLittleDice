shader_type spatial;
render_mode cull_disabled;
#include "res://scripts/rooms/people_noise.gdshaderinc"
// June's doll (tools/build_doll.py). Everything on her is painted here, in her own measure: unglazed china with a hundred years of fine cracks.
// 0 head, 1 hair, 2 dress, 3 arms and legs, 4 eye (a glass ball whose upper half is a lid of china: it is a weight that turns it), 5 plain china
uniform int part = 0;
uniform float size = 1.0;            // how much finer the cracks are on something big
uniform bool many = false;            // a crowd of them (f032_crowd.gd): every one has her own hair, dress and cracks, in INSTANCE_CUSTOM. a < 0: only in the big attic
uniform bool tiny = false;
uniform float glow = 0.0;            // what she gives back when there is nearly no light
varying vec3 p;
varying vec3 m;
varying flat vec4 own;
void vertex() { p = VERTEX; m = NORMAL; own = many ? INSTANCE_CUSTOM : vec4(0.0); if (tiny && own.a < 0.0) VERTEX = vec3(0.0); own.a = abs(own.a); }
vec3 hair_of(float k) { return k < .02 ? vec3(1.0) : k < .30 ? vec3(.42, .40, .46) : k < .52 ? vec3(2.7, 3.1, 3.3) : k < .70 ? vec3(1.9, 1.25, .8) : k < .86 ? vec3(1.15, 1.0, .95) : vec3(2.2, 3.6, 6.4); }
vec3 dress_of(float k) { return k < .02 ? vec3(1.0) : k < .18 ? vec3(2.1, 1.05, .82) : k < .34 ? vec3(2.0, 1.30, .50) : k < .48 ? vec3(.95, 1.05, .52) : k < .64 ? vec3(2.7, 2.0, 1.32) : k < .78 ? vec3(.42, .30, .24) : k < .90 ? vec3(1.75, .36, .34) : vec3(1.25, 1.0, 1.05); }
float seg(vec2 q, vec2 a, vec2 b, float w) { vec2 d = b - a; float u = clamp(dot(q - a, d) / dot(d, d), 0.0, 1.0); return 1.0 - smoothstep(w * .5, w, length(q - a - d * u)); }
float cracks(vec3 q) { float d = 1.0; vec3 i = floor(q), f = fract(q); float a = 9.0, b = 9.0; for (int x = -1; x < 2; x++) for (int y = -1; y < 2; y++) for (int z = -1; z < 2; z++) { vec3 o = vec3(float(x), float(y), float(z)); vec3 c = o + vec3(h3(i + o), h3(i + o + 17.0), h3(i + o + 41.0)) - f; float l = dot(c, c); if (l < a) { b = a; a = l; } else if (l < b) b = l; } return sqrt(b) - sqrt(a); }
void fragment() {
	vec3 n = normalize(m), c = vec3(.86, .77, .69); float r = .34, s = .5, h = 0.0; float near = smoothstep(2.6, .5, length(VERTEX) / size);
	if (part == 0 || part == 3 || part == 5) {
		float web = 1.0 - smoothstep(.0, .06 + fwidth(p.x) * 30.0, cracks(p * (part == 0 ? 34.0 : part == 3 ? 90.0 : 150.0)));
		c *= .93 + .10 * n3(p * 9.0); c = mix(c, c * vec3(.72, .64, .55), web * .42 * near);
	}
	if (part == 0) {
		vec2 q = vec2(abs(p.x), p.y); float front = smoothstep(.02, .06, p.z);
		// cheeks, lips, brows: a brush with too little on it
		c = mix(c, vec3(.80, .36, .31), .40 * front * exp(-pow(length((q - vec2(.062, .108)) / vec2(.026, .024)), 2.0)));
		float lip = exp(-pow(length((q - vec2(0.0, .0905)) / vec2(.0165, .0052)), 4.0)) + exp(-pow(length((q - vec2(.0, .0795)) / vec2(.0135, .0060)), 4.0));
		c = mix(c, vec3(.55, .10, .10), clamp(lip, 0.0, 1.0) * .86 * front * (.8 + .3 * n3(p * 300.0))); c = mix(c, vec3(.25, .05, .05), front * seg(q, vec2(0.0, .0850), vec2(.0175, .0862), .0011));
		float brow = 0.0; for (int i = 0; i < 6; i++) { float u = float(i) / 5.0; vec2 a = vec2(.020 + .050 * u, .2115 + .012 * sin(u * 2.6)); brow = max(brow, seg(q, a, a + vec2(.0115, .0030 - .0055 * u), .0021) * (.75 - .2 * u)); }
		c = mix(c, vec3(.27, .16, .09), brow * front);
		vec2 e = q - vec2(.044, .172); float lash = 0.0; for (int i = 0; i < 9; i++) { float a = 3.5 + float(i) * .31; vec2 d = vec2(cos(a), sin(a) * .62); lash = max(lash, seg(e, d * .0300, d * (.0368 + .002 * sin(float(i) * 2.0)) + vec2(.0014, 0.0), .00085)); }
		for (int i = 0; i < 11; i++) { float a = .35 + float(i) * .24; vec2 d = vec2(cos(a), sin(a) * .66); lash = max(lash, seg(e, d * .0305, d * .0390 + vec2(.0018, .0), .00095)); }
		c = mix(c, vec3(.13, .08, .05), lash * .85 * front);
		c *= mix(1.0, .55, front * smoothstep(.036, .028, length(e * vec2(1.0, 1.5))));
		// one long crack, from the hair over the left cheek
		vec2 w = p.xy; float k = max(seg(w, vec2(-.060, .262), vec2(-.071, .214), .0010), max(seg(w, vec2(-.071, .214), vec2(-.077, .150), .0012), max(seg(w, vec2(-.077, .150), vec2(-.058, .118), .0010), seg(w, vec2(-.077, .150), vec2(-.090, .128), .0008))));
		k *= own.a > .34 ? 0.0 : 1.0;
		if (own.a > .66) k = max(seg(w, vec2(.052, .270), vec2(.020, .226), .0011), max(seg(w, vec2(.020, .226), vec2(.031, .188), .0010), seg(w, vec2(.020, .226), vec2(-.006, .204), .0008)));
		c = mix(c, vec3(.06, .05, .05), k * front); r = mix(.30, .22, smoothstep(.10, .0, length(q - vec2(.0, .1)))); s = .55;
	} else if (part == 1) {
		float f = n3(vec3(p.x * 260.0, p.y * 60.0, p.z * 260.0)); c = mix(vec3(.105, .050, .022), vec3(.34, .185, .085), COLOR.r * .7 + .3 * f) * (.75 + .5 * f) * hair_of(own.r); r = .42; s = .45;
	} else if (part == 2) {
		float weave = n3(p * 900.0); if (COLOR.r > .9) { float hole = smoothstep(.62, .75, n3(p * 210.0)); c = vec3(.74, .70, .60) * (.75 + .3 * weave) * (1.0 - .45 * hole * near); r = 1.0; }
		else if (COLOR.r > .2) { c = vec3(.20, .045, .055) * (.8 + .4 * weave); r = .35; }
		else { vec3 g = floor(p * 95.0); float bud = step(.86, h3(g)) * smoothstep(.36, .20, length(fract(p * 95.0) - .5)); c = mix(vec3(.19, .25, .34) * (.75 + .45 * weave), vec3(.62, .55, .45), bud * near); c *= (.70 + .45 * COLOR.b) * dress_of(own.g); r = .95; }
		s = .2;
	} else if (part == 3) {
		if (COLOR.g > .5) { c = vec3(.018, .016, .018); r = .13; s = .7; } else if (COLOR.r > .5) { float rib = .85 + .15 * sin(atan(p.x - .03 * sign(p.x), p.z) * 46.0); c = vec3(.70, .67, .59) * rib; r = .95; s = .15; }
	} else if (part == 4) {
		vec3 d = normalize(p); float a = acos(clamp(d.z, -1.0, 1.0)), w = atan(d.y, d.x), up = asin(clamp(d.y, -1.0, 1.0));
		float th = n3(vec3(cos(w) * 24.0, sin(w) * 24.0, a * 9.0)), iris = smoothstep(.60, .585, a), pup = smoothstep(.27, .255, a);
		c = vec3(.80, .77, .70); c = mix(c, c * vec3(.8, .55, .5), smoothstep(.70, 1.0, n3(d * vec3(4.0, 34.0, 4.0))) * .35);
		vec3 i = mix(vec3(.10, .17, .24), vec3(.42, .50, .52), smoothstep(.25, .8, th) * smoothstep(.62, .30, a)); i *= mix(.35, 1.0, smoothstep(.60, .52, a)); c = mix(c, i, iris); c = mix(c, vec3(.004), pup);
		r = .06; s = .75; float lid = smoothstep(.68, .69, up);
		c = mix(c, vec3(.78, .66, .58) * (.92 + .1 * n3(d * 40.0)), lid); c = mix(c, vec3(.03, .02, .015), smoothstep(.655, .67, up) * smoothstep(.745, .72, up)); r = mix(r, .36, lid);
		EMISSION = c * glow * (1.0 - lid);
	}
	c *= mix(1.0, .80 + .35 * n3(p * 14.0 + own.b * 40.0), step(.02, own.b)) * (1.0 - .22 * own.b * step(.02, own.r));
	if (tiny) c *= .55;
	ALBEDO = c; ROUGHNESS = r; SPECULAR = s;
	if (part == 1) BACKLIGHT = vec3(.05, .025, .012);
}
