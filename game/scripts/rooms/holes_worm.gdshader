shader_type spatial;
render_mode diffuse_burley;
// What lives in them: pale, soft, in rings like a caterpillar, long. It goes in and out as it likes.
// INSTANCE_CUSTOM: r when it comes, g how it leans, b how long, a its own beat.
#include "res://scripts/rooms/people_noise.gdshaderinc"
uniform float out_=0.;                       // 0 all of them inside, 1 all of them have been out
uniform float all_=0.;                       // 1: no more in and out, all the way
uniform float now=0.;
uniform vec3 tone:source_color=vec3(.76,.66,.49);
varying float along;
varying float mine;
varying float round_;
void vertex(){
	vec4 q=INSTANCE_CUSTOM;
	along=VERTEX.z;
	mine=q.a;
	float come=smoothstep(q.r*.7,q.r*.7+.3,out_);
	float s=now*(.9+1.3*q.a)+q.a*40.;
	// out a good way, a little back, right in, and out again
	float go=.42+.34*sin(s)+.24*sin(s*2.3+q.g*6.);
	float k=mix(come*clamp(go,0.,1.),1.,all_)*mix(.45,1.,q.b);
	float z=VERTEX.z;
	// and it goes by drawing itself together: a wave of thick rings runs along it
	float wave=sin(z*11.-now*(4.+3.*q.a)-q.a*6.);
	float ring=pow(.5+.5*sin(z*92.),.6);
	VERTEX.xy*=(.90+.16*ring*smoothstep(1.,.9,z))*(1.+.17*wave);
	round_=ring;
	VERTEX.x+=(sin(s*1.7)*2.6+(q.g-.5)*7.)*z*z*k;
	VERTEX.y+=(cos(s*1.3+1.)*2.4-3.4*q.b)*z*z*k;
	VERTEX.z=z+wave*.012-1.05*(1.-k);
}
void fragment(){
	float g=n3(vec3(UV*vec2(9.,40.),mine*30.));
	vec3 col=tone*(.78+.30*g)*mix(vec3(.80,.62,.50),vec3(1.),round_);
	col=mix(col,vec3(.42,.27,.17),smoothstep(.16,.10,abs(UV.x-.25))*.45);       // what it has eaten shows through the back
	col=mix(col,vec3(.40,.22,.15),smoothstep(.10,.0,along)*.6);
	float head=smoothstep(.955,.965,along);
	col=mix(col,vec3(.21,.095,.045)*(.7+.6*g),head);
	ALBEDO=col;
	ROUGHNESS=mix(.26,.14,head);
	SPECULAR=.55;
	SSS_STRENGTH=.25*(1.-head);
	BACKLIGHT=vec3(.26,.15,.09)*(1.-head);
}
