shader_type spatial;
render_mode cull_disabled,diffuse_burley,shadows_disabled;
// Fir trees that go by at the height of the window. They turn to the camera and come round again after 300 m.
uniform sampler2D pic : source_color,filter_linear_mipmap,repeat_disable;
uniform float gone=0.;
void vertex(){
	vec3 at=MODEL_MATRIX[3].xyz;
	float z=mod(at.z+150.+gone,300.)-150.;
	vec3 where=vec3(at.x,at.y,z);
	vec3 eye=CAMERA_POSITION_WORLD-where;eye.y=0.;eye=normalize(eye);
	vec3 side=normalize(cross(vec3(0.,1.,0.),eye));
	float big=length(MODEL_MATRIX[1].xyz);
	vec3 world=where+side*VERTEX.x*big+vec3(0.,VERTEX.y*big,0.);
	VERTEX=(inverse(MODEL_MATRIX)*vec4(world,1.)).xyz;
	NORMAL=normalize((inverse(MODEL_MATRIX)*vec4(eye,0.)).xyz);
}
void fragment(){
	vec4 c=texture(pic,vec2((2.+clamp(UV.x,.01,.99))/8.,(1.+clamp(UV.y,.01,.99))/2.));      // one whole tree of the sheet
	if(c.a<.4)discard;
	ALBEDO=c.rgb*.8;
	ROUGHNESS=1.;
	SPECULAR=.1;
	EMISSION=c.rgb*.02;
}
