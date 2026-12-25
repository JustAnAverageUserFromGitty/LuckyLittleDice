shader_type spatial;
render_mode cull_back,diffuse_burley;
// Paper with dots on it. Under it something can lie (bumps), and a dot can turn out to be deep.
#include "res://scripts/rooms/holes.gdshaderinc"
#include "res://scripts/rooms/people_noise.gdshaderinc"
uniform vec3 paper:source_color=vec3(.60,.62,.50);
uniform vec3 dot_:source_color=vec3(.44,.20,.19);
uniform float ink_=.13;                      // how much of the dots there is before they open. Hardly anything: one sees old paper
uniform float printed=1.;                    // 0: no paper. Bread, a pod
uniform float grain=1.;
uniform vec4 bumps[8];                       // xy, how high, how wide
uniform float flat_=0.;                      // the gentle one: small triangles, and they stay flat
uniform sampler2D wet:filter_linear,repeat_disable;   // where he has been with the sponge
uniform vec4 wet_at=vec4(0.,0.,0.,0.);       // from here to there
uniform vec4 gone=vec4(0.,0.,0.,0.);         // and where there is no paper any more
varying vec3 at;
varying vec3 look;
float heap(vec2 p){
	float h=0.;
	for(int i=0;i<8;i++){vec2 q=(p-bumps[i].xy)/max(bumps[i].w,.001);float d=dot(q,q);h+=bumps[i].z*exp(-d*1.6)*(1.+.16*sin(q.x*7.+q.y*5.+float(i)+now*3.));}
	return h;
}
void vertex(){
	at=VERTEX;
	VERTEX.z+=heap(VERTEX.xy);
	look=(inverse(MODEL_MATRIX)*vec4(CAMERA_POSITION_WORLD,1.)).xyz;
}
void fragment(){
	vec2 p=at.xy;
	vec3 v=vec3(p,heap(p))-look;
	float e=.0012;
	vec3 n=normalize(vec3(heap(p-vec2(e,0.))-heap(p+vec2(e,0.)),heap(p-vec2(0.,e))-heap(p+vec2(0.,e)),2.*e));
	float g=n3(vec3(p*420.,1.))*.5+n3(vec3(p*95.,4.))*.5;
	float old=n3(vec3(p*3.1,7.))*.6+n3(vec3(p*11.,2.))*.4;
	vec3 col=paper*(.84+.22*g*grain)*mix(vec3(1.),vec3(.90,.80,.62),smoothstep(.48,.80,old)*.7*printed);
	float seam=printed*smoothstep(.0012,.0,abs(mod(p.x+.17,.53)-.265));
	col*=1.-.35*seam;
	Hole h=hole_at(p,length(fwidth(p))*.7);
	float r=h.r*h.k;
	float rough=.86;
	if(flat_>.5){
		vec2 q=(p-h.c)/(cell*.30);
		float tri=max(abs(q.x)*.866+q.y*.5,-q.y);
		col=mix(col,dot_,smoothstep(.56,.50,tri)*printed);
	}else{
		// the print, a hair beside the hole
		float ink=smoothstep(h.r*1.02,h.r*.96,length(p-h.c-vec2(.0006,-.0004)))*(.86+.20*n3(vec3(p*700.,2.)));
		col=mix(col,mix(col,dot_,mix(ink_,.86,smoothstep(0.,.5,h.k))),ink*printed*(1.-smoothstep(.55,1.,h.k)));
		if(r>.0003){
			vec3 round_=rim(p,h,r);
			n=normalize(n+vec3(round_.xy,0.)*mix(.55,1.,strain));
			col=mix(col,mix(col*.70,dot_*.75,.35),round_.z*.75);
			rough=mix(rough,.45,round_.z);
			float in_=smoothstep(r*1.015,r*.985,h.d);
			if(in_>0.){
				vec3 m;
				vec4 q=pocket(p,v,h,r,col,him,m);
				col=mix(col,q.rgb,in_);
				n=normalize(mix(n,m,in_));
				rough=mix(rough,mix(.55,.08,q.a),in_);
				AO=mix(1.,.55,in_);
			}
		}
	}
	if(wet_at.z>wet_at.x){
		vec2 q=(p-wet_at.xy)/(wet_at.zw-wet_at.xy);
		float damp=texture(wet,q).r*step(0.,min(q.x,q.y))*step(max(q.x,q.y),1.);
		damp=smoothstep(.12,.62,damp+.16*(n3(vec3(p*26.,3.))-.5));
		col*=1.-.42*damp;
		rough=mix(rough,min(rough,.30),damp);
	}
	if(gone.z>gone.x){
		float torn=.010*(n3(vec3(p*70.,9.))-.5)+.004*(n3(vec3(p*260.,5.))-.5);
		float off=min(min(p.x-gone.x,gone.z-p.x),min(p.y-gone.y,gone.w-p.y))+torn;
		if(off>0.){
			// plaster, and what stays of the paste
			col=vec3(.36,.34,.30)*(.80+.24*n3(vec3(p*14.,6.))+.10*g);
			col=mix(col,vec3(.27,.22,.15),smoothstep(.50,.78,n3(vec3(p*vec2(9.,31.),8.)))*.5);
			col*=mix(.55,1.,smoothstep(0.,.010,off));
			n=vec3(0.,0.,1.);
			rough=.9;
			AO=1.;
		}else if(off>-.005)col=mix(col,vec3(.52,.50,.44),.7);
	}
	ALBEDO=col;
	ROUGHNESS=rough;
	SPECULAR=.45;
	NORMAL=normalize((VIEW_MATRIX*MODEL_MATRIX*vec4(n,0.)).xyz);
}
