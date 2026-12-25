shader_type spatial;
render_mode cull_back,diffuse_burley,blend_mix,depth_draw_never;
// The same holes, on top of whatever somebody is made of (material_overlay): a hand, a face.
#include "res://scripts/rooms/holes.gdshaderinc"
#include "res://scripts/rooms/people_noise.gdshaderinc"
uniform mat4 frame=mat4(1.);                 // world -> the frame of the hand or the face: x and y lie on it, z comes out of it
uniform vec4 only=vec4(-1.,-1.,1.,1.);       // from here to there
uniform vec3 skin:source_color=vec3(.55,.36,.27);
uniform float crawl=0.;                      // before anything opens it moves under there
varying vec3 at;
varying vec3 out_;
varying vec3 look;
void vertex(){
	at=(frame*MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	out_=normalize((frame*MODEL_MATRIX*vec4(NORMAL,0.)).xyz);
	look=(frame*vec4(CAMERA_POSITION_WORLD,1.)).xyz;
	POSITION=PROJECTION_MATRIX*(MODELVIEW_MATRIX*vec4(VERTEX+NORMAL*.00025,1.));
}
void fragment(){
	vec2 p=at.xy;
	vec3 up=normalize(out_);
	float here=smoothstep(.22,.55,up.z)*step(only.x,p.x)*step(p.x,only.z)*step(only.y,p.y)*step(p.y,only.w);
	Hole h=hole_at(p);
	float r=h.r*h.k*smoothstep(0.,.8,here);
	vec3 col=skin;
	vec3 n=up;
	float a=0.;
	float rough=.5;
	// goose flesh, and it wanders
	if(crawl>0.){
		float k=exp(-pow(h.d/(h.r*1.1),2.));
		float on=smoothstep(.35,.9,n3(vec3(p*60.,now*1.4)))*crawl*here;
		vec2 away=(p-h.c)/max(h.d,1e-5);
		n=normalize(n+vec3(away*(h.d/h.r)*k*2.2*on,0.));
		a=max(a,.34*k*on*(1.-h.k));
		col=mix(skin,vec3(1.,.92,.80),.25);
	}
	if(r>.0002){
		vec3 round_=rim(p,h,r);
		n=normalize(n+vec3(round_.xy,0.)*mix(.7,1.2,strain));
		col=mix(skin,vec3(.46,.20,.17),.55);
		a=max(a,round_.z*.62*here);
		float in_=smoothstep(r*1.03,r*.96,h.d);
		if(in_>0.){
			vec3 m;
			vec4 q=pocket(p,vec3(p,at.z)-look,h,r,skin,m);
			// a pocket stands on the skin, whichever way that lies
			vec3 x=normalize(vec3(1.,0.,0.)-up*up.x);
			vec3 y=cross(up,x);
			col=mix(col,q.rgb,in_);
			n=normalize(mix(n,normalize(x*m.x+y*m.y+up*m.z),in_));
			rough=mix(.5,mix(.5,.07,q.a),in_);
			a=max(a,in_);
		}
	}
	ALBEDO=col;
	ALPHA=a;
	ROUGHNESS=rough;
	SPECULAR=.5;
	NORMAL=normalize((VIEW_MATRIX*inverse(frame)*vec4(n,0.)).xyz);
}
