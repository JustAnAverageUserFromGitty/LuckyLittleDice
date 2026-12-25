shader_type canvas_item;
// And then they are in the picture itself. (f041.gd, the end)
#include "res://scripts/rooms/holes.gdshaderinc"
uniform float wide_=1.78;
uniform vec3 around:source_color=vec3(.30,.19,.15);
void fragment(){
	vec2 p=(UV-.5)*vec2(wide_,-1.);
	Hole h=hole_at(p,length(fwidth(p))*.7);
	float r=h.r*h.k;
	vec4 col=vec4(around*.4,0.);
	if(r>.001){
		vec3 round_=rim(p,h,r);
		float l=.5+round_.x*.6+round_.y*.9;
		col=vec4(around*clamp(l,.05,1.6),round_.z*.92);
		// between them there is less and less of the room
		float in_=smoothstep(r*1.03,r*.96,h.d);
		if(in_>0.){
			vec3 m;
			vec4 q=pocket(p,vec3(p*.35,-1.),h,r,around,him,m);
			float light=clamp(dot(m,normalize(vec3(-.35,.55,.75))),0.,1.);
			vec3 e=q.rgb*(.30+1.1*light)+vec3(1.)*pow(clamp(dot(m,normalize(vec3(-.25,.45,.86))),0.,1.),60.)*q.a*.9;
			col=mix(col,vec4(pow(max(e*vec3(.74,.60,.50),vec3(0.)),vec3(.80)),1.),in_);     // a flat picture gets no gamma of its own
		}
	}
	COLOR=col;
}
