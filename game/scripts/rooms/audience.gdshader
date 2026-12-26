shader_type spatial;
render_mode cull_disabled,diffuse_burley;
#include "res://scripts/rooms/people_noise.gdshaderinc"
#include "res://scripts/rooms/people_real.gdshaderinc"
// Everybody in the house (f094_house.gd). Meshes: tests/bake_audience.gd. COLOR.r says what a point is, COLOR.a how far it goes with the head.
// INSTANCE_CUSTOM: x = their own shade, y = their own time, z = how late they are, w = how much they mind him.
uniform vec3 neck=vec3(0.,1.05,.03);
uniform vec3 him=vec3(0.,1.6,0.);
uniform vec3 him_late=vec3(0.,1.6,0.);
uniform float heed=1.;           // 0: they look where they are facing. 1: at him
uniform bool strands_=false;
uniform float day=0.;            // 1: ordinary clothes and faces, washed this week (the aeroplane, F083)
uniform sampler2D strands : filter_linear_mipmap,repeat_disable;
varying vec3 rest;
varying flat vec4 own;
varying float kind;
void vertex(){
	rest=vec3(UV,UV2.x);
	own=INSTANCE_CUSTOM;
	kind=COLOR.r;
	// The head goes first, as far as a neck goes, and the shoulders give the rest.
	float w=smoothstep(.02,.80,COLOR.a);
	float chest=smoothstep(neck.y-.52,neck.y-.08,VERTEX.y);
	if(chest>.001){
		vec3 at_=(MODEL_MATRIX*vec4(neck,1.)).xyz;
		vec3 d=normalize(transpose(mat3(MODEL_MATRIX))*(mix(him,him_late,own.z)-at_));
		float much=clamp(heed*own.w+max(0.,own.w-1.),0.,1.);
		float ang=atan(d.x,d.z);
		float yaw_=clamp(ang,-1.20,1.20);
		float body=clamp(ang-yaw_,-.42,.42)*much*chest;
		yaw_=yaw_*much+.05*sin(TIME*.31+own.y*17.);
		float up=clamp(asin(clamp(d.y,-1.,1.)),-.55,.55)*much;
		float side=(own.x-.5)*.34*much;        // heads are never quite straight on
		yaw_*=w;up*=w;side*=w;
		mat3 a=mat3(vec3(cos(side),sin(side),0.),vec3(-sin(side),cos(side),0.),vec3(0.,0.,1.));
		mat3 b=mat3(vec3(1.,0.,0.),vec3(0.,cos(up),-sin(up)),vec3(0.,sin(up),cos(up)));
		mat3 c=mat3(vec3(cos(yaw_),0.,-sin(yaw_)),vec3(0.,1.,0.),vec3(sin(yaw_),0.,cos(yaw_)));
		mat3 all=c*b*a;
		vec3 p=neck+all*(VERTEX-neck);
		vec3 spine=vec3(0.,0.,neck.z-.02);
		mat3 e=mat3(vec3(cos(body),0.,-sin(body)),vec3(0.,1.,0.),vec3(sin(body),0.,cos(body)));
		VERTEX=spine+e*(p-spine);
		NORMAL=e*all*NORMAL;
	}
}
void fragment(){
	if(!FRONT_FACING)NORMAL=-NORMAL;
	vec2 at=lies(rest);
	if(strands_){
		vec2 s=texture(strands,UV).ra;
		float one=clamp((s.x-.5)*2.1+.5,0.,1.);
		if(UV2.y>1.5){s.y=1.;one=.5;}
		if(s.y<mix(.70,.16,one))discard;
		ALBEDO=mix(vec3(.030,.022,.018),vec3(.115,.110,.105),step(.72,own.x))*mix(.4,1.5,one);
		ROUGHNESS=.62;
		SPECULAR=.25;
	}else if(kind>.9){
		// Bones under skin and nothing on it. Their hands are the same.
		vec3 q=rest-vec3(0.,1.574,0.);
		float ax=abs(q.x),front=smoothstep(.035,.075,rest.z)*step(1.42,rest.y);
		float socket=exp(-pow((ax-.033)/.023,2.)-pow((q.y+.001)/.016,2.))*front;
		float mouth=exp(-pow(ax/.022,4.)-pow((q.y+.073)/.010,2.))*front;
		vec3 c=mix(vec3(.31,.27,.235),vec3(.225,.195,.180),own.x)*mix(.90,1.08,n3(rest*60.+own.x*9.))*blotched(rest+own.x,at+own.xy,1.);
		// Old hands, thin necks: blood where the skin is thin, blue where a vein is.
		c=mix(c,c*vec3(1.10,.80,.76),.55*smoothstep(.45,.75,n3(rest*21.+own.x*5.)));
		c=mix(c,c*vec3(.72,.80,.96),.40*smoothstep(.62,.72,n3(rest*vec3(70.,16.,70.)+own.y*7.)));
		c*=mix(1.,1.75,day);
		c*=1.-clamp(.62*socket+.22*mouth,0.,.8);
		float back=smoothstep(.078,.022,rest.z),line=q.y-mix(.058-.20*max(0.,ax-.040),-.055,back);
		c=mix(c,vec3(.05,.04,.035),smoothstep(-.004,.010,line)*step(1.45,rest.y)*(1.-smoothstep(.074,.084,ax)));
		ALBEDO=c;
		ROUGHNESS=mix(.58,.40,front*exp(-pow(ax/.030,2.)));
		SPECULAR=.38;
		NORMAL=raised(VERTEX,NORMAL,n3(rest*90.+own.x*3.)*.0005);
		NORMAL=woven(NORMAL,VERTEX,at*21.,texture(skin_n,at*21.).rgb,1.1);
	}else{
		// Their good clothes. They have been dark ones for a long time.
		vec3 top=mix(vec3(.026,.027,.034),vec3(.052,.034,.032),fract(own.x*7.));
		top=mix(top,vec3(.085,.080,.072),step(.80,fract(own.x*13.))*step(kind,.1));
		vec3 c=kind>.6?vec3(.03,.026,.024):kind>.4?vec3(.045,.045,.052):top;
		if(day>.5&&kind<.6){
			float o=fract(own.x*7.3+kind*3.1);
			c=kind>.4?mix(vec3(.050,.058,.085),vec3(.10,.088,.070),step(.55,o)):(o<.2?vec3(.20,.075,.065):o<.4?vec3(.080,.12,.19):o<.6?vec3(.25,.24,.215):o<.8?vec3(.085,.13,.095):vec3(.17,.13,.08));
		}
		float size=kind>.2&&kind<.6?3.2:5.;
		c*=mix(.80,1.18,n3(rest*vec3(12.,7.,12.)+own.x*4.))*(.4+1.2*texture(cloth_d,at*size).r);
		// Dust of all the years they have been sitting here.
		c=mix(c,vec3(.085,.080,.072),.30*(1.-day)*smoothstep(.45,.80,n3(rest*vec3(26.,18.,26.)+own.y*5.))*smoothstep(-.2,.7,(INV_VIEW_MATRIX*vec4(NORMAL,0.)).y));
		ALBEDO=c;
		ROUGHNESS=.94;
		NORMAL=woven(NORMAL,VERTEX,at*size,texture(cloth_n,at*size).rgb,2.4);
		SPECULAR=.12;
	}
}
