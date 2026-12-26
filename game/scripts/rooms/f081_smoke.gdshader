shader_type spatial;
render_mode depth_draw_never,cull_disabled,shadows_disabled,unshaded;
// The underside of the smoke (F081): some sheets, one above the other. It has an edge, one can look under it. gone: how far it has moved along.
#include "res://scripts/rooms/people_noise.gdshaderinc"
uniform float much=0.;                  // 0..1
uniform float front=-99.;
uniform float heat=0.;
uniform float gone=0.;
uniform float layer=0.;                 // 0 the lowest .. 1
varying vec3 w;
void vertex(){w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
	float s=w.x>1.1?14.+w.x:-12.-w.z;
	float across=w.x>1.1?w.z:w.x;
	vec3 q=vec3(s*.8-gone,across*1.1,TIME*.16+layer*2.7);
	q.xy+=.5*vec2(n3(q*1.3+7.),n3(q*1.3+19.));
	float n=n3(q)*.6+n3(q*2.7)*.4;
	float a=smoothstep(.62-.55*much-.35*layer,.98-.45*much-.35*layer,n);
	float glow=heat*exp(-max(0.,s-front)*.32)*(.5+.8*n);
	ALBEDO=mix(vec3(.006,.005,.005),vec3(.050,.045,.042),n*n)+vec3(.34,.085,.012)*glow*n;
	ALPHA=clamp(a*mix(.75,1.,layer)*smoothstep(0.,.25,much),0.,1.)*smoothstep(.05,.5,-VERTEX.z);
}
