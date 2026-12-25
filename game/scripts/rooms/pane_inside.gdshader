shader_type spatial;
render_mode unshaded,shadows_disabled,cull_disabled;
// A pane seen from in there: his breath on it, and the marks of the side of his fists.
uniform float breath=0.;
uniform float mark=0.;
uniform vec2 at0=vec2(-.1,.02);
uniform vec2 at1=vec2(.09,.05);
float h(vec2 p){return fract(sin(dot(p,vec2(41.3,289.1)))*43758.5);}
float n(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y);}
float fist(vec2 p){
	p.x*=1.7;
	float d=length(p*vec2(1.,.62));
	return smoothstep(.040,.020,d+.014*n(p*70.))*(.6+.4*n(p*130.));
}
void fragment(){
	vec2 p=(UV-.5)*vec2(.40,-.56);
	float fog=smoothstep(.15,.02,length((p-vec2(0.,-.10))*vec2(1.,1.25)))*(.04+.09*breath)*(.7+.5*n(p*40.));
	float f=max(fist(p-at0),fist(p-at1))*mark;
	float dirt=.016*n(p*18.)+.014*n(p*90.);
	ALBEDO=vec3(.62,.66,.68);
	ALPHA=clamp(fog+.20*f+dirt,0.,.6);
}
