shader_type spatial;
render_mode cull_back,blend_mix,depth_draw_never;
// The same holes in his own hand (material_overlay). The skin between them is painted exactly as skin.gdshader paints it.
#include "res://scripts/rooms/holes.gdshaderinc"
uniform mat4 frame=mat4(1.);                 // world -> the frame of the hand: x and y lie on it, z comes out of it
uniform vec4 only=vec4(-1.,-1.,1.,1.);       // from here to there
uniform vec3 tone:source_color=vec3(.655,.478,.392);
uniform float crawl=0.;                      // before anything opens it moves under there
varying vec3 at;
varying vec3 out_;
varying vec3 look;
varying vec3 s;
float h3(vec3 q){return fract(sin(dot(q,vec3(127.1,311.7,74.7)))*43758.5);}
float n3(vec3 q){
	vec3 i=floor(q),f=fract(q);f=f*f*(3.-2.*f);
	return mix(mix(mix(h3(i),h3(i+vec3(1,0,0)),f.x),mix(h3(i+vec3(0,1,0)),h3(i+vec3(1,1,0)),f.x),f.y),mix(mix(h3(i+vec3(0,0,1)),h3(i+vec3(1,0,1)),f.x),mix(h3(i+vec3(0,1,1)),h3(i+vec3(1,1,1)),f.x),f.y),f.z);
}
void vertex(){
	s=vec3(UV*9.,UV.x*3.);
	at=(frame*MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	out_=normalize((frame*MODEL_MATRIX*vec4(NORMAL,0.)).xyz);
	look=(frame*vec4(CAMERA_POSITION_WORLD,1.)).xyz;
	POSITION=PROJECTION_MATRIX*(MODELVIEW_MATRIX*vec4(VERTEX+NORMAL*.00025,1.));
}
void fragment(){
	float crease=smoothstep(.50,.60,COLOR.r),blotch=n3(s*22.)*.6+n3(s*60.)*.4;
	vec3 c=tone*mix(.86,1.10,blotch);
	c=mix(c,c*vec3(1.12,.80,.76),COLOR.g*.55);
	c*=mix(1.,1.08,smoothstep(.50,.42,COLOR.r));
	c=mix(c,c*vec3(.52,.36,.32),crease*.75);
	vec2 p=at.xy;
	vec3 up=normalize(out_),n=up;
	Hole h=hole_at(p,length(fwidth(p))*.7);
	float here=smoothstep(.20,.50,up.z)*step(only.x,p.x)*step(p.x,only.z)*step(only.y,p.y)*step(p.y,only.w)*smoothstep(.55,.25,COLOR.b);
	float a=0.;
	if(crawl>0.){
		// goose flesh, and it wanders
		float k=exp(-pow(h.d/max(h.r*1.5,1e-5),2.)),on=smoothstep(.35,.9,n3(vec3(p*60.,now*1.4)))*crawl*here;
		n=normalize(n+vec3((p-h.c)/max(h.r,1e-5)*k*1.5*on,0.));
		a=min(1.,2.5*k*on);
	}
	float rough=mix(.50,.62,blotch),in_,near_;
	pitted(p,at-look,up,here,h,him,c,n,rough,in_,near_);
	ALBEDO=c;
	ALPHA=max(a,near_);
	ROUGHNESS=rough;
	SPECULAR=.42;
	NORMAL=normalize((VIEW_MATRIX*inverse(frame)*vec4(n,0.)).xyz);
}
