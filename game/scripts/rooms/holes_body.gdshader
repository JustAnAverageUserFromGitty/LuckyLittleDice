shader_type spatial;
render_mode cull_back,blend_mix,depth_draw_never;
// Small holes in anybody (material_overlay on people_skin.gdshader). They are painted by place, as the skin is: p0 is where a point was on
// the first body, so they go with every movement. Which two directions of it count is decided by how the skin lies there.
#include "res://scripts/rooms/holes.gdshaderinc"
#include "res://scripts/rooms/people_noise.gdshaderinc"
#include "res://scripts/rooms/people_real.gdshaderinc"
uniform vec3 tone:source_color=vec3(.80,.60,.49);
uniform vec4 spot_a=vec4(0.,0.,0.,0.);       // where, and how far round it. 0: everywhere
uniform vec4 spot_b=vec4(0.,0.,0.,0.);
uniform vec3 him_w=vec3(0.,1.6,0.);          // where he is, in the world
varying vec3 p0;
void vertex(){
	p0=vec3(UV,UV2.x);
	POSITION=PROJECTION_MATRIX*(MODELVIEW_MATRIX*vec4(VERTEX+NORMAL*.0004,1.));
}
void fragment(){
	vec3 g=abs(normalize(cross(dFdx(p0),dFdy(p0))+1e-12));
	float most=max(g.x,max(g.y,g.z)),next=g.x+g.y+g.z-most-min(g.x,min(g.y,g.z));
	vec2 p=g.z>=most?p0.xy:(g.x>=most?p0.zy+vec2(3.3,0.):p0.xz+vec2(0.,5.1));
	float where_=spot_a.w<=0.?1.:max(smoothstep(spot_a.w,spot_a.w*.6,distance(p0,spot_a.xyz)),spot_b.w<=0.?0.:smoothstep(spot_b.w,spot_b.w*.6,distance(p0,spot_b.xyz)));
	Hole h=hole_at(p,length(fwidth(p))*.7);
	float here=smoothstep(.02,.20,most-next)*smoothstep(.30,.62,where_+(h.n-.5)*.35);
	if(here<=0.||h.k<=0.)discard;
	vec3 a=dFdx(VERTEX),b=dFdy(VERTEX);
	vec2 c=dFdx(p),d=dFdy(p);
	vec3 bp=cross(b,NORMAL),ap=cross(NORMAL,a),x=normalize(bp*c.x+ap*d.x),y=normalize(bp*c.y+ap*d.y),up=NORMAL;
	vec3 v=normalize(VERTEX),e=(VIEW_MATRIX*vec4(him_w,1.)).xyz-VERTEX;
	float blotch=n3(p0*55.)*.5+n3(p0*140.)*.3+n3(p0*14.)*.4;
	vec3 col=tone*mix(.92,1.07,blotch)*blotched(p0,lies(p0),.85),n=vec3(0.,0.,1.);
	float rough=.50+.10*blotch,in_,near_;
	pitted(p,vec3(dot(v,x),dot(v,y),dot(v,up)),vec3(0.,0.,1.),here,h,vec3(p,0.)+vec3(dot(e,x),dot(e,y),dot(e,up)),col,n,rough,in_,near_);
	ALBEDO=col;
	ALPHA=near_;
	ROUGHNESS=rough;
	SPECULAR=.42;
	NORMAL=normalize(x*n.x+y*n.y+up*n.z);
}
