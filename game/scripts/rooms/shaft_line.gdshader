shader_type spatial;
render_mode world_vertex_coords,cull_disabled;
// The line. Never thinner than a hair on screen, so you can follow it all the way down. `bow` is slack at the top.
uniform vec3 top;
uniform vec3 bottom;
uniform float bow = 0.;
uniform float hum = 0.;
uniform float clock = 0.;
void vertex(){
	float v=UV.y;
	vec3 at=mix(top,bottom,v);
	float down=distance(top,at);
	at.x+=bow*.55*sin(clamp(down/2.6,0.,1.)*PI)+hum*.004*sin(down*3.1+clock*47.)*sin(v*PI);
	at.z+=bow*.37*sin(clamp(down/2.1,0.,1.)*PI*2.)+hum*.003*sin(down*2.3+clock*61.)*sin(v*PI);
	at.y-=bow*.2*sin(clamp(down/2.6,0.,1.)*PI);
	vec3 eye=at-CAMERA_POSITION_WORLD;
	vec3 side=normalize(cross(normalize(bottom-top+vec3(0.,1e-4,0.)),eye)+vec3(1e-5,0.,0.));
	VERTEX=at+side*(UV.x-.5)*2.*max(mix(.0134,.0052,smoothstep(0.,10.,down)),length(eye)*.00052);
	NORMAL=normalize(-eye);
}
void fragment(){
	float lay=.5+.5*sin(UV.y*9000.+UV.x*5.);
	ALBEDO=mix(vec3(.22,.17,.105),vec3(.46,.38,.255),lay);ROUGHNESS=.9;
	EMISSION=ALBEDO*.035;
}
