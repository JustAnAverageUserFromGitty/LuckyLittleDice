shader_type spatial;
render_mode unshaded,shadows_disabled;
// Every reflecting thing in the house. `seen` is the linear picture from looking_glass.gd.
//   strength  how much it reflects: a mirror 1, a dark screen or a window at night much less
//   part      which piece of the picture this pane shows (several frames share one picture)
//   crack     0..1: broken into fragments, and each shows one of three pictures
//   art       > 0: there is a faded photograph behind the glass
uniform sampler2D seen : filter_linear_mipmap,repeat_disable;
uniform sampler2D seen_b : filter_linear_mipmap,repeat_disable;
uniform sampler2D seen_c : filter_linear_mipmap,repeat_disable;
uniform vec2 size=vec2(.8,.8);
uniform vec4 part=vec4(0.,0.,1.,1.);
uniform float strength=1.;
uniform vec3 behind : source_color=vec3(0.);
uniform float crack=0.;
uniform float art=0.;
uniform float oval=0.;
uniform float steam=0.;
uniform float age=.25;
uniform float ring=0.;         // something touches the surface from the other side
uniform vec2 ring_at=vec2(.5);
uniform float print=0.;        // a hand that was pressed to the other side
uniform vec2 print_at=vec2(0.);
float pill(vec2 p,vec2 a,vec2 b,float r){vec2 d=b-a;return length(p-a-d*clamp(dot(p-a,d)/dot(d,d),0.,1.))-r;}
float h1(vec2 p){vec3 q=fract(vec3(p.xyx)*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
vec2 h2(vec2 p){return vec2(h1(p),h1(p+17.3));}
float n2(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(h1(i),h1(i+vec2(1,0)),f.x),mix(h1(i+vec2(0,1)),h1(i+vec2(1,1)),f.x),f.y);}
float fb(vec2 p){return .55*n2(p)+.28*n2(p*2.1+7.)+.17*n2(p*4.4+3.);}
// Fragments: cells stretched outward from where it was struck.
vec3 shards(vec2 p,out vec2 id){
	vec2 q=p-vec2(.02,.11);
	float r=length(q),a=atan(q.y,q.x);
	vec2 g=vec2(a*1.75+.35*sin(r*7.),log(r+.035)*1.5);
	vec2 c=floor(g),f=fract(g);float d1=9.,d2=9.;id=vec2(0.);
	for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){
		vec2 o=vec2(float(x),float(y));vec2 k=c+o;k.x=mod(k.x+5.5,11.)-5.5;
		vec2 s=o+.15+.7*h2(k+3.)-f;float d=dot(s,s);
		if(d<d1){d2=d1;d1=d;id=k;}else if(d<d2)d2=d;
	}
	return vec3(sqrt(d2)-sqrt(d1),r,a);
}
vec3 photo(vec2 u,float k){
	// Weather and land, long faded. No people in any of them.
	float land=.40+.10*sin(u.x*3.+k*4.)+.05*sin(u.x*8.+k*9.)+.02*n2(u*vec2(30.,1.)+k);
	float far=.52+.05*sin(u.x*5.+k*2.);
	vec3 sky=mix(vec3(.60,.55,.44),vec3(.42,.43,.40),u.y)+.07*fb(u*vec2(3.,7.)+k*5.);
	vec3 c=mix(sky,vec3(.34,.34,.30),smoothstep(far+.006,far-.006,u.y));
	c=mix(c,vec3(.19,.17,.13)*(.8+.5*fb(u*vec2(26.,60.)+k)),smoothstep(land+.006,land-.006,u.y));
	float post=smoothstep(.007,.003,abs(u.x-.66+.02*k))*step(land-.02,u.y)*step(u.y,land+.12);
	c=mix(c,vec3(.14,.12,.10),post);
	vec2 e=min(u,1.-u);
	return mix(vec3(.62,.58,.48),c,step(.07,min(e.x,e.y*1.2)));
}
void fragment(){
	vec2 p=(UV-.5)*size;
	if(oval>.5&&length((UV-.5)*2.)>1.)discard;
	vec2 at=vec2(1.-UV.x,UV.y);
	at+=(vec2(n2(p*3.+5.),n2(p*3.+9.))-.5)*.0012;
	float touch=0.;
	if(ring>.001){
		vec2 d=(UV-ring_at)*size;float l=length(d);
		touch=exp(-l*l*90.)*ring;
		at+=normalize(d+1e-5)*vec2(-1.,1.)*sin(l*130.-TIME*13.)*.006*exp(-l*9.)*ring;
	}
	vec2 id=vec2(0.);vec3 k=vec3(1.,1.,0.);
	if(crack>.5){
		k=shards(p,id);
		vec2 h=h2(id);
		at+=(h-.5)*vec2(.075,.060);
	}
	vec2 uv=part.xy+vec2(1.-(1.-at.x),at.y)*part.zw;
	vec3 c=textureLod(seen,uv,steam*4.5).rgb;
	if(crack>.5){
		float which=h1(id+9.);
		if(which>.66)c=textureLod(seen_b,uv,0.).rgb;else if(which>.33)c=textureLod(seen_c,uv,0.).rgb;
		c*=.82+.30*h1(id+2.);
		float line=smoothstep(.030,.006,k.x);
		c=mix(c,c*.18+.010*h1(id),line);
		c+=.020*smoothstep(.05,.025,k.x)*(1.-line)*h1(id+4.);
		float hit=smoothstep(.030,.010,k.y);c=mix(c,vec3(.012)*(.5+h1(floor(p*900.))),hit*.85);
	}
	c*=vec3(.92,.955,.935);
	vec2 e=min((UV)*size,(1.-UV)*size);
	float rot=fb(p*13.)+.3*fb(p*50.);
	float lost=smoothstep(0.,.035,min(e.x,e.y)-.022*rot);
	if(oval<.5&&strength>.9)c=mix(c,c*mix(.25,1.,lost),age);
	// Breath and steam: light scatters, shapes go.
	float fogged=steam*(.55+.45*fb(p*vec2(9.,6.)));
	c=mix(c,vec3(dot(c,vec3(.33)))*1.05+.012,fogged*.55);
	float smear=smoothstep(.5,.8,fb(vec2(p.x*3.+p.y*1.4,p.y*17.-p.x*6.)));
	c+=.0022*smear*age;
	vec3 base=behind;
	if(art>.5){
		float lit=dot(textureLod(seen,part.xy+part.zw*.5,7.).rgb,vec3(.4));
		base=photo(UV*vec2(1.,-1.)+vec2(0.,1.),art)*lit*1.9;
		if(crack>.5){            // the glass over a photograph: every splinter leans its own way, and the breaks catch the light
			base*=.70+.55*h1(id+2.);
			base=mix(base,base*.12+lit*(.10+.9*step(.62,h1(id+6.))),smoothstep(.040,.010,k.x));
		}
	}
	float facing=pow(1.-clamp(dot(normalize(VIEW),normalize(NORMAL)),0.,1.),4.);
	c=base+c*mix(strength,1.,facing*(1.-strength));
	c+=touch*.02;
	if(print>.001){
		vec2 q=(p-print_at)*vec2(1.,-1.);
		float d=pill(q,vec2(-.010,-.035),vec2(.014,-.020),.034);
		d=min(d,pill(q,vec2(-.034,.030),vec2(-.046,.078),.0075));d=min(d,pill(q,vec2(-.012,.036),vec2(-.016,.096),.0080));
		d=min(d,pill(q,vec2(.010,.036),vec2(.014,.092),.0078));d=min(d,pill(q,vec2(.030,.026),vec2(.041,.070),.0068));d=min(d,pill(q,vec2(-.038,-.030),vec2(-.078,.012),.0090));
		float skin=smoothstep(.002,-.004,d)*smoothstep(.25,.6,fb(q*120.));
		float fog=smoothstep(.055,-.01,d);
		float L=dot(c,vec3(.3,.6,.1));
		c=mix(c,(c*.35+L*vec3(.58,.56,.50)),fog*.5*print);
		c=mix(c,L*vec3(1.75,1.66,1.45),skin*.5*print);
	}
	ALBEDO=c;
}
