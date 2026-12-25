// What lies between his eyes and the bottom (gorge.gd sets it for everything down there).
// deeper: how far the bottom has gone away while he looked at it. 0 as it is, 1 twice as deep, and so on. Nothing near the deck moves.
uniform float deeper = 0.0;
uniform vec3 to_sun = vec3(.74, .46, -.49);
uniform vec3 cold : source_color = vec3(.52, .62, .68);
uniform vec3 warm : source_color = vec3(1.0, .86, .68);
uniform float haze = .00115;              // of the air, per metre
uniform float lake = .0115;               // of the mist that lies at the bottom
uniform float level = -196.0;            // how high that stands
uniform float dim = 1.0;                 // 1 morning, 0 before it
float sunk(float y) { float d = max(0.0, -14.0 - y); return y - deeper * d * smoothstep(0.0, 60.0, d); }
float gh(vec2 q) { return fract(sin(dot(q, vec2(127.1, 311.7))) * 43758.5453); }
float gn(vec2 q) { vec2 i = floor(q), f = fract(q); f = f * f * (3.0 - 2.0 * f); return mix(mix(gh(i), gh(i + vec2(1, 0)), f.x), mix(gh(i + vec2(0, 1)), gh(i + vec2(1, 1)), f.x), f.y); }
// at: the point in the world, as built (not sunk). eye: where he is. now: seconds
vec4 air(vec3 at, vec3 eye, float now) {
	vec3 d = at - eye; float far = length(d);
	float bank = gn(at.xz * .008 + vec2(now * .010, 0.0)) * .65 + gn(at.xz * .023 - vec2(now * .014, now * .006)) * .35;
	float top = level + 78.0 * (bank - .42), H = 15.0;
	// how much of the lake the look goes through: it thins out upwards
	float a = exp(-max(0.0, at.y - top) / H), b = exp(-max(0.0, eye.y - top) / H), dy = max(1.0, abs(eye.y - at.y)), through = far * H * abs(a - b) / dy + max(0.0, top - at.y) * far / dy;
	float k = 1.0 - exp(-far * haze - through * lake);
	float glow = pow(max(0.0, dot(d / max(far, .01), normalize(to_sun))), 5.0);
	return vec4(mix(cold, warm, clamp(glow * .85 + .10, 0.0, 1.0)) * mix(.16, .80, dim) * (1.0 + .55 * glow), clamp(k, 0.0, 1.0));
}
