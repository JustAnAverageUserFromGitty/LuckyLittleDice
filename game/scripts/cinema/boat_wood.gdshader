shader_type spatial;
// The boat's boards, painted walls and cloth. Grain, relief and weave: "Rough Wood" and "Rough Linen" (Poly Haven, CC0).
// UV is metres along and across every single piece, COLOR what tools/boat_wood.py knows about it.
uniform sampler2D grain : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D relief : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 tone : source_color = vec3(.5,.32,.19);
uniform int kind = 0;             // 0 wood, 1 painted boards, 2 cloth
uniform float rain = 1.;          // the open deck is wet
varying vec3 at;
varying float ends;
float h2(vec2 p){ p=fract(p*vec2(.1031,.1030)); p+=dot(p,p.yx+33.33); return fract((p.x+p.y)*p.x); }
float n2(vec2 p){ vec2 k=floor(p),f=fract(p); f=f*f*(3.-2.*f); return mix(mix(h2(k),h2(k+vec2(1,0)),f.x),mix(h2(k+vec2(0,1)),h2(k+vec2(1,1)),f.x),f.y); }
void vertex(){ at=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
void fragment(){
	vec2 p=UV.yx*(kind==2?vec2(2.6):vec2(1.5,.62));
	vec3 g=texture(grain,p).rgb;
	float l=dot(g,vec3(.3,.59,.11));
	vec3 c=tone;
	float rough=.62,deep=1.;
	float edge=min(COLOR.g,1.-COLOR.g);
	float stain=n2(UV*vec2(1.3,2.1))*.6+n2(UV*7.)*.4;
	if(kind==0){
		c*=.72+.50*COLOR.r;                                   // no two boards are the same
		c*=mix(vec3(.42),vec3(1.62),smoothstep(.03,.34,l));
		c=mix(c,vec3(dot(c,vec3(.33)))*1.05,.28*smoothstep(.45,.75,stain));   // greyed by the weather
		c*=.45+.55*smoothstep(0.,.045,edge);                  // tar and dirt in the seams
		if(COLOR.a>.25&&COLOR.a<.75){                         // a whole wall in one piece: boards all the same
			float n=UV.y/.205;
			c*=(.72+.5*h2(vec2(floor(n),3.)))*(.30+.70*smoothstep(1.,.93,abs(fract(n)-.5)*2.));
		}
		c*=1.-.45*step(.75,COLOR.a);
		rough=mix(.44,.74,stain);
		deep=.9;
	}else if(kind==1){
		float board=abs(fract(UV.y/.135)-.5)*2.;              // tongue and groove under many coats of paint
		float groove=smoothstep(.93,1.,board);
		c*=.94+.10*smoothstep(.05,.3,l);
		c*=1.-.55*groove;
		float grime=smoothstep(.45,.85,stain)*(.35+.65*smoothstep(1.4,.05,at.y));
		c=mix(c,c*vec3(.62,.55,.42),grime*.75);
		float run=smoothstep(.62,.93,n2(vec2(UV.x*9.,UV.y*.7)))*smoothstep(.9,.2,at.y);
		c=mix(c,vec3(.20,.10,.045),run*.35);
		float chip=smoothstep(.77,.80,n2(UV*31.)*.55+n2(UV*7.+3.)*.45);
		c=mix(c,vec3(.20,.13,.08)*(.6+l*2.),chip);
		rough=mix(.38,.6,stain);
		deep=.45;
	}else{
		c*=.62+1.05*smoothstep(.15,.75,l);
		c*=.82+.30*stain;
		rough=.95;
		deep=1.;
	}
	// Outside everything streams with water, and it stands in the low places.
	float out_=rain*smoothstep(-2.0,-2.35,at.z);
	float pool=smoothstep(.45,.62,n2(at.xz*1.7)*.65+n2(at.xz*5.3)*.35)*step(.8,NORMAL.y*.0+1.)*smoothstep(.06,.0,at.y);
	if(kind!=2){
		c*=1.-.42*out_;
		rough=mix(rough,mix(.26,.06,pool),out_);
		deep*=1.-.85*pool*out_;
	}
	ALBEDO=c;
	ROUGHNESS=rough;
	SPECULAR=kind==2?.2:.5;
	NORMAL_MAP=texture(relief,p).rgb;
	NORMAL_MAP_DEPTH=deep;
}
