shader_type spatial;
render_mode world_vertex_coords;
// A laid rope, three strands, through the points rope.gd works out. `run` is how much has gone by, so the lay travels with it.
uniform vec3 pts[34];
uniform float radius=.0135;
uniform float run=0.;
uniform float gap=.14;
uniform float fast=0.;
uniform float ring=0.;
uniform float clock=0.;
varying float along;
varying float turn;
vec3 curve(float u,out vec3 dir){
	float f=clamp(u,0.,32.999);int i=int(floor(f));float k=f-float(i);
	vec3 a=pts[max(i-1,0)],b=pts[i],c=pts[i+1],d=pts[min(i+2,33)];
	dir=normalize(.5*((c-a)+2.*k*(2.*a-5.*b+4.*c-d)+3.*k*k*(3.*b-a-3.*c+d))+vec3(0.,-1e-5,0.));
	return .5*(2.*b+k*(c-a)+k*k*(2.*a-5.*b+4.*c-d)+k*k*k*(3.*b-a-3.*c+d));
}
void vertex(){
	vec3 t;vec3 at=curve(UV.y*33.,t);
	at+=vec3(1.,0.,.6)*ring*sin(UV.y*PI)*(sin(clock*43.)*.7+sin(UV.y*TAU)*sin(clock*71.)*.4);      // still at both ends, like any string
	vec3 side=normalize(cross(t,vec3(0.,0.,1.)));vec3 up=cross(side,t);
	float a=UV.x*TAU;along=UV.y*33.*gap-run;turn=a;
	float lay=3.*a-along*62.;
	vec3 out_=side*cos(a)+up*sin(a);
	VERTEX=at+out_*radius*(.90+.13*cos(lay)*(1.-fast));
	NORMAL=normalize(out_+(up*cos(a)-side*sin(a))*.42*sin(lay)*(1.-fast)-t*.30*sin(lay)*(1.-fast));
}
float s1(float x){float i=floor(x),f=fract(x);f=f*f*(3.-2.*f);return mix(fract(sin(i*91.7)*4375.5),fract(sin((i+1.)*91.7)*4375.5),f);}
float h(vec2 p){vec3 q=fract(vec3(p.xyx)*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
void fragment(){
	float lay=3.*turn-along*62.,crest=mix(.5+.5*cos(lay),.55,fast);
	float fibre=h(vec2(floor(turn*9.+along*420.),floor(along*55.-turn*2.)));fibre=mix(fibre,.5,fast);
	vec3 c=mix(vec3(.13,.095,.055),vec3(.52,.42,.27),crest)*(.72+.45*fibre);
	c=mix(c,vec3(.10,.085,.07),.40*smoothstep(.45,.95,s1(along*2.3))*(1.-.6*fast));      // tarred, handled, wet
	ALBEDO=c;ROUGHNESS=.92;AO=mix(.45,1.,crest);
}
