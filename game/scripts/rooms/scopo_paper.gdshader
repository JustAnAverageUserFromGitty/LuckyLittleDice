shader_type spatial;
render_mode cull_disabled;
// Newsprint: columns, a headline and a grey picture. No words: nothing here is meant to be read.
float h(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
void fragment(){
	vec2 u=UV;
	vec3 c=vec3(.80,.785,.74);
	float ink=0.;
	vec2 m=step(vec2(.06,.05),u)*step(u,vec2(.94,.95));
	float in_=m.x*m.y;
	if(u.y<.17){ink=step(.35,h(floor(u*vec2(26.,1.))+3.))*step(.08,u.y)*step(u.y,.145);}
	else if(u.y<.50&&u.x<.62){ink=.35+.35*smoothstep(.2,.7,h(floor(u*42.)));}
	else{
		vec2 q=vec2(u.x*4.,u.y*62.);
		float col=fract(q.x);
		ink=step(.08,col)*step(col,.92)*step(.45,fract(q.y))*step(.22,h(floor(vec2(u.x*90.,q.y))))*.75;
	}
	float far=clamp(fwidth(u.y)*62.,0.,1.);
	ink=mix(ink,ink*.55+.12,far);
	ALBEDO=mix(c,vec3(.10),ink*in_);
	ROUGHNESS=.95;
	BACKLIGHT=vec3(.28,.27,.24);
}
