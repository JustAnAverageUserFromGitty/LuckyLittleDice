shader_type spatial;
// The air he takes down with him. Every bubble has its own moment, size and way up, all from the film's clock: held is held.
render_mode blend_add,depth_draw_never,cull_back,unshaded,shadows_disabled,fog_disabled;
uniform float since = -1.;        // seconds since he hit the water
uniform float thin = 1.;          // 0 when his head is out
varying float age;
varying float big;
float h(float n){ return fract(sin(n*12.9898)*43758.5453); }
void vertex(){
	float id=float(INSTANCE_ID);
	float a=h(id),b=h(id+91.7),c=h(id+413.1),d=h(id+733.9);
	float born=(d<.72)?a*.55:.4+a*3.4;           // most of it at once, the rest shaken out of his clothes
	float life=1.6+1.9*b;
	age=since-born;
	big=mix(.006,.045,pow(c,4.));
	float up=(.35+5.5*big+.5*b)*age;
	vec2 out_=vec2(a-.5,b-.5)*(.35+1.5*(1.-exp(-age*2.2)));
	vec3 p=vec3(out_.x+.05*sin(age*(7.+5.*c)+id)*smoothstep(0.,.6,age),-.9+1.25*(c-.5)-.7*exp(-age*3.)+up,out_.y+.05*cos(age*(6.+4.*a)+id));
	float show=(since>0.&&age>0.&&age<life)?1.:0.;
	// None so near that it fills the glass.
	vec3 seen=(VIEW_MATRIX*MODEL_MATRIX*vec4(p,1.)).xyz;
	show*=smoothstep(.22,.42,length(seen));
	float squash=1.-.35*smoothstep(.015,.04,big);
	VERTEX=VERTEX*big*vec3(1.,squash,1.)*show*thin*smoothstep(0.,.08,age)+p;
}
void fragment(){
	float edge=pow(1.-abs(dot(NORMAL,VIEW)),2.2);
	float glint=smoothstep(.86,.97,dot(NORMAL,normalize(vec3(-.35,.8,.45))));
	ALBEDO=vec3(.16,.23,.25)*edge+vec3(.75,.68,.5)*glint*.6+vec3(.006,.010,.012);
}
