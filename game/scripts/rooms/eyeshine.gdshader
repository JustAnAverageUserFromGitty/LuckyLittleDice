shader_type spatial;
render_mode unshaded,shadows_disabled,fog_disabled;
// An eye in the dark (F001). From far away only what the back of it throws back; from near a pupil, an iris with its fibres, wet, between two lids.
// The ball looks along its own -Z.
uniform float wide=0.;                    // 0: as one looks. 1: torn open
uniform float glow=1.;
varying vec3 at;
void vertex(){at=normalize(VERTEX);}
float h(float n){return fract(sin(n*127.1)*43758.5453);}
void fragment(){
	vec3 p=normalize(at);
	float r=length(p.xy)*step(p.z,0.)+2.*step(0.,p.z);
	float a=atan(p.y,p.x);
	float near=smoothstep(2.2,.9,-VERTEX.z);
	float fibre=.72+.28*h(floor(a*23.))*smoothstep(.2,.6,r)+.10*sin(a*61.+r*9.);
	vec3 iris=mix(vec3(.62,.74,.30),vec3(.20,.26,.10),smoothstep(.34,.66,r))*fibre;
	float slit=mix(.30,.17,wide);
	vec3 c=mix(vec3(.004),iris,smoothstep(slit,slit+.05,r));
	c+=vec3(.35,.42,.16)*.35*smoothstep(slit,.0,r)*(1.-wide);                 // the light at the back of it
	c=mix(c,vec3(.16,.13,.115)*(.8+.4*h(floor(a*9.)+3.)),smoothstep(.66,.72,r));
	c+=vec3(.9)*smoothstep(.10,.05,length(p.xy-vec2(-.26,.30)));
	float up=mix(.46,.86,wide)*sqrt(max(0.,1.-pow(p.x/.98,2.)));
	float low=mix(.40,.66,wide)*sqrt(max(0.,1.-pow(p.x/.98,2.)));
	float open=smoothstep(.0,.07,up-p.y)*smoothstep(.0,.07,low+p.y);
	c*=open;
	ALBEDO=mix(vec3(1.5,1.7,1.2)*smoothstep(1.,.5,r),c,near)*glow;
}
