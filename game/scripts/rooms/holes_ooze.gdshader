shader_type spatial;
render_mode blend_mix,cull_disabled,depth_draw_opaque;
// What runs out of the holes: thin, clouded, yellow, a drop at its front. No blood. (holes.gd, ooze)
// UV: x across -1..1, y metres from the hole. UV2: x how wide, y when it begins. COLOR: r how far it goes, g the dome, b anybody's guess.
#include "res://scripts/rooms/people_noise.gdshaderinc"
uniform float run=0.;                        // seconds
uniform float now=0.;
varying float far;
varying float front;
varying vec3 at;
void vertex(){
	at=VERTEX;
	float u=max(0.,run-UV2.y);
	// it wells up, waits, then goes in jerks
	float s=smoothstep(.35,1.,u)*.12+.88*(1.-exp(-max(0.,u-.8)*.75));
	front=COLOR.r*(s+.03*sin(u*4.+COLOR.b*9.)*smoothstep(.8,1.4,u)*(1.-s));
	float d=front-UV.y;
	float drop=exp(-pow((d-UV2.x*1.0)/(UV2.x*1.3),2.));
	float w=UV2.x*(.42+.18*n3(vec3(UV.y*900.,COLOR.b*50.,1.))+.85*drop)*smoothstep(-.0004,UV2.x*.9,d);
	VERTEX+=CUSTOM0.xyz*w+NORMAL*COLOR.g*w*(.38+.45*drop);
	far=d;
}
void fragment(){
	if(far<=0.)discard;
	float edge=1.-abs(UV.x);
	float g=n3(at*700.);
	ALBEDO=mix(vec3(.50,.37,.17),vec3(.72,.62,.38),g*.7);
	ALPHA=smoothstep(0.,.35,edge)*mix(.42,.74,smoothstep(.2,1.,edge));
	ROUGHNESS=.05;
	SPECULAR=.7;
}
