shader_type spatial;
render_mode cull_back,depth_draw_never;
// Tap water: the stream (flat_ 0) and the little that stands in the basin (flat_ 1).
uniform float flat_=0.;
uniform float power=1.;
uniform float lit=0.;          // light that comes through it
varying vec3 l;
float h1(vec2 p){vec3 q=fract(vec3(p.xyx)*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
float n2(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(h1(i),h1(i+vec2(1,0)),f.x),mix(h1(i+vec2(0,1)),h1(i+vec2(1,1)),f.x),f.y);}
void vertex(){
	if(flat_<.5){
		float d=.5-UV.y;
		float y=UV.y;
		VERTEX.xz*=1.+.34*sin(y*34.-TIME*46.+UV.x*6.28)*smoothstep(.2,1.,y)+.22*(n2(vec2(UV.x*5.,y*9.-TIME*19.))-.5);
		VERTEX.x+=.0012*sin(y*11.-TIME*21.)*y;
	}
	l=VERTEX;
}
void fragment(){
	if(flat_<.5){
		float s=n2(vec2(UV.x*9.,UV.y*7.-TIME*17.));
		float rim=pow(1.-abs(dot(normalize(NORMAL),normalize(VIEW))),1.6);
		ALBEDO=vec3(.75,.80,.80);
		EMISSION=vec3(.50,.54,.53)*lit*(.45+.55*smoothstep(.4,.9,s));
		ALPHA=clamp(.12+.34*rim+.34*smoothstep(.58,.9,s),0.,.8);
		ROUGHNESS=.04;SPECULAR=.8;
	}else{
		vec2 p=l.xz;float r=length(p*vec2(1.,1.35));
		float w=sin(r*210.-TIME*24.)*exp(-r*16.)+.5*sin(r*130.-TIME*17.+p.x*40.)*exp(-r*9.)+.5*(n2(p*95.+TIME*3.)-.5);
		vec2 g=normalize(p+1e-5)*w*.22*power;
		NORMAL=normalize(NORMAL+(VIEW_MATRIX*vec4(g.x,0.,g.y,0.)).xyz);
		float foam=smoothstep(.030,.010,r)*(.55+.45*n2(p*400.-TIME*9.));
		ALBEDO=mix(vec3(.40,.46,.45),vec3(.85,.88,.87),foam);
		ALPHA=(.16+.5*foam+.12*abs(w))*power*smoothstep(.10,.075,r);
		ROUGHNESS=.04;SPECULAR=.8;
	}
}
