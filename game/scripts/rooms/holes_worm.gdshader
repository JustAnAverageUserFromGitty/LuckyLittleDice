shader_type spatial;
render_mode diffuse_burley;
// What lives in them: pale, soft, ringed, as long as a finger is wide or longer. INSTANCE_CUSTOM: r when it comes, g how it leans, b how long, a its own beat.
#include "res://scripts/rooms/people_noise.gdshaderinc"
uniform float out_=0.;                       // 0 all of them inside, 1 all of them out
uniform float now=0.;
uniform vec3 tone:source_color=vec3(.70,.60,.47);
varying float along;
varying float mine;
void vertex(){
	vec4 q=INSTANCE_CUSTOM;
	along=VERTEX.z;
	mine=q.a;
	float k=smoothstep(q.r*.7,q.r*.7+.3,out_)*mix(.55,1.,q.b);
	float z=VERTEX.z;
	float ring=1.+.10*sin(z*46.)*smoothstep(1.,.8,z);
	float pulse=1.+.13*sin(z*9.-now*5.-q.a*6.);
	VERTEX.xy*=ring*pulse;
	float s=now*(1.6+1.7*q.a)+q.a*40.;
	// the end of it feels about
	VERTEX.x+=(sin(s)*.16+(q.g-.5)*.40)*z*z*k;
	VERTEX.y+=(cos(s*.83+1.)*.15-.10*q.b)*z*z*k;
	VERTEX.z=z-1.06*(1.-k);
}
void fragment(){
	float g=n3(vec3(UV*9.,mine*30.));
	vec3 col=tone*(.80+.35*g);
	col=mix(col,vec3(.44,.24,.17),smoothstep(.10,.0,along)*.7);
	col=mix(col,vec3(.13,.055,.035),smoothstep(.955,.985,along));
	ALBEDO=col;
	ROUGHNESS=.22;
	SPECULAR=.55;
	BACKLIGHT=vec3(.30,.16,.10);
}
