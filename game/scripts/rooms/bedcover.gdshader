shader_type spatial;
render_mode cull_disabled,diffuse_burley;
// Somebody under a bed cover (f065_it.gd). The mesh is made in f065.gd: UV = (round him, down him), COLOR = how much light the hollows hold.
uniform vec3 tone : source_color=vec3(.373,.412,.349);
uniform float turn=0.;       // his head, to one side
uniform float tilt=0.;       // his ear, to a shoulder
uniform float suck=0.;       // he breathes in, and the cloth goes with it
uniform vec2 drag=vec2(0.);  // the hem comes after him
uniform vec2 knee=vec2(0.);  // left, right: a knee that comes forward under it
uniform float shake=0.;
uniform float stoop=1.;      // 1: bent right over him, as the mesh is made. 0: upright
uniform vec2 feel=vec2(0.);  // a hand under it, held out: right, left (metres)
uniform float whole=0.;      // 1: the light falls on all of it. 0: on its face
varying float hollow;
float h(vec2 p){return fract(sin(dot(p,vec2(41.3,289.1)))*43758.5);}
float n(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y);}
void vertex(){
	vec3 p=VERTEX;
	float a=UV.x,v=UV.y,front=cos(a);
	float hang=smoothstep(.20,1.,v);
	if(front>0.){
		vec2 m=vec2(p.x-.030,p.y-1.505);
		p.z-=suck*.026*exp(-dot(m/vec2(.026,.036),m/vec2(.026,.036)));
	}
	p-=(1.-stoop)*UV2.x*vec3(.05,-.17,.40);
	p.xz+=drag*hang*hang;
	p.x+=.008*sin(TIME*1.3+a*2.)*hang+shake*.006*sin(TIME*61.+v*9.);
	if(front>0.){
		for(int i=0;i<2;i++){
			float x=(i==0?.085:-.085);
			float k=(i==0?knee.x:knee.y);
			p.z+=k*.12*front*exp(-(pow((p.x-x)/.080,2.)+pow((p.y-.52)/.20,2.)));
			// From the shoulder the cloth runs out over a forearm to a fist, and from there it only hangs.
			float f=(i==0?feel.x:feel.y);
			float hx=(i==0?-.15:.15);
			float w=smoothstep(0.,.35,front)*exp(-pow((p.x-hx)/(p.y>1.10?.075:.095+.05*(1.10-p.y)),2.));
			float high=p.y>1.10?1.-smoothstep(1.10,1.44,p.y):mix(.62,1.,smoothstep(.10,1.10,p.y));
			p.z+=f*w*high;
			p.y+=f*w*.10*smoothstep(.75,1.10,p.y)*(1.-smoothstep(1.10,1.44,p.y));
		}
	}
	// Above the shoulders it is a head: round its own neck, and over to one side.
	float up=1.-smoothstep(.105,.185,v);
	vec3 neck=vec3(0.,1.46,.0)+stoop*vec3(.025,-.09,.20);
	vec3 q=p-neck;
	float c=cos(turn*up),s=sin(turn*up);
	q=vec3(c*q.x+s*q.z,q.y,-s*q.x+c*q.z);
	c=cos(tilt*up);s=sin(tilt*up);
	q=vec3(c*q.x-s*q.y,s*q.x+c*q.y,q.z);
	VERTEX=q+neck;
	hollow=mix(COLOR.r,COLOR.g,whole);
}
void fragment(){
	float weave=.90+.10*n(UV*vec2(420.,900.));
	float worn=.86+.28*n(UV*vec2(5.,14.));
	vec3 flat_=normalize(cross(dFdx(VERTEX),dFdy(VERTEX)));
	if(whole>.5)NORMAL=normalize(mix(NORMAL,dot(flat_,VIEW)<0.?-flat_:flat_,.45));
	ALBEDO=tone*weave*worn*hollow;
	ROUGHNESS=1.;
	SPECULAR=.1;
}
