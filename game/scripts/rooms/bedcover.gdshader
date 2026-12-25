shader_type spatial;
render_mode cull_disabled,diffuse_burley,skip_vertex_transform;
// Somebody under a bed cover (f065_it.gd). Nothing here is drawn: tools/build_shroud.py let a heavy cover fall on a body, and walked, bent and threw it.
// Every point of every frame lies in two pictures: where it is, and which way it faces with how much light its fold holds.
uniform sampler2D at : filter_nearest, repeat_disable;
uniform sampler2D side : filter_nearest, repeat_disable;
uniform int points = 1;
uniform ivec2 bends = ivec2(1, 30);     // first frame, how many
uniform ivec2 walks = ivec2(31, 60);
uniform ivec2 throws = ivec2(91, 16);
uniform float going = 0.;    // 0 it stands, 1 it walks
uniform float stride = 0.;   // where it is in a pair of steps, 0 to 1
uniform float bent = 0.;     // 1: down before his face
uniform float rush = 0.;     // 1: thrown forward, both arms up
uniform float turn = 0.;     // its head, to one side
uniform float tilt = 0.;     // its ear, to a shoulder
uniform vec3 mouth = vec3(0., 1.5, .15);
uniform vec3 ahead = vec3(0., 0., 1.);
uniform float suck = 0.;     // it breathes in, and the cloth goes with it
uniform float shake = 0.;
uniform float whole = 0.;    // 1: the light falls on all of it. 0: on its face
uniform bool skin = false;
uniform sampler2D tone : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D weave : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
varying float hollow;
varying vec3 rest;
float h(vec2 p) { vec3 q = fract(vec3(p.xyx) * .1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }     // no sine: two corners of the same cell must agree
float n(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3. - 2. * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
ivec2 cell(int f, int id) { int k = f * points + id; return ivec2(k % 4096, k / 4096); }
void take(int id, float f, ivec2 clip, bool round_, out vec3 p, out vec4 s) {
	int a = int(floor(f)), b = a + 1;
	if (round_) { a = a % clip.y; b = b % clip.y; } else { a = clamp(a, 0, clip.y - 1); b = clamp(b, 0, clip.y - 1); }
	float k = fract(f);
	p = mix(texelFetch(at, cell(clip.x + a, id), 0).xyz, texelFetch(at, cell(clip.x + b, id), 0).xyz, k);
	s = mix(texelFetch(side, cell(clip.x + a, id), 0), texelFetch(side, cell(clip.x + b, id), 0), k);
}
void vertex() {
	rest = VERTEX;
	vec3 p = VERTEX, q; vec4 s = texelFetch(side, cell(0, VERTEX_ID), 0), r;
	if (bent > .001) { take(VERTEX_ID, bent * float(bends.y - 1), bends, false, q, r); float k = smoothstep(0., .08, bent); p = mix(p, q, k); s = mix(s, r, k); }
	if (going > .001) { take(VERTEX_ID, stride * float(walks.y), walks, true, q, r); p = mix(p, q, going); s = mix(s, r, going); }
	if (rush > .001) { take(VERTEX_ID, rush * float(throws.y - 1), throws, false, q, r); float k = smoothstep(0., .12, rush); p = mix(p, q, k); s = mix(s, r, k); }
	vec3 m = s.xyz * 2. - 1.;
	if (!skin) {
		vec3 d = p - mouth; d -= ahead * dot(d, ahead) * .5;
		float in_ = exp(-dot(d, d) / .00050);
		p -= ahead * in_ * (.010 + suck * .020);
		s.a *= 1. - .80 * in_ * clamp(.45 + suck, 0., 1.);
		// No eyes. Where they would be the cloth goes in.
		vec3 across = normalize(cross(vec3(0., 1., 0.), ahead)), high = cross(ahead, across);
		for (int i = 0; i < 2; i++) {
			d = p - (mouth + high * .076 + across * (i == 0 ? .033 : -.033)); d -= ahead * dot(d, ahead) * .6;
			in_ = exp(-pow(dot(d, across) / .019, 2.) - pow(dot(d, high) / .014, 2.) - pow(dot(d, ahead) / .05, 2.));
			p -= ahead * in_ * .013; s.a *= 1. - .66 * in_;
		}
		// Its head goes round its own neck, and what lies on it goes too.
		float up = smoothstep(1.38, 1.52, rest.y);
		vec3 neck = mouth - ahead * .10 - vec3(0., .07, 0.);
		vec3 v = p - neck; float c = cos(turn * up), z = sin(turn * up);
		v = vec3(c * v.x + z * v.z, v.y, -z * v.x + c * v.z); m = vec3(c * m.x + z * m.z, m.y, -z * m.x + c * m.z);
		c = cos(tilt * up); z = sin(tilt * up);
		v = vec3(c * v.x - z * v.y, z * v.x + c * v.y, v.z); m = vec3(c * m.x - z * m.y, z * m.x + c * m.y, m.z);
		p = v + neck;
		p.x += .004 * sin(TIME * 1.1 + rest.y * 3.) * smoothstep(1.2, .2, rest.y) + shake * .005 * sin(TIME * 61. + rest.y * 9.);
	}
	vec3 w = p - mouth;
	hollow = s.a * mix(smoothstep(.030, .004, dot(w, w)), 1., whole);
	VERTEX = (MODELVIEW_MATRIX * vec4(p, 1.)).xyz;
	NORMAL = normalize(MODELVIEW_NORMAL_MATRIX * normalize(m));
}
// The weave, without a tangent in the mesh.
vec3 woven(vec3 up, vec3 v, vec2 uv, vec3 map, float deep) {
	vec3 a = dFdx(v), b = dFdy(v); vec2 c = dFdx(uv), d = dFdy(uv);
	vec3 bp = cross(b, up), ap = cross(up, a), t = bp * c.x + ap * d.x, o = bp * c.y + ap * d.y;
	float k = inversesqrt(max(max(dot(t, t), dot(o, o)), 1e-12));
	map = map * 2. - 1.; map.z = sqrt(max(0., 1. - dot(map.xy, map.xy)));
	return normalize(t * k * map.x * deep + o * k * map.y * deep + up * map.z);
}
void fragment() {
	if (skin) {
		// Bare feet that have been walking for a long time.
		float dirt = smoothstep(.085, .0, rest.y + .035 * n(rest.xz * 40.)) * .8 + .18 * n(rest.xy * 23. + rest.z * 17.);
		vec3 c = mix(vec3(.47, .33, .27), vec3(.36, .22, .21), n(rest.xy * 31. + rest.z * 29.) * .7);
		c = mix(c, vec3(.30, .30, .37), .35 * smoothstep(.62, .75, n(vec2(rest.y * 9., rest.x * 70. + rest.z * 30.))));
		ALBEDO = mix(c, vec3(.075, .060, .048), clamp(dirt, 0., .92)) * hollow; ROUGHNESS = .62; SPECULAR = .35;
	} else {
		vec3 c = texture(tone, UV * 2.3).rgb; float g = dot(c, vec3(.33));
		c = mix(vec3(g), c, .35) * vec3(.74, .80, .68) * .78;
		// Old. The middle is worn thin, somebody has lain under it for years, and the hem has been over floors.
		float old = n(UV * 3.1) * .6 + n(UV * 9. + 4.) * .4; c *= .72 + .46 * old;
		c = mix(c, c * vec3(.62, .50, .36), smoothstep(.55, .80, n(UV * 2.2 + 11.)) * .75);
		vec2 e = vec2(1.15, 1.31) - abs(UV - vec2(0., 0.)); float rim_ = min(e.x, e.y);
		c *= 1. - .45 * smoothstep(.16, .0, rim_) * (.5 + n(UV * 14.)); c *= 1. - .5 * exp(-pow((rim_ - .030) / .0035, 2.));
		ALBEDO = c * hollow; ROUGHNESS = .97; SPECULAR = .12;
		NORMAL = woven(NORMAL, VERTEX, UV * 2.3, texture(weave, UV * 2.3).rgb, 1.25);
		// A little of the lamp comes through a cloth this old.
		BACKLIGHT = c * .10 * hollow; RIM = .22; RIM_TINT = .8;
	}
}
