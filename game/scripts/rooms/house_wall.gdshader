shader_type spatial;
render_mode diffuse_burley,specular_schlick_ggx;
// Tiles, carpet, cloth and painted ceiling for the house. World space, so pieces meet without a seam.
uniform vec3 tone : source_color=vec3(.6);
uniform vec3 under : source_color=vec3(.3);
uniform int kind=0;            // 0 wall tile, 1 floor tile, 2 pile (carpet, rug, towel), 3 woven cloth, 4 ceiling
uniform float gloss=.2;
uniform float cracked=1.;      // 0 where something is to be read on the wall
varying vec3 w;varying vec3 wn;
float h1(vec2 p){vec3 q=fract(vec3(p.xyx)*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
float n2(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(h1(i),h1(i+vec2(1,0)),f.x),mix(h1(i+vec2(0,1)),h1(i+vec2(1,1)),f.x),f.y);}
float fb(vec2 p){return .55*n2(p)+.28*n2(p*2.1+7.)+.17*n2(p*4.4+3.);}
void vertex(){w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;wn=mat3(MODEL_MATRIX)*NORMAL;}
void fragment(){
	vec3 a=abs(wn);
	vec2 p=a.y>.7?w.xz:(a.x>.7?w.zy:w.xy);
	float far=length(VERTEX);float close=1.-smoothstep(1.5,5.,far);
	vec3 c=tone;float rough=1.-gloss;float bump=0.;
	if(kind<2){
		vec2 cell=kind==0?vec2(.15,.15):vec2(.20,.20);
		vec2 q=p/cell;vec2 id=floor(q);vec2 f=fract(q);
		vec2 e=min(f,1.-f)*cell;float d=min(e.x,e.y);
		float px=max(fwidth(p.x)+fwidth(p.y),1e-5);
		float joint=1.-smoothstep(.0014,.0024+px,d);
		float k=h1(id);
		if(kind==1)c=mix(tone,under,step(.5,fract((id.x+id.y)*.5))*.86);
		c*=.94+.10*k+.05*fb(p*7.+k*9.);
		// Limescale and soap low down, and the joints are never white again.
		c=mix(c,c*vec3(.90,.87,.78),smoothstep(.55,.75,fb(p*2.3))*.5);
		c=mix(c,vec3(.30,.28,.23)*(.7+.5*fb(p*11.)),joint*.8);
		rough=mix(rough+.10*fb(p*23.),.9,joint);
		bump=-.0011*joint*close+.00012*sin(p.x*31.+k*9.)*sin(p.y*27.+k*5.);
	}else if(kind==2){
		float t=n2(p*340.)*.6+n2(p*130.)*.4;
		float worn=fb(p*1.6);
		c=mix(under,tone,.35+.65*t)*(.80+.34*worn);
		rough=1.;bump=.0011*t*close;
	}else if(kind==3){
		close=1.-smoothstep(.35,1.1,far);
		// Threads finer than a pixel would swim.
		close*=1.-smoothstep(.9,2.2,fwidth((w.x+w.y+w.z)*1500.));
		float warp=sin((w.x+w.y+w.z)*1500.)*sin((w.x-w.z+w.y*.5)*1500.);
		c=mix(tone,under,.25*fb(p*4.)+.10*warp*close);
		rough=.94;bump=.00025*warp*close+.0007*fb(p*30.)*close;
	}else{
		c*=.86+.22*fb(p*.9);
		c=mix(c,c*vec3(.86,.76,.58),smoothstep(.62,.75,fb(p*.7+4.))*.45);
		// strokes of the trowel, wide and crossing, only to be seen where light grazes it
		float stroke=fb(vec2(p.x*3.1+p.y*1.2,p.y*9.)+fb(p*2.)*1.5);
		float fine_=fb(p*90.);
		c*=.95+.09*stroke;
		// where it has settled: thin cracks that branch and stop
		vec2 cq=p*1.15+vec2(fb(p*3.1),fb(p*2.7+9.))*.55;
		float line=abs(fb(cq)-.5);
		float px=fwidth(cq.x)+fwidth(cq.y);
		float crack=(1.-smoothstep(.0,.0016+px*.4,line))*smoothstep(.56,.70,fb(p*.62+13.));
		c=mix(c,c*vec3(.52,.47,.42),crack*.6*cracked);
		// scuffs and hand marks low down
		c*=1.-.10*smoothstep(.52,.72,fb(vec2(p.x*2.2,p.y*7.)+31.))*(1.-smoothstep(.5,1.5,abs(w.y-.75)));
		rough=.97;bump=(.0004*fine_+.0016*stroke-.0014*crack*cracked)*close;
	}
	vec3 dx=dFdx(VERTEX),dy=dFdy(VERTEX);
	vec3 r1=cross(dy,NORMAL),r2=cross(NORMAL,dx);
	float det=dot(dx,r1);
	NORMAL=normalize(max(abs(det),1e-9)*NORMAL-sign(det)*(dFdx(bump)*r1+dFdy(bump)*r2)*.8);
	ALBEDO=c;ROUGHNESS=clamp(rough,.05,1.);SPECULAR=kind<2?.5:.2;
}
