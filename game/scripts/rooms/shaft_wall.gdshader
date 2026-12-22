shader_type spatial;
render_mode world_vertex_coords,diffuse_burley;
// The shaft's lining and its ironwork. Concrete at the top, then blockwork, then rock: the further down, the older.
// Hundreds of lamps light it without one real light. `pull` is how far the drop has stretched, 0 is the truth.
uniform float pull = 0.;
uniform float lit_from = -9999.;   // and below this one
uniform float lit_to = -2.;        // lamps above this height are off
uniform int kind = 0;              // 0 lining, 1 iron, 2 an opening, 3 rusted sheet, 4 a cold tube
const float R=24.;
varying vec3 real;
float deep(float y){float d=max(0.,-y-2.5);return y-pull*1.15*d*d/(d+7.);}
// What is left of any light at this depth: all of it at the platform, none at all by about 90 m. Same in shaft_wall, shaft_glow and shaft.gd.
float reach(float y){return exp(min(0.,y+3.)/34.)*(1.-smoothstep(38.,92.,-y));}
float h1(vec2 p){vec3 q=fract(vec3(p.xyx)*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
float n2(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(h1(i),h1(i+vec2(1,0)),f.x),mix(h1(i+vec2(0,1)),h1(i+vec2(1,1)),f.x),f.y);}
float fb(vec2 p){return .5*n2(p)+.26*n2(p*2.07+7.)+.15*n2(p*4.3+3.)+.09*n2(p*8.9);}
void vertex(){real=VERTEX;VERTEX.y=deep(VERTEX.y);}
void fragment(){
	vec2 q=vec2(real.x,real.z+20.8);
	float r=length(q),y=real.y;
	vec2 away=q/r,along=vec2(away.y,-away.x);
	float s=atan(q.x,q.y)*R;
	float far=length(VERTEX),close=1.-smoothstep(8.,40.,far);
	vec3 wn=(INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz;
	vec3 local=vec3(dot(wn.xz,along),wn.y,-dot(wn.xz,away));
	vec3 c;float rough=.88,bump=0.;
	if(kind==2){c=vec3(.002);rough=1.;}
	else if(kind==1){
		float rust=smoothstep(.40,.62,fb(vec2(s*1.7,y*1.1)));
		c=mix(vec3(.13,.145,.14),vec3(.20,.085,.04),rust);rough=mix(.5,.9,rust);
	}else if(kind==3){
		c=mix(vec3(.22,.095,.045),vec3(.30,.25,.20),smoothstep(.42,.66,fb(vec2(s*1.2,y*.7)))*.75)*(.6+.8*fb(vec2(s*.5,y*2.1)));rough=.85;
	}else{
		vec2 p=vec2(s,y);
		float edge=fb(vec2(s*.22,3.))*9.;
		float brick=smoothstep(-70.,-72.,y+edge),rock=smoothstep(-172.,-182.,y+edge*2.);
		// Poured concrete: shutter boards, tie holes, a hundred years of water.
		float cloudy=fb(p*.55);
		vec3 con=mix(vec3(.25,.245,.225),vec3(.46,.44,.39),cloudy);
		float board=smoothstep(.018,.0,abs(fract(y/.60)-.5)*.60)*close;
		vec2 tie=vec2(fract(s/1.58+.5)-.5,fract(y/1.2)-.5)*vec2(1.58,1.2);
		float hole=smoothstep(.045,.03,length(tie))*close;
		con*=(1.-.35*board)*(1.-.75*hole);bump=(-.012*board-.03*hole+.010*fb(p*9.))*close;
		// Blockwork, hand cut.
		float row=floor(y/.52);vec2 b=vec2(fract(s/1.15+.5*mod(row,2.)+.1*h1(vec2(row,4.))),fract(y/.52));
		float joint=1.-smoothstep(.0,.05,min(min(b.x,1.-b.x)*1.15,min(b.y,1.-b.y)*.52));
		vec3 blk=mix(vec3(.17,.13,.10),vec3(.34,.27,.205),h1(vec2(floor(s/1.15+.5*mod(row,2.)),row)))*(.75+.5*fb(p*3.1))*(1.-.6*joint);
		c=mix(con,blk,brick);bump=mix(bump,(-.05*joint+.03*fb(p*4.))*close,brick);
		float seam=fb(vec2(s*.30+y*.12,y*.8));
		vec3 stone=mix(vec3(.085,.09,.095),vec3(.23,.205,.18),smoothstep(.3,.7,seam))*(.6+.8*fb(p*1.7));
		c=mix(c,stone,rock);bump=mix(bump,(.22*fb(p*1.3)+.07*fb(p*5.))*close,rock);
		float wet=smoothstep(.50,.70,fb(vec2(s*.62+.35*fb(vec2(s*.4,y*.3)),y*.06+floor(s/6.3))));
		c*=1.-.30*wet;rough=mix(rough,.30,wet*.85);
		c=mix(c,vec3(.10,.125,.06)*(.6+.8*cloudy),.5*smoothstep(.56,.70,fb(p*.8+vec2(0.,40.)))*smoothstep(.3,.8,wet+.35));
		float lime=smoothstep(.66,.76,fb(vec2(s*2.3,y*.10+9.)))*(1.-rock);c=mix(c,vec3(.50,.48,.42),lime*.45);
	}
	vec3 dx=dFdx(VERTEX),dy=dFdy(VERTEX),r1=cross(dy,NORMAL),r2=cross(NORMAL,dx);
	float det=dot(dx,r1);
	NORMAL=normalize(max(abs(det),1e-9)*NORMAL-sign(det)*(dFdx(bump)*r1+dFdy(bump)*r2)*.8);
	// The lamps: every 16 m down, six round, staggered, and some have died. shaft.gd hangs them in the same places.
	float light=0.;float j0=floor((y-6.)/16.);
	for(int k=0;k<2;k++){
		float j=j0+float(k),ly=6.+16.*j,shift=mod(j,2.)*12.566;
		float col=floor((s-shift)/25.133+.5);
		float ds=col*25.133+shift-s;
		if(mod(j*7.+mod(col,6.)*3.,5.)<.5||mod(j*5.+mod(col,6.)*7.,3.)<.5||(j<-2.5&&mod(j*3.+mod(col,6.)*5.,4.)>.5)||ly>lit_to||ly<lit_from)continue;
		vec3 L=vec3(ds,ly-y,.46-(R-r));
		float d2=dot(L,L);
		light+=max(0.,dot(L/sqrt(d2),local)*.8+.2)/(.5+d2*.13)*mix(.18,1.,smoothstep(-1.2,1.,L.y));
	}
	// No daylight and no work lamp gets far down here. What a lamp doesn't reach is black.
	ALBEDO=c*exp(min(0.,y+2.)/13.);ROUGHNESS=rough;SPECULAR=.4;METALLIC=kind==1?.3:0.;
	EMISSION=c*vec3(1.,.60,.29)*light*4.2*reach(y)+(kind==4&&y>=lit_from?vec3(1.5,2.1,2.)*reach(y):vec3(0.));
}
