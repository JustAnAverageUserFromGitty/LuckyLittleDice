shader_type spatial;
render_mode diffuse_burley;
// Honeycomb (F041). Six-sided cells with a real inside: one looks down into them, and past their edges. The piece lies in its own x and y, and
// its cells open towards +z. What is in a cell: nothing, honey, a lid of wax, or a grub, curled up at the bottom, that turns over.
//   cell    how wide one is, metres      lids, honey, grubs    how many have that (0..1, together at most 1)
//   torn    0..1: the lids come open, from the inside           wake   how much the grubs move
uniform float cell=.0056;
uniform float lids=.4;
uniform float honey=.2;
uniform float grubs=.25;
uniform float torn=0.;
uniform float wake=.5;
uniform float seed=0.;
uniform vec3 wax:source_color=vec3(.72,.50,.22);
varying vec3 spot;
varying vec3 ray;
#include "res://scripts/rooms/people_noise.gdshaderinc"
float h1(vec2 p){return fract(sin(dot(p+seed,vec2(127.1,311.7)))*43758.5453);}
void vertex(){
	spot=VERTEX;
	ray=VERTEX-(inverse(MODEL_MATRIX)*vec4(CAMERA_POSITION_WORLD,1.)).xyz;
}
// How far p is from the middle of a cell towards its nearest side: .5 on the side itself.
float hex(vec2 p){p=abs(p);return max(dot(p,vec2(.5,.8660254)),p.x);}
void fragment(){
	vec2 s=vec2(1.,1.7320508);
	vec2 u=spot.xy/cell;
	u+=.05*vec2(n3(vec3(u*.35,1.))-.5,n3(vec3(u*.35,5.))-.5);
	vec2 a=mod(u,s)-s*.5;
	vec2 b=mod(u-s*.5,s)-s*.5;
	vec2 q=dot(a,a)<dot(b,b)?a:b;
	vec2 id=floor((u-q)*2.+.5);
	float r0=h1(id),r1=h1(id+17.),r2=h1(id+41.);
	float rim=.425+.02*(r2-.5);
	vec3 d=normalize(ray);
	d/=max(.12,-d.z);
	float e=hex(q);
	float lid=step(r0,lids);
	float isgrub=step(lids,r0)*step(r0,lids+grubs);
	float ishoney=step(lids+grubs,r0)*step(r0,lids+grubs+honey);
	// a lid that has been chewed through is a ragged hole with somebody under it
	float hole=torn>.001?smoothstep(.0,.02,torn*1.5-r1*.9)*(.10+.30*smoothstep(r1*.6,r1*.6+.5,torn))+.05*sin(atan(q.y,q.x)*5.+r2*20.)*step(.01,torn-r1*.6):0.;
	bool shut=lid>.5&&length(q)>hole;
	if(lid>.5&&!shut)isgrub=1.;
	float depth=ishoney>.5?.22+.3*r1:1.7;
	vec3 col;
	float rough=.55;
	vec3 n=vec3(0.,0.,1.);
	vec3 grain=wax*(.75+.5*n3(vec3(spot.xy*900.,2.)));
	if(e>rim){
		col=grain*1.12;
		n=normalize(vec3(-q*.6,1.));
	}else if(shut){
		// a little domed, darker in the middle, and not one like another
		col=mix(grain,grain*vec3(.72,.60,.48),smoothstep(.45,.05,e)*(.4+.6*r2));
		n=normalize(vec3(q*(1.3+r1)+.5*(vec2(n3(vec3(spot.xy*1500.,3.)),n3(vec3(spot.xy*1500.,9.)))-.5),1.));
		rough=.62;
	}else{
		// down the hole, until a wall or the bottom is in the way
		vec3 p=vec3(q,0.);
		float went=0.;
		float wall=0.;
		vec3 got=vec3(0.);
		bool body=false;
		for(int i=0;i<22;i++){
			p+=vec3(d.xy,-1.)*.08;
			went+=.08;
			if(hex(p.xy)>rim){wall=1.;break;}
			if(went>depth)break;
			if(isgrub>.5){
				// a fat C spot the bottom, in rings
				float turn=TIME*wake*(.35+.5*r1)*(r2>.5?1.:-1.)+r1*6.28+.5*sin(TIME*wake*(1.+r2)+r1*9.);
				float c=cos(turn),z=sin(turn);
				vec3 g=vec3(mat2(vec2(c,z),vec2(-z,c))*p.xy,p.z+mix(.95,.42,torn*step(.5,lid))+.05*sin(TIME*wake*2.+r1*20.));
				float ang=atan(g.y,g.x);
				float bow=clamp(ang,-2.35,2.35);
				vec3 mid=vec3(cos(bow),sin(bow),0.)*.185;
				float fat=.150*(1.-.28*smoothstep(1.2,2.35,abs(bow)))*(.95+.07*sin(bow*16.));
				float f=length(g-mid)-fat;
				if(f<.03){
					body=true;
					got=normalize(g-mid);
					got.xy=mat2(vec2(c,-z),vec2(z,c))*got.xy;
					float head=smoothstep(2.05,2.3,bow);
					col=mix(vec3(.80,.74,.60),vec3(.42,.20,.08),head)*(.72+.28*sin(bow*16.+1.));
					break;
				}
			}
		}
		if(body){
			n=normalize(got+vec3(0.,0.,.25));
			rough=.22;
			col*=mix(1.,.55,clamp(-p.z-.3,0.,1.));
		}else if(wall>.5){
			n=normalize(vec3(-normalize(p.xy)*1.2,.35));
			col=grain*exp(-went*1.7)*.9;
		}else if(ishoney>.5){
			col=vec3(.55,.24,.030)*(.7+.5*r2);
			n=normalize(vec3(.25*(vec2(n3(vec3(spot.xy*300.,1.)),n3(vec3(spot.xy*300.,4.)))-.5),1.));
			rough=.05;
		}else{
			col=grain*.05;
		}
	}
	ALBEDO=col;
	ROUGHNESS=rough;
	SPECULAR=.5;
	EMISSION=(ishoney>.5&&e<rim&&!shut)?col*.10:vec3(0.);
	vec3 face=normalize((VIEW_MATRIX*MODEL_MATRIX*vec4(n,0.)).xyz);
	NORMAL=normalize(mix(NORMAL,face,.85));
	// from far away it is only a surface
	float far=smoothstep(.0,1.,fwidth(spot.x)/cell*2.2-.6);
	ALBEDO=mix(ALBEDO,wax*.62,far);
	ROUGHNESS=mix(ROUGHNESS,.6,far);
}
