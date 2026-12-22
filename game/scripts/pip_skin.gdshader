shader_type spatial;
render_mode diffuse_burley,specular_schlick_ggx;
// Pip's skin at the five steps from a drawing to a person. Vertex colour from tools/build_hands.py: r creases, g redness, b nails.
uniform int look=0;
uniform float puff=.0;                       // rounder than a person's hand, while Pip is still a drawing
const vec3 TONE[5]={vec3(.96,.56,.71),vec3(.955,.56,.69),vec3(.93,.52,.60),vec3(.80,.50,.555),vec3(.80,.565,.46)};
varying vec3 at;
float h3(vec3 q){return fract(sin(dot(q,vec3(127.1,311.7,74.7)))*43758.5);}
float n3(vec3 q){vec3 i=floor(q),f=fract(q);f=f*f*(3.-2.*f);
	return mix(mix(mix(h3(i),h3(i+vec3(1,0,0)),f.x),mix(h3(i+vec3(0,1,0)),h3(i+vec3(1,1,0)),f.x),f.y),mix(mix(h3(i+vec3(0,0,1)),h3(i+vec3(1,0,1)),f.x),mix(h3(i+vec3(0,1,1)),h3(i+vec3(1,1,1)),f.x),f.y),f.z);}
void vertex(){at=vec3(UV*9.,UV.x*3.);VERTEX+=NORMAL*puff;}
vec3 lin(vec3 c){return pow(c,vec3(2.2));}
void fragment(){
	float crease=smoothstep(.50,.60,COLOR.r);
	float real=clamp(float(look)-1.,0.,3.)/3.;
	if(look<2){
		// Three flat tones from one lamp, as Pip is drawn
		float lit=dot(NORMAL,normalize(vec3(-.45,.62,.65)));
		vec3 c=TONE[look];
		c=lit>.78?mix(c,vec3(1.),.30):(lit>.18?c:c*vec3(.86,.66,.76));
		c=mix(c,c*vec3(.80,.55,.68),step(.62,crease)*.8);
		if(COLOR.b>.6&&look==1)c=mix(c,vec3(1.,.80,.87),.7);
		ALBEDO=vec3(0.);
		EMISSION=lin(c);
		SPECULAR=0.;
		ROUGHNESS=1.;
	}else{
		float blotch=n3(at*22.)*.6+n3(at*60.)*.4;
		vec3 c=lin(TONE[look])*mix(1.,mix(.86,1.12,blotch),.35+.65*real);
		c=mix(c,c*vec3(1.10,.80,.80),COLOR.g*(.25+.4*real));
		c=mix(c,c*vec3(.58,.40,.40),crease*(.35+.40*real));
		c=mix(c,mix(c*1.25,vec3(.72,.47,.46),.5),COLOR.b*.6*(1.-crease));
		ALBEDO=c;
		ROUGHNESS=mix(mix(.46,.60,blotch),.24,COLOR.b);
		SPECULAR=.35;
		BACKLIGHT=vec3(.20,.05,.05);
	}
}
