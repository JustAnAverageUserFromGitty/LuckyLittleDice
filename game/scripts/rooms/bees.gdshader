shader_type spatial;
render_mode cull_disabled,diffuse_burley;
// Bees on the wing (F041). Each goes its own way round the middle, in short straight pieces with quick turns, as they do. Drawn as one.
// INSTANCE_CUSTOM: its own numbers. UV.x: 0 body, 1 wing.
uniform vec3 mid=vec3(0.);
uniform vec3 wide=vec3(1.);                  // how far from the middle
uniform float many=1.;                       // 0..1 of them are out
uniform float quick=1.;
uniform float rush=0.;                       // 0..1: all of them at the camera
varying float wing;
varying float along;
vec3 way(float t,vec4 q){
	vec3 a=vec3(sin(t*(1.1+q.x)+q.y*40.),sin(t*(1.7+q.z)+q.x*30.)*.75,cos(t*(1.3+q.y)+q.z*50.));
	vec3 b=vec3(sin(t*(4.3+3.*q.y)+q.w*9.),sin(t*(5.1+2.*q.x)+q.z*17.),cos(t*(3.7+3.*q.z)+q.x*23.))*.24;
	return (a*(.45+.75*q.w)+b);
}
void vertex(){
	vec4 q=INSTANCE_CUSTOM;
	wing=UV.x;
	along=VERTEX.z;
	float t=TIME*quick+q.w*31.;
	vec3 p=mid+way(t,q)*wide;
	vec3 f=mid+way(t+.03,q)*wide;
	p=mix(p,CAMERA_POSITION_WORLD+(p-CAMERA_POSITION_WORLD)*.12,rush);
	vec3 z=normalize(f-p+vec3(.0001));
	vec3 x=normalize(cross(vec3(0.,1.,0.),z));
	vec3 y=cross(z,x);
	vec3 v=VERTEX*step(q.x*.98+.01,many);
	if(wing>.5)v.y+=abs(v.x)*.9*sin(TIME*160.+q.y*9.);
	vec3 w=p+x*v.x+y*v.y+z*v.z;
	VERTEX=(inverse(MODEL_MATRIX)*vec4(w,1.)).xyz;
	vec3 n=x*NORMAL.x+y*NORMAL.y+z*NORMAL.z;
	NORMAL=normalize((inverse(MODEL_MATRIX)*vec4(n,0.)).xyz);
}
void fragment(){
	float band=step(.5,fract(along*260.));
	ALBEDO=wing>.5?vec3(.55,.56,.55):mix(vec3(.030,.020,.012),vec3(.34,.19,.045),band*step(along,.0015));
	ROUGHNESS=.5;
	if(wing>.5&&fract(FRAGCOORD.x*.5+FRAGCOORD.y*.5)>.25)discard;
}
