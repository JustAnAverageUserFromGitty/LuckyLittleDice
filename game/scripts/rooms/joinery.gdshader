shader_type spatial;
render_mode diffuse_burley,specular_schlick_ggx;
// Wood, paint and wallpaper for furniture from tools/build_dressing.py. UV is metres along and across the
// grain. COLOR.r marks edges that hands and shoes wear, g is one random number per board, b dirt near the floor.
uniform vec3 tone : source_color = vec3(.23,.11,.06);
uniform vec3 under : source_color = vec3(.42,.27,.16);   // what shows where the finish has gone
uniform float grain = 1.;      // how much the wood shows
uniform float gloss = .5;
uniform float wear = .5;
uniform float paper = 0.;      // 1: striped wallpaper instead of wood
uniform float plank = .12;     // how different one board is from the next
float h1(vec2 p){vec3 q=fract(vec3(p.xyx)*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
float n2(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(h1(i),h1(i+vec2(1,0)),f.x),mix(h1(i+vec2(0,1)),h1(i+vec2(1,1)),f.x),f.y);}
float fb(vec2 p){return .5*n2(p)+.26*n2(p*2.07+7.)+.15*n2(p*4.3+3.)+.09*n2(p*8.9);}
varying vec3 local;
void vertex(){local=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
	vec2 p=UV;
	float far=length(VERTEX);
	float close=1.-smoothstep(1.2,4.,far);
	vec3 c;float rough;float bump=0.;
	if(paper>.5){
		float stripe=smoothstep(.44,.46,abs(fract(p.y/.108)-.5))+.55*smoothstep(.035,.02,abs(abs(fract(p.y/.108)-.5)-.30));
		vec2 m=vec2(fract(p.x/.13)-.5,fract(p.y/.108)-.5);
		float leaf=smoothstep(.16,.13,length(m*vec2(1.,1.9)+vec2(.04*sin(m.y*30.),0.)))*(.6+.4*smoothstep(.02,.05,abs(m.y)));
		float age=fb(local.xy*1.3+local.zz*1.1);
		c=mix(tone,under,clamp(stripe*.62+leaf*.50,0.,1.)*(.72+.28*n2(p*90.)));
		c*=.80+.38*age;
		// Sixty years of hands, steam and one leak in the corner.
		float stain=smoothstep(.60,.74,fb(local.xy*.8+vec2(local.z*.9,3.)))*smoothstep(1.2,2.6,local.y);
		c=mix(c,c*vec3(.80,.68,.47),stain*.6);
		float seam=smoothstep(.0012,.0,abs(mod(p.y+.02,.53)-.265));
		c*=1.-.45*seam*close;
		rough=.86;bump=(.0005*fb(p*260.)-.0004*seam)*close;
	}else{
		float warp=fb(vec2(p.x*1.1,p.y*5.)+COLOR.g*31.);
		float ring=sin((p.y*85.+warp*13.+COLOR.g*40.)*1.0);
		float pores=n2(vec2(p.x*26.,p.y*900.))*n2(vec2(p.x*7.,p.y*210.));
		float g=.5+.5*ring;
		vec3 wood=under*(.62+.40*g)*(1.-.45*smoothstep(.42,.7,pores)*close);
		vec3 coat=mix(tone,tone*(.50+.62*g)*(1.-.35*smoothstep(.42,.7,pores)*close),grain);
		coat*=1.+(COLOR.g-.5)*plank*2.;
		// Finish goes first on edges, then in patches where it is touched or kicked.
		float patchy=fb(local.xz*9.+local.y*7.);
		float gone=smoothstep(.42,.62,COLOR.r*(.34+.5*patchy+.25*n2(p*55.))*wear*1.65);
		gone=max(gone,smoothstep(.70,.78,patchy+.16*COLOR.b)*wear*.55);
		c=mix(coat,wood,gone);
		// Paint chips where it is knocked, and only there. It does not wear through in the middle of a door.
		float painted=1.-smoothstep(.05,.10,grain);
		gone=mix(gone,smoothstep(.66,.72,COLOR.r*(.55+.75*n2(p*38.))*(.6+wear)),painted);
		c=mix(c,mix(coat,wood,gone)*(1.-.10*smoothstep(.45,.75,fb(local.xy*3.+local.zz*2.))*vec3(.6,.8,1.4)),painted);
		float scratch=smoothstep(.985,.999,n2(vec2(p.x*3.+p.y*31.,p.y*140.-p.x*9.)))*close;
		c=mix(c,c*1.5+.01,scratch*wear*.5);
		c*=1.-.42*COLOR.b*smoothstep(.3,.75,fb(local.xz*6.+local.y*3.));
		rough=mix(1.-gloss,.82,gone);
		rough+=.16*(fb(local.xz*13.+local.y*11.)-.45)+.10*scratch;
		bump=(.00010*g*grain-.00018*smoothstep(.42,.7,pores)*grain-.00022*gone+(.00010+.00022*painted)*n2(p*vec2(30.,240.)))*close;
	}
	// Height to normal without tangents.
	vec3 dx=dFdx(VERTEX),dy=dFdy(VERTEX);
	vec3 r1=cross(dy,NORMAL),r2=cross(NORMAL,dx);
	float det=dot(dx,r1);
	vec3 slope=sign(det)*(dFdx(bump)*r1+dFdy(bump)*r2);
	NORMAL=normalize(max(abs(det),1e-9)*NORMAL-slope*.8);
	ALBEDO=c;
	ROUGHNESS=clamp(rough,.16,1.);
	SPECULAR=.5;
}
