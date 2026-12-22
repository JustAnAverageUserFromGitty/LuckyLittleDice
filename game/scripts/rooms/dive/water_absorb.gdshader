shader_type spatial;
render_mode unshaded, blend_mul, depth_test_disabled, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;
// Water absorbs red light first, then green, then blue. Every pixel is dimmed by the
// distance its light travelled through the water: from the diver's torch out and back.
uniform sampler2D depth_texture : hint_depth_texture, filter_nearest;
uniform vec3 extinction = vec3(.035, .0062, .0048);   // per metre: clear ocean water, red goes first
uniform float path = 1.;
// The light arriving on a thing: beyond `front` metres everything is still a black shape.
// The edge is ragged, so odd parts catch the light before the rest does.
uniform float front = 1000000.;
uniform float soft = 1.;
uniform float ragged = 0.;
float h3(vec3 q){ uvec3 v = uvec3(ivec3(q)+ivec3(65536)); uint n = v.x*1597334673u ^ v.y*3812015801u ^ v.z*2798796415u; n = (n^(n>>15u))*2246822519u; n ^= n>>13u; return float(n>>8u)/16777216.; }
float n3(vec3 q){
	vec3 i = floor(q), f = smoothstep(vec3(0.), vec3(1.), fract(q));
	return mix(mix(mix(h3(i), h3(i+vec3(1.,0.,0.)), f.x), mix(h3(i+vec3(0.,1.,0.)), h3(i+vec3(1.,1.,0.)), f.x), f.y),
		mix(mix(h3(i+vec3(0.,0.,1.)), h3(i+vec3(1.,0.,1.)), f.x), mix(h3(i+vec3(0.,1.,1.)), h3(i+vec3(1.,1.,1.)), f.x), f.y), f.z);
}

void vertex(){
	POSITION = vec4(VERTEX.xy*2., 1., 1.);
}
void fragment(){
	float z = texture(depth_texture, SCREEN_UV).r;
	vec4 v = INV_PROJECTION_MATRIX*vec4(SCREEN_UV*2.-1., z, 1.);
	float d = length(v.xyz/v.w);
	// The open water beyond everything (the sky shader) is already the colour of the water.
	ALBEDO = z <= 0.000001 ? vec3(1.) : exp(-extinction*d*path);
	if(front < 100000. && z > .000001 && d > 5.){
		vec3 w = (INV_VIEW_MATRIX*vec4(v.xyz/v.w, 1.)).xyz;
		float g = max(ragged*.16, 2.);
		float odd = n3(w/g)*.65+n3(w/g*2.7+9.)*.35-.5;
		ALBEDO *= mix(1., .025, smoothstep(front-soft, front+soft, d+odd*ragged)*smoothstep(5., 9., d));
	}
}
