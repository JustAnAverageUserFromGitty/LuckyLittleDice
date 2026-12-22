shader_type spatial;
// The carpet every arcade had: planets, squiggles and stars that glowed once. And the walls, the ceiling: kind 1, 2.
uniform int kind=0;
varying vec3 w;
varying vec3 n;
float h1(vec2 p){p=fract(p*vec2(123.34,456.21));p+=dot(p,p+45.32);return fract(p.x*p.y);}
float n2(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(h1(i),h1(i+vec2(1,0)),f.x),mix(h1(i+vec2(0,1)),h1(i+vec2(1,1)),f.x),f.y);}
void vertex(){w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;n=NORMAL;}
vec3 tone(float k){vec3 a[4]={vec3(.42,.08,.24),vec3(.05,.33,.36),vec3(.48,.36,.06),vec3(.26,.12,.42)};return a[int(mod(k,4.))];}
void fragment(){
	vec2 p=w.xz;
	vec3 col;
	float rough=.95;
	float stain=n2(p*.7)*.6+n2(p*3.1)*.4;
	if(kind==0){
		col=vec3(.030,.030,.062);
		for(int k=0;k<2;k++){
			vec2 g=p*(1.15+.6*float(k))+float(k)*7.3;
			vec2 c=floor(g),f=fract(g)-.5;
			float s=h1(c+float(k)*3.);
			float a=s*6.283;
			f=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)))*f;
			vec3 q=tone(s*19.);
			float what=fract(s*7.);
			float m;
			if(what<.33)m=smoothstep(.035,.02,abs(f.y-.09*sin(f.x*16.)))*step(abs(f.x),.36);
			else if(what<.60){m=smoothstep(.15,.135,length(f));m=max(m*.8,smoothstep(.02,.01,abs(length(f*vec2(.55,1.7))-.16)));}
			else if(what<.82)m=step(abs(f.x)+abs(f.y)*.45,.10)+step(abs(f.y)+abs(f.x)*.45,.10);
			else m=smoothstep(.02,.008,abs(max(abs(f.x)*1.7+f.y,-f.y*1.3)-.15));
			col=mix(col,q,clamp(m,0.,1.)*.85);
		}
		float path=smoothstep(.35,.75,n2(p*vec2(.45,.32)+3.));
		col=mix(col,vec3(dot(col,vec3(.4)))+vec3(.012,.010,.007),.35+.45*path);
		col*=.55+.75*n2(p*150.)*(.7+.3*n2(p*61.));
		col=mix(col,vec3(.020,.015,.011),smoothstep(.60,.78,stain)*.75);
	}else if(kind==2){
		vec2 g=p/vec2(.6,.6);
		vec2 f=abs(fract(g)-.5);
		float rail=smoothstep(.470,.482,max(f.x,f.y));
		float k=h1(floor(g));
		col=mix(vec3(.17,.165,.15),vec3(.09),rail);
		col*=1.-.35*smoothstep(.55,.45,n2(p*46.));
		col=mix(col,vec3(.13,.085,.045),smoothstep(.55,.80,n2(p*1.3+4.)));
		if(k>.93&&rail<.5){col=vec3(.004);}
		rough=.9;
	}else{
		vec2 q=vec2(abs(n.x)>.5?w.z:w.x,w.y);
		// velvet up to the shoulder, then paint with a stripe that used to be lit
		col=q.y<1.05?vec3(.115,.036,.045)*(.75+.5*n2(q*vec2(60.,7.))):vec3(.105,.095,.135);
		float ply=smoothstep(.012,.0,abs(fract(q.x/1.22)-.5)*1.22-.0)*step(q.y,1.05);
		col*=1.-.6*ply;
		for(int k=0;k<3;k++){
			float y=1.55+.16*float(k)+.12*sin(q.x*.9+float(k)*.5);
			col=mix(col,tone(float(k))*.8,smoothstep(.055,.048,abs(q.y-y)));
		}
		float run_=smoothstep(.60,.80,n2(vec2(q.x*3.4,q.y*.45)));
		col=mix(col,col*.35+vec3(.018,.012,.007),run_*.8);
		col*=.7+.5*n2(q*5.);
		rough=q.y<1.05?.98:.7;
	}
	ALBEDO=col;
	ROUGHNESS=rough;
	SPECULAR=.3;
}
