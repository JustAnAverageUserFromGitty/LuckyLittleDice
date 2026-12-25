shader_type spatial;
render_mode cull_back,diffuse_burley;
// Somebody papered over, as the wall behind is. The dots go on across them, and theirs open too.
#include "res://scripts/rooms/holes.gdshaderinc"
#include "res://scripts/rooms/people_noise.gdshaderinc"
uniform mat4 frame=mat4(1.);                 // world -> the frame of the hand or the face: x and y lie on it, z comes out of it
uniform vec4 only=vec4(-1.,-1.,1.,1.);       // from here to there
uniform float ink_=.13;
uniform float bare=0.;                       // 1: no paper on him any more, and no head: he has another (f041.gd)
uniform vec3 tone:source_color=vec3(.50,.35,.27);
uniform float hidden=0.;                     // 1: lit as the wall behind is, so that nobody sees there is anybody
uniform vec2 off=vec2(0.);                   // where on the wall this lies, so that the pattern goes on
uniform vec3 paper:source_color=vec3(.60,.62,.50);
uniform vec3 dot_:source_color=vec3(.44,.20,.19);
uniform sampler2D wet:filter_linear,repeat_disable;
uniform vec4 wet_at=vec4(0.,0.,0.,0.);
uniform float crawl=0.;                      // before anything opens it moves under there
varying vec3 at;
varying vec3 out_;
varying vec3 look;
void vertex(){
	at=(frame*MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	out_=normalize((frame*MODEL_MATRIX*vec4(NORMAL,0.)).xyz);
	look=(frame*vec4(CAMERA_POSITION_WORLD,1.)).xyz;
}
void fragment(){
	if(bare>.5&&UV.y>1.36&&abs(UV.x)<.13)discard;
	vec2 p=at.xy+off;
	vec3 up=normalize(out_);
	float here=smoothstep(.22,.55,up.z)*step(only.x,at.x)*step(at.x,only.z)*step(only.y,at.y)*step(at.y,only.w);
	Hole h=hole_at(p,length(fwidth(p))*.7);
	float r=h.r*h.k*smoothstep(0.,.8,here);
	float g=n3(vec3(p*420.,1.))*.5+n3(vec3(p*95.,4.))*.5;
	float old=n3(vec3(p*3.1,7.))*.6+n3(vec3(p*11.,2.))*.4;
	vec3 skin=paper*(.84+.22*g)*mix(vec3(1.),vec3(.90,.80,.62),smoothstep(.48,.80,old)*.7);
	float ink=smoothstep(h.r*1.02,h.r*.96,length(p-h.c-vec2(.0006,-.0004)))*(.86+.20*n3(vec3(p*700.,2.)));
	skin=mix(skin,mix(skin,dot_,mix(ink_,.86,smoothstep(0.,.5,h.k*here))),ink*(1.-smoothstep(.55,1.,h.k*here)));
	if(bare>.5)skin=tone*(.80+.40*g)*mix(vec3(1.),vec3(1.05,.80,.74),old);
	if(wet_at.z>wet_at.x&&bare<.5){
		vec2 w=(p-wet_at.xy)/(wet_at.zw-wet_at.xy);
		skin*=1.-.42*smoothstep(.12,.62,texture(wet,w).r*step(0.,min(w.x,w.y))*step(max(w.x,w.y),1.));
	}
	vec3 col=skin;
	vec3 n=up;
	float rough=.78;
	float in_all=0.;
	// goose flesh, and it wanders
	if(crawl>0.){
		float k=exp(-pow(h.d/(h.r*1.1),2.));
		float on=smoothstep(.35,.9,n3(vec3(p*60.,now*1.4)))*crawl*here;
		vec2 away=(p-h.c)/max(h.d,1e-5);
		n=normalize(n+vec3(away*(h.d/h.r)*k*2.2*on,0.));
	}
	if(r>.0002){
		vec3 round_=rim(p,h,r);
		n=normalize(n+vec3(round_.xy,0.)*mix(.7,1.2,strain));
		col=mix(col,mix(col*.62,dot_*.7,.35),round_.z*.8);
		rough=mix(rough,.42,round_.z);
		float in_=smoothstep(r*1.03,r*.96,h.d);
		in_all=in_;
		if(in_>0.){
			vec3 m;
			vec4 q=pocket(p,at-look,h,r,skin,him,m);
			// a pocket stands on the skin, whichever way that lies
			vec3 x=normalize(vec3(1.,0.,0.)-up*up.x);
			vec3 y=cross(up,x);
			col=mix(col,q.rgb,in_);
			n=normalize(mix(n,normalize(x*m.x+y*m.y+up*m.z),in_));
			rough=mix(rough,mix(.5,.07,q.a),in_);
		}
	}
	n=normalize(mix(n,vec3(0.,0.,1.),hidden*(1.-in_all)));
	ALBEDO=col;
	ROUGHNESS=rough;
	SPECULAR=.5;
	NORMAL=normalize((VIEW_MATRIX*inverse(frame)*vec4(n,0.)).xyz);
}
