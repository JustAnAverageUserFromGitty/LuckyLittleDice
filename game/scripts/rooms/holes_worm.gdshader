shader_type spatial;
render_mode diffuse_burley;
// What lives in them: pale, soft, in rings like a maggot. It puts its head out, feels about, draws back, and then crawls over the skin to another
// hole and down into that one, on its belly, drawing itself together and stretching. After a while it comes back the other way.
// INSTANCE_CUSTOM: xyz where the other hole is (metres, seen from this one, z out of the skin), w how far the skin bulges between them.
// COLOR: r how thick, g how long, b its own beat, a when it comes. (holes.gd, grubs)
#include "res://scripts/rooms/people_noise.gdshaderinc"
uniform float out_=0.;                       // 0 all of them inside, 1 all of them have been out
uniform float all_=0.;                       // 1: no more crawling. All of them, all the way, straight at him
uniform float now=0.;
uniform vec3 tone:source_color=vec3(.76,.66,.49);
varying float along;
varying float mine;
varying float round_;

// The way it goes: s metres from the rim of the first hole. Up over the rim, along the skin in a bend, over the other rim and down.
vec3 road(float s,vec4 to,float r,float seed){
	float D=length(to.xyz);
	vec3 dir=to.xyz/max(D,.0001);
	vec3 side=normalize(cross(vec3(0.,0.,1.),dir));
	float e=min(1.9*r,D*.45);
	float T=D+e;
	float q=T-s;
	float l,h;
	if(s<0.){l=0.;h=s;}
	else if(s<e){l=s*s/(2.*e);h=s-l;}
	else if(q<0.){l=D;h=q;}
	else if(q<e){l=D-q*q/(2.*e);h=q-q*q/(2.*e);}
	else{l=s-e*.5;h=e*.5;}
	float k=clamp(l/D,0.,1.);
	return dir*l+vec3(0.,0.,h+4.*to.w*k*(1.-k))+side*sin(k*3.1416)*D*(.34*sin(seed*31.)+.13*sin(k*9.+seed*17.));
}
void vertex(){
	vec4 to=INSTANCE_CUSTOM;
	float r=COLOR.r,big=COLOR.g,seed=COLOR.b;
	along=VERTEX.z;
	mine=seed;
	float ring=pow(.5+.5*sin(VERTEX.z*92.),.6);
	round_=ring;
	float come=smoothstep(COLOR.a*.7,COLOR.a*.7+.3,out_);
	float L=min(big,r*11.);
	float T=length(to.xyz)+1.9*r;
	float far=T+L+3.*r;
	float beat=now/(5.2+3.4*seed)+seed*7.;
	float u=fract(beat);
	bool back=mod(floor(beat),2.)>.5;
	// a look first, and back in. Then off, in pushes: stretch, stop, draw up
	float look=.45*L*smoothstep(0.,.07,u)*(1.-smoothstep(.13,.19,u))*(.8+.2*sin(now*7.));
	float g=clamp((u-.20)/.74,0.,1.);
	float n=6.+floor(seed*3.);
	float push=g*n*6.2832;
	float head=max(look-r*1.5,mix(-1.5*r,far,g-sin(push)/(n*6.2832)*.9));
	head=min(head,mix(-1.5*r,far,come));
	float body=L*(1.+.13*sin(push-1.2));
	float s=head-body*(1.-VERTEX.z);
	float a=back?T-s:s;
	float w=back?-1.:1.;
	vec3 p=road(a,to,r,seed);
	vec3 t=normalize(road(a+w*r*.25,to,r,seed)-road(a-w*r*.25,to,r,seed));
	vec3 side=normalize(cross(vec3(0.,0.,1.),to.xyz));
	side=normalize(side-t*dot(side,t));
	vec3 up=cross(t,side)*w;
	// its front end off the skin, feeling where to go
	float front=smoothstep(.62,1.,VERTEX.z);
	float free_=smoothstep(0.,2.*r,head)*smoothstep(0.,3.*r,T-head);
	p+=(vec3(0.,0.,1.)*(.9+.9*sin(now*2.9+seed*20.))+side*2.1*sin(now*(3.7+seed)+seed*9.))*r*front*front*free_;
	float swell=(.90+.16*ring*smoothstep(1.,.9,VERTEX.z))*(1.+.15*sin(VERTEX.z*11.-push));
	vec3 pos=p+(side*VERTEX.x+up*VERTEX.y)*r*swell;
	vec3 nor=side*NORMAL.x+up*NORMAL.y+t*NORMAL.z;
	// all of them at once
	float z=VERTEX.z;
	vec3 out3=vec3(VERTEX.xy*r*swell,z*big);
	out3.x+=(sin(now*(2.+seed)+seed*40.)*2.6+(seed-.5)*7.)*z*z*r;
	out3.y+=(cos(now*(1.7+seed)+seed*23.)*2.4-1.7)*z*z*r;
	VERTEX=mix(pos,out3,all_);
	NORMAL=normalize(mix(nor,NORMAL,all_));
}
void fragment(){
	float g=n3(vec3(UV*vec2(9.,40.),mine*30.));
	vec3 col=tone*(.78+.30*g)*mix(vec3(.80,.62,.50),vec3(1.),round_);
	col=mix(col,vec3(.42,.27,.17),smoothstep(.16,.10,abs(UV.x-.25))*.45);       // what it has eaten shows through the back
	col=mix(col,vec3(.40,.22,.15),smoothstep(.10,.0,along)*.6);
	float head=smoothstep(.955,.965,along);
	col=mix(col,vec3(.21,.095,.045)*(.7+.6*g),head);
	ALBEDO=col;
	ROUGHNESS=mix(.26,.14,head);
	SPECULAR=.55;
	SSS_STRENGTH=.25*(1.-head);
	BACKLIGHT=vec3(.26,.15,.09)*(1.-head);
}
