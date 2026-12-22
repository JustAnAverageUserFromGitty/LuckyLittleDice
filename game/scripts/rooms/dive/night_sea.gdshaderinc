// The colour of the water seen along a direction. Shared by the sky and by the in-scatter
// pass, so distant things fade into exactly the water behind them.
// Matched to the user's reference pictures (2026-12-18): bright teal from above, blue-green at
// eye level, almost black below; the room shifts the three colours toward deep blue with depth.
uniform vec3 crown = vec3(.004, .46, .58);
uniform vec3 level = vec3(.0012, .05, .088);
uniform vec3 abyss = vec3(.0005, .005, .0105);
uniform float light = 1.;      // how much daylight-like glow is left at this depth
uniform float ripple = 0.;     // clock for the slow shafts near the top, 0 = still

vec3 sea_color(vec3 dir, bool window){
	float y = dir.y;
	vec3 c = mix(abyss, level, pow(smoothstep(-.78, .16, y), 1.25));
	float up = smoothstep(-.02, .92, y);
	if(window){
		// Broad, soft shafts that lean and drift: the surface moving far overhead.
		float a = atan(dir.x, -dir.z);
		float s = sin(a*9.+ripple*.11)*sin(a*5.3-ripple*.07+1.7)*.5+sin(a*17.-ripple*.16)*.25;
		up *= 1.+.16*s*smoothstep(.1, .5, y)*(1.-smoothstep(.75, 1., y));
	}
	c = mix(c, crown, pow(up, 1.55));
	return c*light;
}
