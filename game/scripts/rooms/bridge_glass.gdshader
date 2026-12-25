shader_type spatial;
render_mode blend_premul_alpha, cull_back, depth_draw_never, shadows_disabled, diffuse_burley;
// One pane of the bridge, many of them (gorge.gd). A pane is a flat box 4 x .045 x 2.98 with its top at y 0; UV2 lies over its top.
// INSTANCE_CUSTOM: x how far it is broken (0..1), y 0 the attraction's own picture of a crack, 1 a real one, z its own dirt, w 1: it has fallen out, and what is left of it stands in the frame
uniform sampler2D show : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D real : filter_linear_mipmap_anisotropic, repeat_disable;
uniform float wet = .5;                       // dew
uniform float screen = 1.0;                   // the picture in the glass is lit: 1 on, 0 off
varying flat vec4 own;
varying vec3 at;
varying vec3 facing;
varying vec2 on;
float h(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5); }
float n(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() {
	own = INSTANCE_CUSTOM; facing = NORMAL; on = UV2;
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	float left_ = 0.0;
	if (own.w > .5) {                            // splinters round the frame, longer in the corners
		vec2 m = (.5 - abs(on - .5)) * vec2(4.0, 2.98); float along = m.x < m.y ? on.y * 2.98 : on.x * 4.0, d = min(m.x, m.y), tooth = along * 7.0 + own.z * 31.0 + (m.x < m.y ? 50.0 : 0.0) + (on.x > .5 ? 7.0 : 0.0) + (on.y > .5 ? 13.0 : 0.0);
		float a = h(vec2(floor(tooth), 3.0)), b = h(vec2(floor(tooth) + 1.0, 3.0)), long_ = mix(a, b, fract(tooth)) * .26 * step(.25, h(vec2(floor(tooth * .37), 8.0))) + .012; if (facing.y < .5 || d > long_) discard;
		left_ = .25 + .75 * smoothstep(.018, .0, long_ - d);
	}
	float top = smoothstep(.5, .9, facing.y), view = clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), far = length(VERTEX);
	float mirror = .010 + .85 * pow(1.0 - view, 4.6);
	vec2 q = at.xz + own.z * 17.0;
	// Nobody has cleaned it since it was laid: dust, a wiped arc, rubber marks, dew that is thicker towards the frame.
	float dust = n(q * 2.3) * .5 + n(q * 9.0) * .3 + n(q * 47.0) * .25, arc = smoothstep(.46, .62, sin(length(q - vec2(own.z * 3.0, 1.0)) * 5.0) * .5 + .5) * n(q * 1.1), rim = smoothstep(.30, .50, max(abs(on.x - .5), abs(on.y - .5)));
	float film = clamp(.012 * dust * dust + .010 * arc * dust + .045 * rim * dust, 0.0, .3) * top;
	vec2 g = q * 62.0, c = floor(g); vec2 o = vec2(h(c), h(c + 7.0)); float size = h(c + 3.0), drop = smoothstep(.36 * size, .20 * size, length(fract(g) - .3 - .4 * o)) * step(1.0 - wet * (.30 + .5 * rim), h(c + 11.0)) * top * smoothstep(5.0, 1.6, far);
	vec3 light = vec3(0.0); float a = 0.0, edge = 1.0 - top;
	vec3 body = vec3(.30, .52, .46); a = mix(.008, .62, edge) + film; vec3 col = body * (.012 + .5 * edge) + vec3(.62, .65, .63) * film * 6.0 * .16;
	float rough = mix(.045, .35, clamp(film * 5.0, 0.0, 1.0)); vec3 bump = vec3(0.0);
	if (left_ > 0.0) { col = mix(vec3(.008, .016, .014), vec3(.34, .42, .40), smoothstep(.62, 1.0, left_)); a = .10 + .55 * smoothstep(.55, 1.0, left_); rough = .10; }
	else if (own.x > .001 && top > .3) {
		// The picture is 2.62 m wide and the pane is 4: beyond its edge it goes on as in a mirror, and later.
		vec2 u = vec2((on.x - .5) * 1.527 + .5 - (own.y > 1.5 ? .378 : 0.0), on.y); float over = max(0.0, abs(u.x - .5) - .5); u.x = u.x < 0.0 ? -u.x : (u.x > 1.0 ? 2.0 - u.x : u.x);
		vec3 k = own.y < .5 ? texture(show, u).rgb : texture(real, u).rgb; k.b = min(.99, k.b + over * .9); k.rg *= own.y > 1.5 ? smoothstep(.10, .0, over) : 1.0; float grown = own.x * 1.12, there = smoothstep(grown, grown - .05, k.b), front = smoothstep(.06, 0.0, abs(k.b - grown)) * step(own.x, .98);
		float line = smoothstep(.16, .62, k.r) * there, net = smoothstep(.25, .8, k.g) * there;
		if (own.y < .5) {                        // a picture: flat, a little blue, made of small dots, and nothing on it catches the sun
			vec2 dots = abs(fract(on * vec2(1220.0, 1460.0) * .25) - .5); float raster = mix(1.0, smoothstep(.5, .32, max(dots.x, dots.y)) * 1.3, smoothstep(3.2, 1.2, far)); float s = (line * .85 + net * .5) * screen * raster; light += vec3(.62, .82, 1.0) * s * .62; a += s * .45;
		} else {                                 // broken: each edge throws back another piece of the sky, there is white dust in it, and light runs along it
			float spark = pow(n(q * 160.0 + VIEW.xy * 9.0), 5.0) * 5.0; float s = clamp(line + net * .8, 0.0, 1.0); col += vec3(.80, .88, .86) * s * (.34 + spark); a += s * .80; rough = mix(rough, .30, s);
			bump = vec3(n(q * 21.0) - .5, 0.0, n(q * 21.0 + 5.0) - .5) * there * .055 * smoothstep(.95, .2, k.b); light += vec3(.7, .9, .85) * front * line * .5;
		}
	}
	a = clamp(a + mirror + drop * .16, 0.0, 1.0);
	NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(bump + vec3(o.x - .5, 0.0, o.y - .5) * drop * .9, 0.0)).xyz);
	ALBEDO = col; ROUGHNESS = rough; SPECULAR = .22; METALLIC = 0.0; EMISSION = light;
	ALPHA = a;
}
