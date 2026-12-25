shader_type spatial;
render_mode cull_disabled;
// A photographed eye (tools/build_pitted.py) that is wet, with the shadow of the lid on it.
uniform sampler2D eye:source_color,repeat_disable,filter_linear_mipmap_anisotropic;
varying vec3 at;
void vertex(){at=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz-MODEL_MATRIX[3].xyz;}
uniform float high=.0156;                    // how big the ball is
void fragment(){
	vec3 c=texture(eye,UV).rgb;
	float y=at.y/high;
	c*=mix(.95,.22,smoothstep(.05,.62,y))*mix(1.,.55,smoothstep(-.25,-.70,y));
	ALBEDO=c*vec3(.92,.86,.82);
	ROUGHNESS=.045;
	SPECULAR=.62;
	CLEARCOAT=1.;
	CLEARCOAT_ROUGHNESS=.02;
}
