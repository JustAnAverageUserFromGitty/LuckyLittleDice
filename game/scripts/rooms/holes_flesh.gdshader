shader_type spatial;
render_mode cull_back;
// A photographed face (tools/build_pitted.py) and small holes in it. COLOR: r how much of a hole there may be, g how deep in a fold.
#include "res://scripts/rooms/holes.gdshaderinc"
#include "res://scripts/rooms/people_noise.gdshaderinc"
uniform sampler2D skin:source_color,repeat_disable,filter_linear_mipmap_anisotropic;
uniform sampler2D pores:hint_normal,repeat_enable,filter_linear_mipmap_anisotropic;
uniform mat4 frame=mat4(1.);                 // world -> the frame of the face: x and y lie on it, z comes out of it
uniform vec2 off=vec2(0.);
uniform float crawl=0.;                      // something moves under it
varying vec3 at;
varying vec3 out_;
varying vec3 look;
varying vec4 mark;
void vertex(){
	mark=COLOR;
	at=(frame*MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	out_=normalize((frame*MODEL_MATRIX*vec4(NORMAL,0.)).xyz);
	look=(frame*vec4(CAMERA_POSITION_WORLD,1.)).xyz;
}
void fragment(){
	vec3 c=texture(skin,UV).rgb;
	c*=mix(.92,1.06,n3(at*90.))*mix(vec3(1.),vec3(1.05,.86,.82),smoothstep(.45,.8,n3(at*26.))*.6);
	c*=mix(vec3(1.),vec3(.45,.28,.24),mark.g*.7);
	vec2 p=at.xy+off;
	vec3 up=normalize(out_),n=up;
	// no two of them end along a line: a hole is either there or not
	float here=smoothstep(.14,.40,up.z);
	Hole h=hole_at(p,length(fwidth(p))*.7);
	here*=smoothstep(.30,.62,mark.r+(h.n-.5)*.35);
	if(crawl>0.){
		float on=smoothstep(.40,.9,n3(vec3(p*45.,now*1.2)))*crawl*here,k=exp(-pow(h.d/max(h.r*1.6,1e-5),2.));
		n=normalize(n+vec3((p-h.c)/max(h.r,1e-5)*k*1.3*on,0.));
	}
	float rough=.46+.12*n3(at*300.),in_,near_;
	pitted(p,at-look,up,here,h,him,c,n,rough,in_,near_);
	NORMAL=normalize((VIEW_MATRIX*inverse(frame)*vec4(n,0.)).xyz);
	vec3 map=texture(pores,UV*vec2(26.,26.)).rgb*2.-1.;
	NORMAL=normalize(NORMAL+(TANGENT*map.x+BINORMAL*map.y)*.55*(1.-in_));
	ALBEDO=c;
	ROUGHNESS=rough;
	SPECULAR=.45;
	SSS_STRENGTH=.22*(1.-in_);
	AO=mix(1.,.75,in_);
}
