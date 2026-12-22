shader_type spatial;
// Every part of every machine in the arcade. COLOR.r says which part it is, INSTANCE_CUSTOM which machine.
// custom: x colours, y pattern, z how alive its screen is (0 dead, .5 snow, 1 playing to nobody), w its own time
uniform float watched=0.;            // for a moment, all of them look
uniform vec3 eye_at=vec3(0.);
uniform float power=1.;
uniform float calm=0.;
varying flat vec4 me;
varying flat vec3 here;
varying flat vec3 across;
float h1(vec2 p){p=fract(p*vec2(123.34,456.21));p+=dot(p,p+45.32);return fract(p.x*p.y);}
float n2(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(h1(i),h1(i+vec2(1,0)),f.x),mix(h1(i+vec2(0,1)),h1(i+vec2(1,1)),f.x),f.y);}
vec3 pick(float k){
	vec3 a[6]={vec3(.50,.10,.08),vec3(.06,.22,.36),vec3(.55,.33,.05),vec3(.07,.27,.19),vec3(.27,.09,.32),vec3(.58,.50,.36)};
	return a[int(mod(k,6.))];
}
void vertex(){
	me=INSTANCE_CUSTOM;
	here=(MODEL_MATRIX*vec4(0.,1.3,.4,1.)).xyz;
	across=normalize((MODEL_MATRIX*vec4(1.,0.,0.,0.)).xyz);
}
void fragment(){
	int part=int(COLOR.r*10.+.5);
	vec2 u=UV;
	float dirt=n2(u*vec2(9.,7.)+me.w*40.)*.6+n2(u*41.+me.w*17.)*.4;
	vec3 a=pick(floor(me.x*31.)),b=pick(floor(me.x*31.)+1.+floor(me.y*3.)),c=pick(floor(me.x*31.)+3.);
	vec3 col=vec3(.022);
	float rough=.55;
	vec3 glow=vec3(0.);
	float t=TIME*(calm>.5?.25:1.)+me.w*60.;
	float bad=step(.90,h1(vec2(floor(t*9.),me.w*77.)))*(1.-calm);
	float live=me.z*power*(1.-.55*bad);
	if(part==0){
		// painted sides: a burst, a road, or waves, rubbed off where people leaned
		float k=me.y*3.;
		float s;
		if(k<1.){vec2 q=u-vec2(.36,1.25);s=step(.5,fract(atan(q.y,q.x)*2.55+length(q)*.3));}
		else if(k<2.){s=step(.5,fract((u.y+abs(u.x-.36)*1.3)*2.6));}
		else{s=step(.5,fract(u.y*2.1+.16*sin(u.x*11.+u.y*3.)));}
		col=mix(a,b,s);
		float band=smoothstep(.012,.008,abs(abs(u.y-1.02)-.16));
		col=mix(col,c,band);
		float worn=smoothstep(.55,.70,n2(u*vec2(5.,8.)+me.w*90.)+.30*smoothstep(.5,.0,u.y));
		col=mix(col,vec3(.13,.095,.065),worn*.75);
		rough=.42+.4*worn;
	}else if(part==1){col=vec3(.030,.029,.034);rough=.62;}
	else if(part==2){
		vec2 p=(u-.5)*vec2(1.12,1.);
		float r=dot(p,p);
		p*=1.+.16*r;
		float inside=smoothstep(.485,.47,max(abs(p.x),abs(p.y)));
		col=mix(vec3(.02),vec3(.012,.015,.017),inside);
		rough=mix(.6,.10,inside);
		vec3 play=vec3(0.);
		if(me.z>.75){
			vec2 g=floor((p+.5)*vec2(28.,30.));
			float row=floor(g.y/4.);
			float march=floor(t*1.6);
			vec2 e=vec2(mod(g.x+march+row*2.,7.),mod(g.y,4.));
			float body=step(e.x,3.5)*step(e.y,2.5)*step(.32,h1(vec2(abs(e.x-1.5),e.y)+row*3.+floor(me.w*50.)));
			play+=pick(row+me.w*9.)*2.2*body*step(4.,g.y)*step(g.y,19.);
			float ship=floor(14.+9.*sin(t*.7));
			play+=vec3(.7,1.,.8)*step(abs(g.x-ship),1.)*step(abs(g.y-26.),.5);
			play+=vec3(1.,.9,.5)*step(abs(g.x-ship),.2)*step(abs(mod(g.y+floor(t*22.),30.)-4.),1.);
		}else if(me.z>.25){
			float s=h1(floor(p*vec2(170.,130.))+floor(t*24.));
			play=vec3(.55,.62,.70)*s*(.35+.65*smoothstep(.0,.3,abs(fract(p.y*.8+t*.23)-.5)));
		}
		// two eyes, and they know where he is
		vec3 to_=eye_at-here;
		float aside=clamp(dot(normalize(vec3(to_.x,0.,to_.z)),across),-1.,1.);
		float lid=.13*(1.-.96*step(.965,fract(t*.31)));
		float eyes=0.;
		for(int s=-1;s<=1;s+=2){
			vec2 q=p-vec2(.19*float(s),-.02);
			float white=smoothstep(1.,.92,length(q/vec2(.13,lid)));
			float hole=smoothstep(.055,.048,length(q-vec2(.075*aside,.012)));
			eyes+=white*(1.-hole);
		}
		play=mix(play,vec3(.95,.93,.80)*eyes*1.5,watched*step(.25,me.z));
		float lines=.72+.28*sin(p.y*480.);
		glow=play*inside*lines*live*1.15*(1.-r*1.3);
		glow+=vec3(.010,.014,.018)*inside*live;
	}else if(part==3){
		col=mix(vec3(.05,.05,.055),a*.5,.5);
		rough=.5;
		vec2 q=u;
		float ring=length(q-vec2(.20,.5));
		col=mix(col,vec3(.015),smoothstep(.075,.07,ring));
		for(int k=0;k<4;k++){
			vec2 w=vec2(.50+.12*float(k%3),.36+.26*float(k/2)+.03*float(k%2));
			float d=length((q-w)*vec2(1.,.55));
			col=mix(col,pick(float(k)+me.w*20.)*1.5,smoothstep(.034,.030,d));
			if(d<.034)rough=.22;
		}
	}else if(part==4){
		// its name, in letters nobody can read any more
		vec2 g=u*vec2(9.,1.);
		float l=floor(g.x);
		vec2 q=fract(g);
		float on=step(.12,q.x)*step(q.x,.86)*step(.24,u.y)*step(u.y,.76)*step(1.,l)*step(l,7.);
		vec2 cell=floor(vec2(q.x*4.,(u.y-.24)/.52*5.));
		float letter=on*step(.38,h1(cell+l*7.+floor(me.y*90.)));
		vec3 back=mix(a,c,u.y);
		col=mix(back,vec3(.85,.78,.6),letter);
		rough=.25;
		glow=col*step(.25,me.z)*live*(.55+.25*step(.5,fract(t*.5)))*(1.-.35*dirt)*.8;
	}else if(part==5){col=vec3(.42,.40,.36)*(.5+.5*dirt);rough=.35;}
	else{
		// the coin door
		col=vec3(.045);
		rough=.45;
		vec2 q=abs(u-vec2(.5,.45));
		float plate=step(q.x,.26)*step(q.y,.30);
		col=mix(col,vec3(.10,.10,.105),plate);
		for(int s=-1;s<=1;s+=2){
			vec2 w=abs(u-vec2(.5+.12*float(s),.52));
			float slot=step(w.x,.055)*step(w.y,.075);
			col=mix(col,vec3(.02),slot);
			glow+=vec3(.9,.16,.06)*slot*step(.25,me.z)*live*.55;
		}
	}
	col*=.62+.55*dirt;
	float dust=smoothstep(.45,.9,NORMAL.y)*0.;
	ALBEDO=col+dust;
	ROUGHNESS=clamp(rough+.25*dirt-.08,.06,1.);
	EMISSION=glow;
}
