shader_type canvas_item;
// The table on the way into the fear of small holes: the dots on the dice go deep, and then there are more of them (ui_in.gd "holes").
uniform sampler2D table:source_color,filter_linear;
uniform vec2 pips[16];
uniform int many=0;
uniform float s=0.;
uniform vec2 into=vec2(320.,180.);
uniform float zoom=1.;
uniform float calm=0.;
float h1(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
vec2 h2(vec2 p){return vec2(h1(p),h1(p+17.3));}
float near(vec2 p){float d=9999.;for(int i=0;i<many;i++){d=min(d,distance(p,pips[i]));}return d;}
// One hole: its wall is in shadow on the side of the light, there is a swollen lip round it, and some of them are not empty.
vec3 hole(vec2 p,vec2 c,float r,float seed,vec3 col,float full,float edge,float time){
	if(r<.35)return col;
	vec2 d=(p-c)/r; float l=length(d); float soft=edge/r;
	vec2 n=normalize(d+1e-4);
	float lip=smoothstep(1.55,1.02,l)*smoothstep(.92,1.02,l);
	col*=1.+lip*.42*dot(n,normalize(vec2(-.5,-.8)))-lip*.10;
	float in_=1.-smoothstep(1.-soft,1.+soft,l);
	float wall=smoothstep(.45,1.,l)*(.5+.5*dot(n,normalize(vec2(.5,.8))));
	vec3 deep=mix(vec3(.018,.008,.006),col*vec3(.62,.40,.34),wall*.75);
	if(full>.01&&h1(vec2(seed,3.))>.55){
		vec2 e=d-vec2(.10*sin(time*3.+seed*20.),.08*cos(time*2.3+seed*9.)); float b=length(e);
		float wake=full*smoothstep(0.,.5,full-h1(vec2(seed,8.))*.5);
		vec3 bead=mix(vec3(.80,.74,.60),vec3(.30,.22,.16),smoothstep(.2,.62,b));
		vec2 g=e-normalize(vec2(320.,190.)-c+.01)*.16;
		bead=mix(bead,vec3(.05,.03,.03),1.-smoothstep(.20,.27,length(g)));
		bead+=vec3(.7)*(1.-smoothstep(.03,.10,length(e-vec2(-.2,-.24))));
		deep=mix(deep,bead,(1.-smoothstep(.56,.64,b))*wake);
	}
	return mix(col,deep,in_);
}
void fragment(){
	vec2 p=into+(UV*vec2(640.,360.)-into)/zoom;
	float edge=.55/zoom;
	float front=pow(max(0.,s-1.15),2.1)*150.;
	float full=smoothstep(2.35,3.1,s);
	// it breathes before it opens
	vec2 q=p; float n=near(p);
	if(calm<.5)q+=normalize(p-into+.01)*sin(n*.12-s*7.)*.9*smoothstep(.9,1.6,s)*exp(-n*.012);
	vec3 col=texture(table,q/vec2(640.,360.)).rgb;
	col*=1.-.35*smoothstep(1.6,3.2,s);
	for(int k=2;k>=0;k--){
		float z=k==0?24.:(k==1?13.:7.); vec2 cell=floor(p/z);
		for(int y=-1;y<=1;y++){for(int x=-1;x<=1;x++){
			vec2 g=cell+vec2(float(x),float(y)); float sd=h1(g+float(k)*51.);
			if(sd<.18)continue;
			vec2 c=(g+.5+(h2(g+float(k)*7.)-.5)*.62)*z;
			float away=near(c);
			if(away<7.)continue;
			col=hole(p,c,z*(.17+.22*sd)*smoothstep(0.,46.,front-away-sd*22.),sd,col,full,edge,s);
		}}
	}
	for(int i=0;i<many;i++){
		float r=mix(2.3,6.6,smoothstep(.25,1.25,s-float(i%4)*.07))*(1.+.10*sin(s*9.+float(i))*smoothstep(1.,1.4,s)*(1.-calm));
		// the printed dot goes: only the hole that grew out of it is left
		if(distance(p,pips[i])<4.5)col=mix(col,texture(table,(pips[i]+vec2(0.,-6.))/vec2(640.,360.)).rgb*(1.-.35*smoothstep(1.6,3.2,s)),smoothstep(.25,.6,s));
		col=hole(p,pips[i],r,.1+float(i)*.055,col,full*step(.5,distance(pips[i],into)),edge,s);
	}
	COLOR=vec4(col,1.);
}
