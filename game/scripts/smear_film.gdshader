shader_type canvas_item;
// Blood that has been wiped about (wipe_smudge.gd). The picture says only how thick the film is. Thin, it stains whatever is under it, thick, it is
// dark and wet and catches the light; where it has nearly run out it breaks up.
uniform sampler2D under:hint_screen_texture,filter_linear;
uniform float seen=1.;
float h2(vec2 q){return fract(sin(dot(q,vec2(127.1,311.7)))*43758.5);}
float n2(vec2 q){vec2 i=floor(q),f=fract(q);f=f*f*(3.-2.*f);return mix(mix(h2(i),h2(i+vec2(1,0)),f.x),mix(h2(i+vec2(0,1)),h2(i+vec2(1,1)),f.x),f.y);}
float film(sampler2D pic,vec2 uv){
	vec2 s=1./vec2(640.,360.);
	vec2 q=uv/s;
	uv+=s*(vec2(n2(q*.21),n2(q*.21+7.))-.5)*3.2+s*(vec2(n2(q*.9),n2(q*.9+5.))-.5)*.9;     // never a ruled edge
	float t=texture(pic,uv).a*.34;
	for(int i=0;i<6;i++){float k=float(i)*1.047;t+=texture(pic,uv+vec2(cos(k),sin(k))*s*1.5).a*.11;}
	return t;
}
void fragment(){
	vec2 q=UV*vec2(640.,360.);
	vec2 s=.7/vec2(640.,360.);
	float t=film(TEXTURE,UV);
	float grain=n2(q*.45)*.6+n2(q*1.3)*.4;
	float dry=smoothstep(.0,.30,t+(grain-.52)*.30);          // it skips where there is little left
	float deep=t*mix(dry,1.,smoothstep(.35,.7,t))*(.72+.56*n2(q*.07+3.));
	deep+=.22*smoothstep(.10,.26,t)*(1.-smoothstep(.26,.48,t))*n2(q*.16);   // and dries darkest along its edge
	vec3 below=texture(under,SCREEN_UV).rgb;
	vec3 c=below*exp(-vec3(.62,3.3,3.0)*deep*1.35)+vec3(.085,.0,.004)*(1.-exp(-2.6*deep));
	vec2 slope=vec2(film(TEXTURE,UV+vec2(s.x,0.))-t,film(TEXTURE,UV+vec2(0.,s.y))-t)*2.4;
	vec3 n=normalize(vec3(-slope,.55));
	float wet=smoothstep(.30,.75,t);
	c+=vec3(1.,.86,.84)*pow(max(0.,dot(n,normalize(vec3(-.42,-.62,.72)))),26.)*wet*.30;
	COLOR=vec4(c,step(.004,t)*seen);
}
