shader_type spatial;
render_mode diffuse_burley;
// Small things that come out of the holes (holes.gd, Brood). kind 0: an insect, UV.x 0 body, 2..7 its legs, 8 feelers, y along the leg;
// INSTANCE_CUSTOM r is how many of its own lengths it has walked. kind 1: one of the young, UV.x 1 an eye; r how long it has been out.
#include "res://scripts/rooms/people_noise.gdshaderinc"
uniform float kind=0.;
uniform float now=0.;
varying vec3 at;
varying float mine;
varying float part;
void vertex(){
	at=VERTEX;
	mine=INSTANCE_CUSTOM.b;
	part=UV.x;
	if(kind<.5&&UV.x>1.5){
		if(UV.x<7.5){
			// three feet down, three in the air, and they stand still when it does
			float leg=UV.x-2.;
			float turn=mod(leg+(leg>2.5?0.:1.),2.);
			float a=INSTANCE_CUSTOM.r*TAU*1.6+turn*PI;
			VERTEX.z+=sin(a)*.13*UV.y;
			VERTEX.y+=max(0.,cos(a))*.10*UV.y;
		}else{
			VERTEX.x+=sin(now*11.+mine*20.+sign(at.x))*.05*UV.y;
			VERTEX.y+=sin(now*17.+mine*9.+at.x*30.)*.05*UV.y;
		}
	}
	if(kind>.5&&at.z<-.1&&abs(at.x)>.5)VERTEX.x*=1.+.16*sin(now*19.+mine*30.);      // it works its arms
}
void fragment(){
	if(kind<.5){
		float ring=smoothstep(.25,.75,abs(fract(at.z*13.)-.5)*2.);
		vec3 c=mix(vec3(.052,.022,.012),vec3(.115,.048,.020),mix(ring,.4,step(-.03,at.z)));
		ALBEDO=part>1.5?vec3(.085,.038,.018):c;
		ROUGHNESS=.24;
		SPECULAR=.6;
	}else{
		float g=n3(at*6.+mine*20.),b=n3(at*17.+mine*7.);
		vec3 c=mix(vec3(.50,.36,.27),vec3(.24,.145,.10),smoothstep(.45,.75,g))*(.75+.5*b);
		c=mix(c,vec3(.60,.42,.34),smoothstep(-.05,-.35,at.y)*.6);
		c*=mix(1.,.30,smoothstep(.028,.0,abs(at.y+.10-.05*at.x*at.x))*step(.35,at.z));      // its mouth
		ALBEDO=part>.5?vec3(.006,.005,.004):c;
		ROUGHNESS=part>.5?.03:.13;
		SPECULAR=.65;
		SSS_STRENGTH=part>.5?0.:.3;
	}
}
