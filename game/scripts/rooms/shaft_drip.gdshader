shader_type spatial;
render_mode unshaded,blend_add,cull_disabled,depth_draw_never,shadows_disabled;
// One drop of water falling down the shaft, again and again.
uniform float clock = 0.;
varying float a;
void vertex(){
	vec3 at=MODEL_MATRIX[3].xyz;
	float k=fract(at.y/97.+clock*.135);
	at.y=14.-k*k*150.;
	vec3 v=(VIEW_MATRIX*vec4(at,1.)).xyz,up=(VIEW_MATRIX*vec4(0.,1.,0.,0.)).xyz;
	float far=length(v);
	v+=up*VERTEX.y*(1.+k*2.)+vec3(1.,0.,0.)*VERTEX.x*max(1.,far*.09);
	a=smoothstep(60.,6.,far);
	POSITION=PROJECTION_MATRIX*vec4(v,1.);
}
void fragment(){ALBEDO=vec3(.20,.22,.21)*a*(1.-abs(UV.y*2.-1.));}
