shader_type spatial;
// M032 storm sea. The swell is real displaced geometry: the same sum of peaked waves as
// storm.gd height(), so the boat rides exactly the sea that is drawn. Keep the two in step.
render_mode unshaded,cull_disabled,fog_disabled;
uniform float seconds;
uniform float rain = 1.;          // a heavy downpour pocks the surface
uniform float calm = 1.;          // scales wave height (reduced motion)
uniform vec4 waves[6];            // direction x, direction z, wave number, amplitude
uniform float speeds[6];
uniform vec3 murk : source_color = vec3(.027,.052,.075);
uniform vec3 lamp = vec3(0.,2.8,-8.1);
uniform vec3 water : source_color = vec3(.03,.14,.20);  // what the sea looks like far off, from inside
uniform bool under = false;       // his head is below it (overboard.gd)
varying vec3 pos;                 // world
varying vec2 at;                  // the sea's own frame
varying float lift;
// Integer hash: the sin() kind gave neighbouring cells different values for a shared corner,
// which showed as hard-edged squares.
float hash(vec2 p){
	uvec2 q=uvec2(ivec2(floor(p*8.+.5)))*uvec2(1597334673u,3812015801u);
	uint n=(q.x^q.y)*1597334673u;
	n^=n>>15u;
	n*=2246822519u;
	n^=n>>13u;
	return float(n>>8u)/16777215.;
}
float noise(vec2 p){
	vec2 k=floor(p),f=fract(p);
	f=f*f*(3.-2.*f);
	return mix(mix(hash(k),hash(k+vec2(1,0)),f.x),mix(hash(k+vec2(0,1)),hash(k+vec2(1,1)),f.x),f.y);
}
// Returns slope x, height, slope z.
vec3 swell(vec2 p){
	vec3 s=vec3(0.);
	for(int i=0;i<6;i++){
		vec4 w=waves[i];
		float ph=w.z*dot(w.xy,p)-speeds[i]*seconds+float(i)*1.7;
		float e=exp(sin(ph)-1.);
		s.y+=w.w*2.*(e-.466);
		s.xz+=w.w*2.*e*cos(ph)*w.z*w.xy;
	}
	return s*calm;
}
float ocean(vec2 p){
	float h=0.,a=.48;
	for(int i=0;i<5;i++){
		h+=a*noise(p+seconds*vec2(.5,.9));
		p=mat2(vec2(1.76,.78),vec2(-.93,2.13))*p;
		a*=.57;
	}
	return h;
}
// Rain rings: each grid cell takes a drop at its own moment; the ring spreads and fades.
float rings(vec2 p,float t){
	vec2 cell=floor(p),f=fract(p);
	float acc=0.;
	for(int j=-1;j<=1;j++)for(int i=-1;i<=1;i++){
		vec2 c=cell+vec2(float(i),float(j));
		float h=hash(c);
		float age=fract(t*1.7+h);
		float d=length(vec2(float(i),float(j))+vec2(hash(c+3.1),hash(c+7.7))-f);
		acc+=(1.-age)*smoothstep(.07,0.,abs(d-age*.85));
	}
	return acc;
}
void vertex(){
	at=VERTEX.xz;
	lift=swell(at).y;
	VERTEX.y+=lift;
	vec3 w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	// Against the hull the water can only climb the planking, never come up through the deck.
	float d=length(max(abs(w.xz-vec2(0.,-3.5))-vec2(3.,5.1),vec2(0.)));
	float room=.12+d*.85;
	w.y=-.45+room*tanh((w.y+.45)/room);
	pos=w;
	VERTEX=(inverse(MODEL_MATRIX)*vec4(w,1.)).xyz;
}
void fragment(){
	vec3 s=swell(at);
	float far=distance(CAMERA_POSITION_WORLD,pos);
	// Wind ripples run across the swell; they smooth out with distance instead of shimmering.
	vec2 p=mat2(vec2(.87,.5),vec2(-.5,.87))*at*vec2(1.1,2.3);
	float e=.11;
	float h=ocean(p);
	float chop=.62*(1.-smoothstep(14.,70.,far));
	vec2 fine=vec2(ocean(p+vec2(e,0))-h,ocean(p+vec2(0,e))-h)/e*chop;
	float near=rain*(1.-smoothstep(5.,26.,far));
	vec2 pit=(vec2(noise(at*37.+seconds*9.),noise(at*37.+71.-seconds*8.))-.5)*.5*near;
	vec3 n=normalize(vec3(-s.x-fine.x+pit.x,1.,-s.z-fine.y+pit.y));
	vec3 v=normalize(CAMERA_POSITION_WORLD-pos);
	if(under){
		// From below: a round window on to the night, where the deck lamp breaks up, and a dark mirror all round it.
		vec3 out_=refract(-v,-normalize(vec3(n.x*.8,n.y,n.z*.8)),1.33);
		vec3 to_=normalize(lamp-pos);
		float open=step(.01,dot(out_,out_));
		float hit=max(dot(out_,to_),0.);
		float reach=1./(1.+dot(lamp-pos,lamp-pos)*.05);
		float froth=smoothstep(.45,.8,noise(at*1.9+seconds*.35)*.5+noise(at*4.7-seconds*.5)*.3+noise(at*11.+seconds)*.2);
		vec3 c=mix(vec3(.0016,.0085,.0135),vec3(.007,.020,.027),open);
		c+=open*vec3(.95,.86,.62)*reach*(1.7*pow(hit,90.)+.30*pow(hit,9.)+.05*pow(hit,2.));
		c+=vec3(.05,.075,.075)*froth*(.25+1.6*reach);
		c+=rings(at*3.2,seconds)*vec3(.03,.036,.034)*reach*open;
		ALBEDO=mix(water,c,exp(-far*.13));
	}else{
	vec3 r=reflect(-v,n);
	float fresnel=.03+.97*pow(1.-clamp(dot(n,v),0.,1.),5.);
	vec3 sky=mix(vec3(.012,.02,.028),vec3(.034,.053,.07),smoothstep(-.1,.75,r.y));
	vec3 deep=vec3(.0025,.008,.0115);
	// Thin water near a crest lets a little of the sky through.
	float crest=smoothstep(.25,2.2,lift);
	vec3 col=mix(deep+vec3(.002,.012,.013)*crest,sky,fresnel*.85+.1);
	// The deck lamps catch the nearest water.
	vec3 to=lamp-pos;
	float fall=1./(1.+dot(to,to)*.09);
	col+=vec3(.5,.4,.3)*fall*(pow(max(dot(r,normalize(to)),0.),26.)*.5+.018*max(dot(n,normalize(to)),0.));
	// Foam: whole crests tear off downwind, and long streaks trail down the backs.
	vec2 wind=normalize(vec2(.5,.87));
	vec2 q=vec2(dot(at,wind),dot(at,vec2(-wind.y,wind.x)));
	float web=noise(at*1.9+seconds*.35)*.5+noise(at*4.7-seconds*.5)*.3+noise(at*11.+seconds)*.2;
	float breaking=smoothstep(.55,1.9,lift+s.y*.1+2.*(web-.5))*smoothstep(.36,.62,web);
	float streak=smoothstep(.6,.86,noise(vec2(q.x*.16-seconds*.25,q.y*1.5))*.6+web*.5);
	float foam=clamp(breaking+.42*streak,0.,1.);
	// Broken water heaped along the planking.
	float hull=length(max(abs(pos.xz-vec2(0.,-3.5))-vec2(3.,5.1),vec2(0.)));
	foam=max(foam,smoothstep(1.1,.0,hull)*smoothstep(.3,.6,web));
	// Close to, foam is lace: holes in it, and small bubbles along the edges.
	float lace=noise(at*23.+seconds*.2)*.5+noise(at*51.-seconds*.3)*.3+noise(at*117.)*.2;
	foam*=mix(.25+1.1*smoothstep(.34,.60,lace),1.,smoothstep(2.5,11.,far));
	col=mix(col,vec3(.058,.074,.085)*(.6+.6*web)+vec3(.3,.25,.2)*fall*.5,foam*.85);
	vec2 rp=at*2.5;
	float ring=rings(rp,seconds)+.7*rings(rp*1.6+13.,seconds*1.27);
	col+=ring*near*vec3(.012,.016,.021);
	// Rain and torn spray close the view down: past a few waves there is nothing but murk.
	ALBEDO=mix(murk,col,exp(-pow(far*.026,1.25)));
	}
}
