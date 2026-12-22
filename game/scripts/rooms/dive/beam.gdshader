shader_type spatial;
render_mode unshaded, blend_add, depth_test_disabled, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;
// The torch beam as it hangs in the water: a soft circle, brightest in the middle,
// added up along every line of sight and cut off by whatever it hits. Everything is in camera
// space because the torch moves with the camera.
uniform sampler2D depth_texture : hint_depth_texture, filter_nearest;
uniform vec3 aim = vec3(0., 0., -1.);
uniform float power = 1.;
uniform float clock = 0.;

void vertex(){
	POSITION = vec4(VERTEX.xy*2., 1., 1.);
}
float h3(vec3 q){ uvec3 v = uvec3(ivec3(q)+ivec3(4096)); uint n = v.x*1597334673u ^ v.y*3812015801u ^ v.z*2798796415u; n = (n^(n>>15u))*2246822519u; return float(n>>8u)/16777216.; }
float n3(vec3 q){
	vec3 i = floor(q), f = smoothstep(vec3(0.), vec3(1.), fract(q));
	return mix(mix(mix(h3(i), h3(i+vec3(1.,0.,0.)), f.x), mix(h3(i+vec3(0.,1.,0.)), h3(i+vec3(1.,1.,0.)), f.x), f.y),
		mix(mix(h3(i+vec3(0.,0.,1.)), h3(i+vec3(1.,0.,1.)), f.x), mix(h3(i+vec3(0.,1.,1.)), h3(i+vec3(1.,1.,1.)), f.x), f.y), f.z);
}
void fragment(){
	float z = texture(depth_texture, SCREEN_UV).r;
	vec4 v = INV_PROJECTION_MATRIX*vec4(SCREEN_UV*2.-1., max(z, .000001), 1.);
	vec3 p = v.xyz/v.w;
	float end = min(length(p), 70.);
	vec3 dir = normalize(p);
	// Distance from the middle of the circle, as a slope. Same for every point on a sight line.
	float c = max(dot(dir, aim), .0001);
	float r = sqrt(max(1.-c*c, 0.))/c;
	float shape = .62*exp(-pow(r/.15, 2.))+.38*pow(1.-smoothstep(.02, .50, r), 2.);
	if(shape < .002) discard;
	float jit = fract(52.9829189*fract(dot(floor(FRAGCOORD.xy), vec2(.06711056, .00583715))));
	vec3 sum = vec3(0.);
	float last = .6;
	for(int i = 0; i < 14; i++){
		float s = .6*pow(max(end, .61)/.6, (float(i)+jit)/14.);
		float next = .6*pow(max(end, .61)/.6, (float(i)+1.)/14.);
		float silt = .45+1.1*n3(dir*s*vec3(.9, .9, .45)+vec3(0., clock*.03, clock*.06));
		sum += exp(-2.*s*vec3(.075, .016, .009))/(1.+s*.22)*silt*min(next-last, 6.);
		last = next;
	}
	ALBEDO = sum*shape*vec3(.40, .78, 1.)*power*.0062;
}
