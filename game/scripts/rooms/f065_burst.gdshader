shader_type spatial;
render_mode cull_disabled;
// Plaster that has been hit from behind (F065): four knuckles stand out in it, the paper round them has burst, and cracks run away from there.
#include "res://scripts/rooms/people_noise.gdshaderinc"
uniform float out_=0.;
varying vec2 p;
varying vec3 w;
float bump(vec2 q){
	float h=0.;
	for(int i=0;i<4;i++){
		vec2 c=vec2(-.066+.044*float(i),.012*sin(float(i)*2.1+.6));
		h+=exp(-dot(q-c,q-c)/.00042)*(1.-.16*abs(float(i)-1.3));
	}
	return h*.55+.75*exp(-dot(q*vec2(1.,1.5),q*vec2(1.,1.5))/.011);
}
void vertex(){
	p=VERTEX.xy;
	float h=bump(p);
	float d=.0025;
	vec2 g=vec2(bump(p+vec2(d,0.))-h,bump(p+vec2(0.,d))-h)/d*.052*out_;
	VERTEX.z+=h*.052*out_+.0015;
	NORMAL=normalize(vec3(-g,1.));
	w=vec3(p*60.,1.);
}
void fragment(){
	float r=length(p*vec2(.86,1.12));
	float a=atan(p.y,p.x);
	// the paper is gone from here, with a torn edge
	float torn=.108+.050*n3(vec3(cos(a)*2.3,sin(a)*2.3,3.))+.016*n3(vec3(p*95.,1.))+.010*n3(vec3(p*260.,5.));
	float bare=1.-smoothstep(torn-.0015,torn+.0015,r*mix(1.8,1.,out_));
	float lip=smoothstep(torn-.012,torn-.002,r)*bare;
	// cracks: a few long ones, and they are not straight
	float line=0.;
	for(int i=0;i<9;i++){
		float b=float(i)*.698+.55*sin(float(i)*3.7);
		vec2 dir=vec2(cos(b),sin(b));
		float along=dot(p,dir);
		float off=dot(p,vec2(-dir.y,dir.x))+.020*(n3(vec3(along*26.,float(i)*7.,1.))-.5)+.007*(n3(vec3(along*95.,float(i)*3.,2.))-.5);
		float ends=(.17+.12*fract(float(i)*.618))*out_;
		line=max(line,step(.012,along)*(1.-smoothstep(.0,.0021*(1.-smoothstep(.3*ends,ends,along)),abs(off)))*step(along,ends));
	}
	float grain=n3(vec3(p*420.,3.))*.5+n3(vec3(p*130.,7.))*.5;
	vec3 plaster=mix(vec3(.20,.18,.15),vec3(.40,.37,.31),grain)*(.72+.55*smoothstep(.1,1.,bump(p)));
	vec3 c=mix(plaster,vec3(.46,.43,.35),lip*.8);
	// the hanging edge of the paper throws a shadow along the top
	c*=1.-.65*smoothstep(torn-.030,torn-.006,r)*smoothstep(-.2,.7,sin(a));
	c=mix(c,vec3(.02,.017,.013),line*.92);
	NORMAL=normalize(NORMAL+vec3(n3(vec3(p*150.,4.))-.5,n3(vec3(p*150.,9.))-.5,0.)*.55);
	ALBEDO=c;
	ROUGHNESS=.96;
	SPECULAR=.12;
	ALPHA=max(bare,line*.85)*step(.02,out_);
	ALPHA_SCISSOR_THRESHOLD=.4;
}
