shader_type spatial;
render_mode cull_disabled,diffuse_burley;
// Mr. Bell's veil: black netting from the brim of his hat to his shoulders. lift 0 down, 1 up over the brim.
uniform float lift=0.;
void vertex(){
	float v=VERTEX.y;                          // 0 the hem, 1 the brim
	float front=smoothstep(-.35,.45,VERTEX.z);
	float k=lift*front;
	float r=mix(mix(.172,.200,v)+.010*sin(atan(VERTEX.x,VERTEX.z)*9.+v*3.)*(1.-v),.205+.018*sin(v*3.14),k);
	float hem=mix(-.245,.118,k);
	VERTEX=vec3(VERTEX.x*r,mix(hem,.082,v)+.03*k*sin(v*3.14),VERTEX.z*r+.02*k*(1.-v));
}
void fragment(){
	vec2 u=UV*vec2(260.,70.);
	vec2 g=abs(fract(u)-.5);
	float w=max(fwidth(u.x),fwidth(u.y));
	float line=step(.34,max(g.x,g.y));
	float blur=smoothstep(.35,.9,w);
	float solid_=mix(line,step(.50,fract(sin(dot(floor(FRAGCOORD.xy),vec2(12.99,78.23)))*43758.5)),blur);
	if(solid_<.5)discard;
	ALBEDO=vec3(.012,.012,.013);
	ROUGHNESS=.8;
	SPECULAR=.2;
}
