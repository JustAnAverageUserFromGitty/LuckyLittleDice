shader_type spatial;
render_mode unshaded,depth_draw_never,cull_disabled,shadows_disabled;
// Fire that runs along under the ceiling, upside down, ahead of the rest of it (F081).
#include "res://scripts/rooms/people_noise.gdshaderinc"
uniform float front=-99.;
uniform float heat=1.;
uniform float lead=2.6;                 // how far it is ahead of the flames on the floor
uniform float deep=0.;                  // which of the sheets this is, 0 the lowest
varying vec3 w;
void vertex(){w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
	float s=w.x>1.1?14.+w.x:-12.-w.z;
	float across=w.x>1.1?w.z:w.x;
	vec3 q=vec3(s*1.15-TIME*2.6,across*1.7,TIME*.9+deep*3.);
	float n=n3(q)*.55+n3(q*2.3+4.)*.30+n3(q*5.1)*.15;
	float past=front+lead+1.4*(n3(vec3(across*2.3,TIME*1.7,deep))-.5)-s;
	float edge=smoothstep(0.,1.7,past)*(1.-smoothstep(12.,15.,past));
	float f=smoothstep(.30+.06*deep,.78,n+.22*edge-.10)*edge*heat;
	vec3 c=mix(vec3(.35,.03,.0),vec3(1.,.28,.03),smoothstep(.05,.5,f));
	c=mix(c,vec3(1.,.72,.30),smoothstep(.5,.95,f));
	ALBEDO=c*(.75+.7*f);
	ALPHA=clamp(f*1.5,0.,1.)*smoothstep(.15,.6,-VERTEX.z);
}
