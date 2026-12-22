shader_type spatial;
render_mode unshaded,shadows_disabled;
// An old silvered mirror. `seen` is the linear picture from looking_glass.gd. Nothing here may hide the face.
uniform sampler2D seen : filter_linear_mipmap,repeat_disable;
uniform vec2 size=vec2(2.88,1.44);
uniform float age=1.;
uniform float print=0.;        // a hand that was pressed to the other side
uniform vec2 print_at=vec2(.6,.4);
float h1(vec2 p){vec3 q=fract(vec3(p.xyx)*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
float n2(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(h1(i),h1(i+vec2(1,0)),f.x),mix(h1(i+vec2(0,1)),h1(i+vec2(1,1)),f.x),f.y);}
float fb(vec2 p){return .55*n2(p)+.28*n2(p*2.1+7.)+.17*n2(p*4.4+3.);}
float pill(vec2 p,vec2 a,vec2 b,float r){vec2 d=b-a;return length(p-a-d*clamp(dot(p-a,d)/dot(d,d),0.,1.))-r;}
void fragment(){
	vec2 p=UV*size;
	vec2 e=min(p,size-p);
	float edge=min(e.x,e.y);
	// Cut edge: a narrow bevel bends the picture.
	float cut=1.-smoothstep(.012,.016,edge);
	vec2 lean=vec2(e.x<e.y ? sign(UV.x-.5) : 0.,e.x<e.y ? 0. : sign(UV.y-.5));
	vec2 at=vec2(1.-UV.x,UV.y)+cut*lean*vec2(.016,-.02);
	// Float glass is never quite flat.
	at+=(vec2(n2(p*2.2),n2(p*2.2+9.))-.5)*.0011;
	vec3 c=textureLod(seen,at,0.).rgb;
	c*=vec3(.885,.935,.905);
	// Silver goes black from the edges inward, where damp gets behind it.
	float rot=fb(p*9.)+.35*fb(p*41.);
	float lost=smoothstep(.0,.10,edge-.055*rot-.02*smoothstep(.5,.2,UV.y));
	c=mix(c*vec3(.10,.085,.06)+vec3(.0022,.0018,.0012),c,mix(1.,lost,age));
	float spots=smoothstep(.80,.86,n2(p*58.))*smoothstep(.30,.0,edge);
	c*=1.-.8*spots*age;
	// Dust and a wipe that missed a corner: thin light-scattering film, grows toward the lower edge.
	float film=.0035*fb(p*vec2(5.,13.))*(.5+1.2*smoothstep(.5,1.,UV.y));
	float smear=smoothstep(.45,.75,fb(vec2(p.x*2.+p.y*1.4,p.y*15.-p.x*6.)));
	c=mix(c,vec3(dot(c,vec3(.3,.6,.1)))*1.15,.05*smear)+film*(.4+smear)*age;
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
