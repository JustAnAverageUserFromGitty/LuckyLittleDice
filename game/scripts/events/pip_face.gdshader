shader_type canvas_item;
// Pip as one continuous face. `real` is the skin, `eyes` is the eyes, and they move separately: a drawn Pip can
// have real eyes. A drawn eye becomes real in one piece: its resolution doubles, an iris shows inside the black,
// and then the black draws back to the iris and leaves the white. Nothing is ever swapped for another picture.
// only_eyes: draw just the eyes, over the game's own untouched sprite.
uniform vec2 at=vec2(46.,48.);
uniform vec2 origin=vec2(0.);      // where the sprite's pixel grid starts
uniform float r=31.;
uniform float cell=2.;             // size of one of Pip's pixels
uniform float tilt=0.;
uniform float real : hint_range(0,1)=0.;
uniform float eyes : hint_range(0,1)=0.;
uniform bool only_eyes=false;
uniform float big=1.;              // real eyes are a little larger on a small Pip
uniform vec2 gaze_l=vec2(0.);
uniform vec2 gaze_r=vec2(0.);
uniform float lid_l=1.;            // 0 shut, 1 open, 1.2 too wide
uniform float lid_r=1.;
uniform float squint=0.;           // the lower lid pushed up by a smile
uniform float brow=0.;             // -1 down and in, 1 up in the middle
uniform float pupil=.5;
uniform float smile=.5;
uniform float stretch=0.;
uniform float jaw=0.;
uniform float tired=0.;
uniform float tear=0.;
uniform float flush=1.;
uniform float lamp=1.;
uniform vec2 canvas=vec2(640.,360.);
// Each side by itself, for the Pip on the table (pip_alive.gd). All 0: exactly the face the sequences use.
uniform float brow_side=0.;
uniform vec2 lift=vec2(0.);
uniform float squint_side=0.;
uniform float under=0.;            // the lower lid comes up instead
uniform float smile_side=0.;
uniform float cat=0.;              // the mouth Pip was drawn with, in flesh
uniform float kin=0.;              // Pip's drawn marks, in flesh: the two cheek patches, the shine, the dark outline
uniform vec2 turn=vec2(0.);
uniform vec2 slip_l=vec2(0.);
uniform vec2 slip_r=vec2(0.);
uniform bool over_sprite=false;
uniform float live=1.;
varying vec4 tint;
void vertex(){tint=COLOR;}
float bw(float x){return brow+sign(x)*brow_side;}
float lf(float x){return x<0.?lift.x:lift.y;}
float h1(vec2 p){vec3 q=fract(vec3(p.xyx)*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
float n2(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(h1(i),h1(i+vec2(1,0)),f.x),mix(h1(i+vec2(0,1)),h1(i+vec2(1,1)),f.x),f.y);}
float fb(vec2 p){return .53*n2(p)+.27*n2(p*2.1+5.)+.2*n2(p*4.3+9.);}
float gauss(vec2 p,vec2 s){p/=s;return exp(-dot(p,p));}
// One soft dimple per loose cell, never in rows.
float pores(vec2 p){
	vec2 i=floor(p),f=fract(p);float v=0.;
	for(int y=-1;y<2;y++)for(int x=-1;x<2;x++){vec2 g=vec2(float(x),float(y));vec2 o=vec2(h1(i+g),h1(i+g+31.7));
		float l=length(g+o-f);v=max(v,(1.-smoothstep(.06,.34,l))*(.35+.65*h1(i+g+9.1)));}
	return v;
}
const vec2 EYE=vec2(.35,.04);
const vec3 INK=vec3(.227,.141,.251);
float mouth_w(){return .19+.045*cat+.17*stretch+.035*max(smile,0.);}
float mouth_y(float x){float u=x/mouth_w(),s=smile+smile_side*u;return -.36-.02*s+.10*s*u*u-.012*exp(-u*u*18.)*(1.-cat)+cat*.021*(cos(6.2832*clamp(u,-1.,1.))-.1);}
// The soft things under the skin: brow, sockets, a button of a nose, cheeks a smile pushes up, lips, chin.
float relief(vec2 q){
	vec2 s=vec2(abs(q.x),q.y);
	float z=-.070*gauss(s-EYE-vec2(-.02,0.),vec2(.25,.17));
	z+=.034*gauss(s-EYE-vec2(-.02,.20+.02*bw(q.x)+.05*lf(q.x)),vec2(.26,.09));
	z+=.055*gauss(q-vec2(0.,-.115),vec2(.085,.070))+.020*gauss(q-vec2(0.,.06),vec2(.07,.17));
	z-=.012*gauss(s-vec2(.085,-.145),vec2(.03,.03));
	float up=max(smile,0.)*(.45+.8*stretch);
	z+=(.045+.075*up)*gauss(s-vec2(.50,-.22+.06*up),vec2(.22,.17));
	z-=(.006+.014*tired)*gauss(s-EYE-vec2(-.02,-.15),vec2(.15,.030));
	float line=s.x-(mouth_w()+.075-.42*max(0.,s.y+.36));
	z-=.020*up*smoothstep(.07,0.,abs(line))*smoothstep(-.50,-.36,s.y)*smoothstep(-.10,-.22,s.y);
	z-=.020*gauss(s-vec2(mouth_w()+.035,mouth_y(mouth_w())),vec2(.035,.045));      // the corners tuck in
	z+=.040*gauss(q-vec2(0.,-.69),vec2(.20,.12))-.016*gauss(q-vec2(0.,-.535),vec2(.16,.035));
	float my=q.y-mouth_y(q.x),gap=jaw*.12,u=q.x/mouth_w();
	float w=sqrt(max(0.,1.-u*u));
	w*=1.-.45*cat;
	z+=.026*w*exp(-pow((my-gap-.030)/.034,2.))+.036*w*exp(-pow((my+gap+.040)/.042,2.));
	z-=.008*gauss(q-vec2(0.,-.255),vec2(.022,.05));
	z+=.0012*(fb(q*46.)-.5)-.0007*pores(q*56.)+.006*(fb(q*4.)-.5);
	return z;
}
// One eye. e is measured from its middle, +x to the right. Returns colour and how much of it there is.
vec4 eyeball(vec2 e,float side,vec2 g,float lid,float k,out float rim,out float over){
	float a=smoothstep(.36,1.,k),b=smoothstep(.0,.5,k);
	e-=floor(g*.03*r/cell+.5)*cell/r*(1.-a);        // a drawn eye moves by whole pixels
	e/=mix(1.,big,a);
	float w=mix(.105,.172,a),ex=e.x/w;
	float arch=pow(max(0.,1.-ex*ex),mix(.5,.70,a));
	float open=clamp(lid*(1.-.30*tired),0.,1.35);
	float top=mix(.175*min(open,1.1),.112*(open*1.22-.22)+.010*ex*side,a)*arch;
	float bot=-mix(.175*min(open,1.),.074*(1.-.12*tired-.42*max(0.,squint+side*squint_side)*(1.-.5*ex*ex)),a)*arch;
	bot=mix(bot,top-.004,under);
	top=max(top,bot);
	rim=e.y-top;
	over=step(abs(ex),1.)*arch;
	if(abs(ex)>=1.||e.y>=top||e.y<=bot||top-bot<.012)return vec4(0.);
	vec2 i=e-g*vec2(.075,.042)*a-vec2(0.,.008*a);
	float ir=mix(.30,.084,smoothstep(.34,.84,k)),id=length(i),ang=atan(i.y,i.x);
	vec3 ball=vec3(.90,.87,.84)*(1.-.40*pow(abs(ex),3.));
	ball=mix(ball,vec3(.84,.50,.48),.60*smoothstep(.74,1.,abs(ex)));
	ball=mix(ball,vec3(.86,.46,.46),smoothstep(.80,.93,-ex*side)*.8);                          // the pink inner corner
	float vv=abs(fb(vec2(ang*5.,id*26.)+side*7.)-.5);
	ball=mix(ball,vec3(.76,.26,.26),(.20+.45*tired)*smoothstep(.020,.0,vv)*smoothstep(ir*.95,ir*1.7,id));
	float pr=mix(.034,.084*mix(.24,.72,pupil),a);
	float fib=.5+.5*n2(vec2(ang*26.,id*60.));
	float ring=smoothstep(.10,.03,id);
	vec3 iris=mix(INK*.75,mix(vec3(.11,.06,.085),vec3(.44,.25,.26),fib*mix(ring,smoothstep(ir,pr,id),a)+.22*smoothstep(pr+.018,pr,id)),b);
	iris=mix(iris,iris*.25,smoothstep(ir*.80,ir,id)*a);
	iris=mix(iris,mix(INK*.6,vec3(.008),a),smoothstep(pr+.004,pr-.004,id)*b);
	ball=mix(ball,iris,smoothstep(ir+.005,ir-.004,id));
	ball*=mix(1.,.40+.60*smoothstep(0.,.055,top-e.y),a);                                         // the lid's own shadow
	vec2 l=(i-mix(vec2(-.040,.075),vec2(-.030,.030),a))/mix(vec2(.050,.055),vec2(.019,.023),a);
	float round_=smoothstep(1.,.96,length(l)),pane=step(max(abs(l.x),abs(l.y)),1.)*step(.14,min(abs(l.x),abs(l.y)));
	ball=mix(ball,vec3(1.),mix(round_,pane*.85,step(.6,a)));
	ball+=vec3(1.,.88,.84)*.40*a*smoothstep(.009,.0,e.y-bot)*(.4+.6*n2(e*130.));                // wet along the lower lid
	ball=mix(mix(INK,ball,max(b,round_)),vec3(.50,.23,.24),smoothstep(.010,.0,min(e.y-bot,(1.-abs(ex))*w*.6))*.55*a);
	return vec4(ball,1.);
}
vec2 face(vec2 px){
	vec2 q=(px-at)/r;
	float c=cos(tilt),s=sin(tilt);
	q=vec2(c*q.x+s*q.y,-(-s*q.x+c*q.y));
	q.y/=mix(.97,1.,real);
	return q;
}
void fragment(){
	vec2 p=UV*canvas-origin;
	vec2 q=face((floor(p/cell)+.5)*cell+origin);
	float d=length(q);
	// Flesh isn't a circle: the temples come in, the cheeks don't, the chin is a little flat.
	float edge=1.-real*(.020*smoothstep(.1,.9,q.y)*smoothstep(.2,.7,abs(q.x))+.030*smoothstep(-.72,-.98,q.y)+.012*(n2(q*2.)-.5));
	d/=edge;
	if(d>1.)discard;
	float k=max(eyes,smoothstep(0.,.50,real));
	float ec=max(.5,cell*exp2(-floor(k*3.2)));
	vec2 f=face((floor(p/ec)+.5)*ec+origin);           // the eyes' own, finer grid
	q-=turn*.34*sqrt(max(0.,1.-dot(q,q)));
	f-=turn*.34*sqrt(max(0.,1.-dot(f,f)));
	float side=sign(f.x);
	vec2 near=abs(vec2(abs(q.x),q.y)-EYE);
	if(only_eyes&&(near.x>.27||near.y>.26))discard;
	float z=sqrt(max(0.,1.-d*d));
	vec3 n=vec3(q+turn*.34*z,z);
	vec3 L=normalize(vec3(-.5,.6,.62));
	float lam=dot(n,L);
	vec2 a=vec2(abs(q.x),q.y);
	// ---- drawn
	float band=clamp(floor((lam+.35)*3.2),0.,4.);
	vec3 toon=band<.5?vec3(.78,.404,.549):band<1.5?vec3(.89,.537,.678):band<2.5?vec3(.969,.659,.769):band<3.5?vec3(1.,.776,.855):vec3(1.,.89,.933);
	if(length((q-vec2(-.47,.56))*vec2(1.,1.2))<.10)toon=vec3(1.);
	if(length((a-vec2(.60,-.28))*vec2(.62,1.4))<.085)toon=mix(toon,vec3(.95,.46,.60),.85*flush);
	float my=q.y-mouth_y(q.x),mw=mouth_w(),inx=q.x/mw;
	float gap=jaw*.15*sqrt(max(0.,1.-inx*inx));
	if(abs(inx)<1.&&!only_eyes){
		if(gap>.02&&my<gap*.25&&my>-gap*1.6){toon=vec3(.42,.12,.22);if(my<-gap*.8)toon=vec3(.93,.45,.53);}
		else if(abs(my)<.034)toon=INK;
	}
	if(abs(brow)>.35&&!only_eyes&&abs(a.y-(.34+.10*brow*(.35-a.x)))<.034&&abs(a.x-.35)<.11)toon=mix(INK,toon,smoothstep(.6,.9,real));
	if(d>.917)toon=vec3(.353,.227,.369);
	vec3 col=toon;
	vec2 e=f-vec2(side*EYE.x,EYE.y)-(side<0.?slip_l:slip_r);
	if(real>.004){
		// ---- skin
		float eps=.012;
		float z0=relief(q);
		vec2 g=vec2(relief(q+vec2(eps,0.))-z0,relief(q+vec2(0.,eps))-z0)/eps;
		vec3 nn=normalize(n-vec3(g,0.)*.80);
		float dif=dot(nn,L);
		float mottle=fb(q*5.+3.)-.5;
		vec3 skin=mix(vec3(.97,.71,.775),vec3(.955,.765,.755),.45+.7*mottle);
		skin=mix(skin,vec3(.90,.46,.52),.50*flush*gauss(a-vec2(.54,-.21),vec2(.21,.15))*(.75+.5*n2(q*30.)));
		skin=mix(skin,vec3(.90,.52,.55),.30*gauss(q-vec2(0.,-.12),vec2(.08,.07))+.25*gauss(q-vec2(0.,-.70),vec2(.17,.1)));
		skin*=1.-.045*pores(q*56.);
		skin=mix(skin,vec3(.72,.47,.58),(.30+.45*tired)*gauss(a-EYE-vec2(-.01,-.11),vec2(.18,.065)));
		float vein=abs(fb(q*5.+vec2(sign(q.x)*3.,0.))-.5);
		skin=mix(skin,vec3(.62,.58,.74),.20*smoothstep(.022,.0,vein)*gauss(a-vec2(.66,.42),vec2(.26,.28)));
		// Light goes a little way into skin, so the shadow's edge is warm and nothing is black.
		float wrap=clamp((dif+.55)/1.55,0.,1.);
		vec3 lit=mix(vec3(.40,.21,.27),vec3(1.04,1.,.98),vec3(pow(wrap,.95),pow(wrap,1.35),pow(wrap,1.30)));
		float lid_shade=gauss(a-EYE-vec2(0.,.12),vec2(.21,.045));
		lit*=1.-.16*lid_shade-.14*gauss(a-vec2(.0,-.205),vec2(.07,.022))-.12*gauss(q-vec2(0.,-.53),vec2(.15,.03));
		vec3 sk=skin*lit;
		vec3 H=normalize(L+vec3(0.,0.,1.));
		sk+=vec3(1.,.95,.92)*pow(max(0.,dot(nn,H)),11.)*(.050+.035*n2(q*55.));
		sk+=vec3(1.,.82,.80)*pow(1.-z,2.5)*.16*wrap*(.6+.8*n2(q*vec2(170.,40.)));              // down, along the cheek
		if(kin>0.){
			float patch_=smoothstep(1.06,.80,length((a-vec2(.60,-.26))/vec2(.155,.066))+.30*(n2(q*34.)-.5));
			float broken=.55+.45*smoothstep(.10,.0,abs(fb(q*17.)-.5));
			sk=mix(sk,vec3(.80,.27,.36)*lit,kin*patch_*.62*broken);
			float shine=length((q-vec2(-.45,.55))/vec2(.17,.125))+.22*(n2(q*13.)-.5);
			sk=mix(sk,sk*vec3(1.05,1.10,1.13)+vec3(.035,.02,.035),kin);                  // the pink everybody knows
			sk+=kin*vec3(.16,.15,.15)*smoothstep(1.1,.35,shine)*(.6+.8*n2(q*70.));
		}
		// ---- mouth
		float u2=max(0.,1.-inx*inx);
		float rg=jaw*.12*pow(u2,.55);
		if(abs(inx)<1.08){
			float lip=(pow(u2,.6)*.066+.004)*(1.-.48*cat);
			float bow=1.-.28*exp(-inx*inx*26.);
			float lm=max(smoothstep(lip*bow*1.15,lip*.30,my-rg)*step(0.,my-rg),smoothstep(lip*1.35,lip*.40,-my-rg)*step(0.,-my-rg));
			vec3 lipc=mix(vec3(.80,.40,.46),vec3(.90,.54,.57),n2(vec2(q.x*110.,q.y*14.)));
			float wet=pow(max(0.,dot(nn,H)),30.);
			sk=mix(sk,lipc*lit+wet*.22,lm*mix(.62,.42,cat));
			if(abs(my)<rg){
				float depth=1.-smoothstep(0.,.05,rg-abs(my));
				vec3 in_=mix(vec3(.16,.045,.06),vec3(.42,.16,.18),depth);
				// Small teeth. One is still growing in.
				float tx=q.x/.052+.5,idx=floor(tx),fx=abs(fract(tx)-.5);
				float tl=.050-.006*abs(idx)-(idx==1.?.022:0.);
				float ty=rg-my-.010;
				float tooth=smoothstep(.50,.42,fx)*smoothstep(tl,tl-.014,ty+.030*smoothstep(.25,.5,fx))*step(0.,ty)*step(abs(idx),4.);
				in_=mix(in_,vec3(.95,.91,.85)*(.62+.38*smoothstep(0.,.03,ty))*(.84+.18*(1.-fx*2.)),tooth);
				in_=mix(in_,vec3(.78,.38,.42)*(.85+.3*n2(q*90.)),smoothstep(-rg*.15,-rg*.75,my)*.9);
				sk=in_*(.5+.55*wrap);
			}
			sk*=1.-.50*exp(-pow((abs(my)-rg)/mix(.007,.010,jaw),2.))*smoothstep(1.06,.80,abs(inx));
		}
		// ---- a few pale hairs of a brow
		float by=a.y-(.315+.03*bw(q.x)+.055*lf(q.x)+.11*bw(q.x)*(.35-a.x)-.9*(a.x-.33)*(a.x-.33));
		float bh=step(.46,n2(vec2((q.x+by*1.6*sign(q.x))*mix(120.,330.,smoothstep(.0015,.0004,fwidth(q.x))),2.+q.y*9.)));
		sk=mix(sk,vec3(.50,.27,.30)*lit,mix(.42,.85,kin)*max(bh,kin*.45)*smoothstep(mix(.026,.036,kin),.006,abs(by))*smoothstep(.20,.09,abs(a.x-.35)));
		// ---- one tear, from one eye only
		float ty2=EYE.y-.07-q.y,tx2=q.x+EYE.x-.03*sin(ty2*9.)-.04*ty2;
		float run=step(0.,ty2)*step(ty2,tear*.8);
		float ww=.011+.026*kin+.011*smoothstep(tear*.8-.07,tear*.8,ty2);
		sk+=run*smoothstep(ww,ww*.3,abs(tx2))*vec3(.16+.14*kin)*(.4+1.8*smoothstep(.004,.0,abs(tx2+.004)));
		sk*=mix(1.,.80,smoothstep(.93,1.,d));
		sk=mix(sk,vec3(.30,.15,.24),kin*smoothstep(.935,.965,d)*.9);
		col=mix(toon,sk,smoothstep(0.,1.,real));
	}
	// ---- eyes, over whichever face it is
	float rim,over;
	vec4 ball=eyeball(e,side,side<0.?gaze_l:gaze_r,side<0.?lid_l:lid_r,k,rim,over);
	float s1=smoothstep(.36,1.,k);
	if(only_eyes&&k<.3125){
		// Until the first change these are the sprite's own eyes, pixel for pixel (art.gd), with an iris just starting.
		vec2 c=floor(p/cell)-vec2(side<0.?10.:21.,14.);
		float l=side<0.?lid_l:lid_r;
		bool set=c.x>=0.&&c.x<3.&&c.y>=0.&&c.y<6.&&((c.y>0.&&c.y<5.)||c.x==1.);
		ball=vec4(mix(vec3(0.1686,0.1137,0.1804),vec3(.33,.19,.23),(c.y>2.&&c.y<5.)?k*1.4:0.),set?1.:0.);
		if(c==vec2(0.,1.)||c==vec2(1.,1.)||c==vec2(0.,2.))ball.rgb=vec3(1.);
		if(c==vec2(2.,4.))ball.rgb=vec3(.5569,.4784,.6588);
		if(l<.75)ball.a*=step(abs(c.y-3.),l*3.2);
		if(l<.25)ball=vec4(INK,(c.y==4.&&c.x>=0.&&c.x<3.)||(c.y==3.&&(c.x==-1.||c.x==3.))?1.:0.);
		over=0.;
	}
	if(only_eyes||over>0.){
		float lid=side<0.?lid_l:lid_r;
		float fold=abs(rim-.026-.026*over*lid);
		col*=1.-.26*s1*exp(-fold*fold*9000.)*smoothstep(.0,.5,over);
		col=mix(col,col*vec3(.93,.80,.86),s1*.5*smoothstep(.06,.0,abs(rim-.03))*over);
	}
	col=mix(col,ball.rgb,ball.a);
	// Lash line; when shut it is all there is of the eye.
	vec3 dark=mix(INK,vec3(.20,.10,.13),s1);
	float shut=step(side<0.?lid_l:lid_r,.2);
	col=mix(col,dark,step(abs(rim),mix(mix(.0,.034,shut),.0015+.0065*over,s1))*step(.10,over)*.92);
	float hx=(e.x-side*.02)/(1.+max(rim,0.)*5.)*88.,hi=floor(hx);
	float hl=(.016+.018*h1(vec2(hi,5.)))*(.45+.75*smoothstep(-.1,.16,e.x*side))*min(1.,over*1.8);
	float hw=.24*(1.-clamp(rim/hl,0.,1.))+.03;
	col=mix(col,dark,step(0.,rim)*step(rim,hl)*smoothstep(hw+.10,hw,abs(fract(hx)-.5+.22*(h1(vec2(hi,8.))-.5)))*step(.05,over)*.75*s1);
	col*=lamp;
	// Fewer colours while the pixels are big.
	if(real>.004&&ball.a<.5){float steps=mix(20.,72.,smoothstep(2.,.5,cell));float di=(h1(q*97.)-.5)*.6;col=floor(col*steps+.5+di)/steps;}
	COLOR=over_sprite?mix(texture(TEXTURE,UV),vec4(col,1.),live)*tint:vec4(col,1.);
}
