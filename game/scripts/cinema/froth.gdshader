shader_type spatial;
// White water: the cloud of air too fine to see as bubbles that closes round him as he drops in, and thins from below.
render_mode blend_mix,depth_draw_never,cull_disabled,unshaded,shadows_disabled,fog_disabled;
uniform float since = -1.;
uniform float thin = 1.;
varying float a;
varying float id;
float h(float n){ return fract(sin(n*12.9898)*43758.5453); }
float h2(vec2 p){ p=fract(p*vec2(.1031,.1030)); p+=dot(p,p.yx+33.33); return fract((p.x+p.y)*p.x); }
float n2(vec2 p){ vec2 k=floor(p),f=fract(p); f=f*f*(3.-2.*f); return mix(mix(h2(k),h2(k+vec2(1,0)),f.x),mix(h2(k+vec2(0,1)),h2(k+vec2(1,1)),f.x),f.y); }
void vertex(){
	id=float(INSTANCE_ID);
	float x=h(id),y=h(id+31.),z=h(id+77.),w=h(id+131.);
	float age=since-w*.25;
	float grown=1.-exp(-age*3.);
	vec3 c=vec3((x-.5)*(.5+1.3*grown),-1.9*y*(1.-exp(-age*4.))+(.25+.55*z)*age,(z-.5)*(.5+1.3*grown));
	float size=(.22+.45*grown)*(.7+.6*w);
	float t=id*2.4+age*(z-.5)*1.4;
	vec2 q=mat2(vec2(cos(t),sin(t)),vec2(-sin(t),cos(t)))*VERTEX.xy*size;
	a=smoothstep(0.,.06,age)*(1.-smoothstep(.55+.5*w,1.5+1.3*w,age))*thin;
	VERTEX=(inverse(MODEL_MATRIX)*vec4((MODEL_MATRIX*vec4(c,1.)).xyz+INV_VIEW_MATRIX[0].xyz*q.x+INV_VIEW_MATRIX[1].xyz*q.y,1.)).xyz;
	if(a<.002)VERTEX=vec3(0.);
}
void fragment(){
	vec2 p=UV-.5;
	float cloud=n2(UV*5.+id*3.1+since*.7)*.55+n2(UV*13.+id-since)*.3+n2(UV*37.+id)*.15;
	float body=smoothstep(.5,.05,length(p))*smoothstep(.22,.62,cloud);
	float grit=smoothstep(.74,.9,n2(UV*90.+id*7.));
	ALBEDO=mix(vec3(.075,.125,.14),vec3(.24,.30,.30),clamp(cloud+grit*.5,0.,1.));
	ALPHA=clamp(body*(.55+.3*grit),0.,1.)*a*smoothstep(.08,.45,-VERTEX.z);
}
