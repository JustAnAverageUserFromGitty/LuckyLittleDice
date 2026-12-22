// What decades on the seabed do to any surface: algae, rust stains, stony scale, barnacles,
// pits and chips. `p` is in metres on the object, `up` 0..1 how far it faces the surface.
// crust() changes colour and roughness and returns a height in metres for crust_bump().
float ch(vec3 q){ uvec3 v = uvec3(ivec3(q)+ivec3(65536)); uint n = v.x*1597334673u ^ v.y*3812015801u ^ v.z*2798796415u; n = (n^(n>>15u))*2246822519u; n ^= n>>13u; return float(n>>8u)/16777216.; }
uniform sampler3D crust_noise : filter_linear, repeat_enable;      // crust.gd, 64 random values a side
float cn(vec3 q){
	vec3 i = floor(q), f = fract(q);
	return textureLod(crust_noise, (i+f*f*(3.-2.*f)+.5)/64., 0.).r;
}
float cf(vec3 q){ return cn(q)*.5+cn(q*2.13+7.)*.27+cn(q*4.7+3.)*.15+cn(q*9.9+1.)*.08; }
float c2(vec3 q){ return cn(q)*.66+cn(q*2.3+7.)*.34; }    // for broad masks: half the cost
// Barnacles: x height of the cone, y dark mouth, z this shell's own shade.
vec3 shells(vec3 p, float cover){
	vec3 i = floor(p-.5), best = vec3(0.);
	for(int k = 0; k < 8; k++){
		vec3 c = i+vec3(float(k&1), float((k>>1)&1), float((k>>2)&1));
		float r = ch(c+31.);
		if(r > cover) continue;
		vec3 o = c+.5+(vec3(ch(c), ch(c+11.), ch(c+23.))-.5)*.5;
		float s = mix(.22, .47, ch(c+47.)), d = length(p-o)/s;
		if(d < 1. && 1.-d > best.x) best = vec3(1.-d, 1.-smoothstep(.2, .3, d), ch(c+59.));
	}
	return best;
}
float crust(vec3 p, float up, float unit, vec4 amount, inout vec3 c, inout float rough){
	// amount: algae, rust, stone, barnacles. unit: size in metres of one barnacle cell.
	vec3 q = p/unit;
	float big = c2(q*.045+5.), mid = cf(q*.21), fine = c2(q*1.5), grit = cn(q*9.);
	float h = (mid-.5)*.8+(fine-.5)*.26+(grit-.5)*.04;
	// Stony scale: pale, flaking plates with sharp broken edges.
	float plate = smoothstep(.50, .53, mid*.62+big*.38+(fine-.5)*.22)*amount.z;
	c = mix(c, mix(vec3(.17, .165, .145), vec3(.30, .29, .25), fine)*(.55+.7*grit), plate*.8);
	h += plate*.22;
	// Rust: bleeds out from under the plates and runs downwards.
	float run = c2(vec3(q.x*.55, q.y*.05, q.z*.55)+40.);
	float rust = smoothstep(.50, .64, run*.55+mid*.3+fine*.2)*amount.y*(1.-plate*.6);
	c = mix(c, mix(vec3(.065, .021, .010), vec3(.27, .095, .028), fine)*(.6+.7*grit), rust*.85);
	// Algae: a soft dark fur on what faces up, thin tongues elsewhere.
	float green = smoothstep(.42, .62, c2(q*.12+20.)*.7+up*.26+(fine-.5)*.35)*amount.x;
	c = mix(c, mix(vec3(.016, .034, .013), vec3(.095, .125, .035), fine*.75+grit*.35), green*.88);
	h += green*(grit-.3)*.14;
	// Pits and chips, some eaten right through the coat.
	float pit = smoothstep(.60, .72, c2(q*1.9+60.)+(grit-.5)*.10);
	c *= 1.-.45*pit;
	h -= pit*.3;
	float zone = amount.w > 0. ? smoothstep(.50, .62, c2(q*.08+80.)) : 0.;
	vec3 b = zone > .01 ? shells(q*1.15, .75*zone*amount.w) : vec3(0.);
	c = mix(c, mix(vec3(.22, .21, .18), vec3(.42, .40, .34), b.z)*(.35+.9*b.x)*(1.-.85*b.y), step(.001, b.x)*.92);
	h += b.x*.42*(1.-.8*b.y);
	rough = mix(rough, .95, clamp(max(max(plate, rust), max(green, step(.001, b.x))), 0., 1.));
	return h*unit;
}
// Bends the normal by a height read from neighbouring pixels, so it works on any mesh.
vec3 crust_bump(vec3 n, vec3 view_pos, float h, float strength){
	vec3 px = dFdx(view_pos), py = dFdy(view_pos);
	vec3 a = cross(py, n), b = cross(n, px);
	float det = dot(px, a);
	vec3 g = sign(det)*(dFdx(h)*a+dFdy(h)*b)*strength;
	float most = abs(det)*2.2;                       // no mirror-steep slopes at silhouettes
	g *= min(1., most/max(length(g), .0000001));
	return normalize(abs(det)*n-g);
}
