shader_type spatial;
// The painted heads of a sideshow stall (clown_heads.gd). Enamel on plaster, forty years old. Drawn on a head modelled in metres, the front is +Z.
varying vec3 p;
varying flat float me;
uniform vec3 hair[5]:source_color;
uniform float who=0.;
float h1(vec2 q){return fract(sin(dot(q,vec2(41.3,289.1)))*43758.5);}
float n2(vec2 q){vec2 i=floor(q),f=fract(q);f=f*f*(3.-2.*f);return mix(mix(h1(i),h1(i+vec2(1,0)),f.x),mix(h1(i+vec2(0,1)),h1(i+vec2(1,1)),f.x),f.y);}
float crack(vec2 q){
	vec2 i=floor(q);float a=9.,b=9.;
	for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){vec2 c=i+vec2(float(x),float(y));float d=distance(q,c+vec2(h1(c),h1(c+7.7)));if(d<a){b=a;a=d;}else if(d<b)b=d;}
	return b-a;
}
void vertex(){p=VERTEX;me=who;}
void fragment(){
	vec2 f=p.xy;
	float front=smoothstep(-.005,.035,p.z);
	float ax=abs(f.x);
	float n=n2(f*70.+me*9.)*.5+n2(f*210.+me*5.)*.5;
	vec3 c=vec3(.60,.56,.45);
	float rough=.22+.2*n;
	// cheeks
	c=mix(c,vec3(.50,.11,.09),front*.85*(1.-smoothstep(.020,.027,length(vec2(ax-.074,f.y+.018))+(n-.5)*.004)));
	// eyes: a tall white almond, a blue lid, and a pupil that looks straight ahead. It is the head that finds him
	vec2 e=vec2(ax-.040,f.y-.040);
	float lid=length(e*vec2(1.,.62));
	c=mix(c,mix(vec3(.07,.18,.34),vec3(.10,.24,.12),step(.5,fract(me*.4))),front*(1.-smoothstep(.0275,.0290,lid+(n-.5)*.002)));
	c=mix(c,vec3(.80,.78,.70),front*(1.-smoothstep(.0200,.0212,lid)));
	c=mix(c,vec3(.012),front*(1.-smoothstep(.0085,.0095,length(e-vec2(.0,-.003)))));
	c=mix(c,vec3(.85),front*(1.-smoothstep(.0016,.0024,length(e-vec2(.003,.002)))));
	// lashes above and below, and a brow like a bridge
	float spike=1.-smoothstep(.10,.32,abs(fract(atan(e.y,e.x)*2.2)-.5));
	c=mix(c,vec3(.02),front*spike*step(.030,lid)*(1.-smoothstep(.034,.037,lid))*step(.012,abs(e.y)));
	float bx=(ax-.042)/.030;
	c=mix(c,vec3(.05,.025,.02),front*step(abs(bx),1.)*(1.-smoothstep(.8,1.1,abs(f.y-(.103-bx*bx*.020))/(.0052*(1.-.5*bx*bx)+.0004))));
	// the mouth: open as far as it goes, for the ball. Red round it, red a little way down, and then nothing
	vec2 m=vec2(f.x/.060,(f.y+.062)/.050);
	float r=length(m);
	c=mix(c,vec3(.45,.035,.03),front*(1.-smoothstep(1.26,1.32,r+(n-.5)*.05)));
	float in_=front*(1.-smoothstep(.98,1.02,r));
	vec3 throat=mix(vec3(.30,.03,.03),vec3(.004),smoothstep(.100,.070,p.z));
	throat=mix(throat,vec3(.62,.58,.45),step(.62,m.y)*(1.-smoothstep(.40,.48,abs(fract(f.x/.0155)-.5)))*step(.072,p.z));
	c=mix(c,throat,in_);
	rough=mix(rough,1.,in_);
	// hair, painted on where the tufts are not
	c=mix(c,hair[int(me)%5],1.-front);
	// what forty summers and very many wooden balls have done
	float line=crack(f*26.+me*3.+n2(f*40.)*.6);
	c*=1.-.7*(1.-smoothstep(.01,.04,line))*smoothstep(.35,.62,n2(f*13.+me*7.));
	float chip=smoothstep(.70,.74,n2(f*34.+me*17.)+.12*exp(-pow((r-1.25)/.3,2.)));
	c=mix(c,vec3(.42,.37,.30),chip*(1.-in_));
	rough=mix(rough,.95,chip);
	c=mix(c,vec3(.10,.075,.05),smoothstep(.46,.9,n2(vec2(f.x*60.+me,f.y*7.)))*.55*smoothstep(.06,-.13,f.y));
	c*=.72+.3*n2(f*19.+me);
	ALBEDO=c;
	ROUGHNESS=rough;
	SPECULAR=mix(.5,.05,in_);
}
