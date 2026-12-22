shader_type spatial;
render_mode unshaded,cull_disabled;
varying vec3 p;
void vertex(){p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
	float t=TIME*.64;
	float waves=sin(p.z*4.+t+sin(p.x*.6+t))+sin(p.z*8.-t+p.x*.72)+.65*sin(19.*p.z+t*3.+sin(p.x*2.));
	float moon=exp(-.09*abs(p.x-9.+sin(p.z*2.)*1.8));
	ALBEDO=vec3(.003,.012,.026)+vec3(.045,.16,.22)*moon*smoothstep(.55,2.65,waves);
}
