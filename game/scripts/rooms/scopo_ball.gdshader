shader_type spatial;
uniform vec4 tone:source_color=vec4(.8,.25,.18,1.);
varying vec3 p;
void vertex(){p=normalize(VERTEX);}
void fragment(){
	float s=smoothstep(-.02,.02,sin(atan(p.z,p.x)*3.));
	ALBEDO=mix(tone.rgb,vec3(.90,.88,.82),s*step(abs(p.y),.93));
	ROUGHNESS=.45;
}
