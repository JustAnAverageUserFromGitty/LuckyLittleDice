shader_type canvas_item;
// The painted Pip of the later story, moving. `base` is the portrait the game already uses (its own skin, eyes, patches
// and wounds); nothing is redrawn except what moves: eyes turn, lids come down, brows and mouth work. Same pixels, same palette.
uniform sampler2D base : filter_nearest;
uniform float live : hint_range(0,1)=1.;   // 0: the game's own still picture
uniform float res=56.;                     // pixels across
uniform vec2 eye_l=vec2(.34,.42);
uniform vec2 eye_r=vec2(.66,.42);
uniform vec2 half_l=vec2(.10,.08);         // half the size of what a lid has to cover
uniform vec2 half_r=vec2(.10,.08);
uniform float has_l=1.;                    // 0: there is no eye there now
uniform float has_r=1.;
uniform float has_mouth=1.;
uniform vec2 mouth_at=vec2(.5,.685);
uniform float grin=0.;                      // how much of the teeth shows
uniform vec3 skin=vec3(.9,.7,.74);
uniform vec2 gaze_l=vec2(0.);
uniform vec2 gaze_r=vec2(0.);
uniform float lid_l=1.;
uniform float lid_r=1.;
uniform float squint=0.;
uniform float squint_side=0.;
uniform float under=0.;                    // the lower lid comes up instead
uniform float brow=0.;                     // + inner ends up, - inner ends down
uniform float brow_side=0.;
uniform vec2 lift=vec2(0.);                // each brow up or down by itself
uniform float smile=0.;
uniform float smile_side=0.;
uniform float stretch=0.;
uniform float jaw=0.;
uniform float cat=0.;
uniform float tear=0.;
uniform vec2 turn=vec2(0.);
uniform vec2 slip_l=vec2(0.);
uniform vec2 slip_r=vec2(0.);
#include "res://scripts/pip_pose.gdshaderinc"
varying vec4 tint;
void vertex(){tint=COLOR;VERTEX=posed(VERTEX);}
float h1(vec2 p){vec3 q=fract(vec3(p.xyx)*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
float gauss(vec2 p,vec2 s){p/=s;return exp(-dot(p,p));}
vec4 tex(vec2 p){return textureLod(base,clamp(p,vec2(.01),vec2(.99)),0.);}
// Skin that isn't anywhere in the picture: the colour beside the eye, lit the way the head is.
vec3 flesh(vec2 p){return skin*(1.10-.42*clamp((p.x-.30)*.75+(p.y-.22),0.,1.))*(.97+.06*h1(floor(p*res)));}
void eye(inout vec3 col,vec2 s,vec2 c,vec2 hs,vec2 g,vec2 slip,float lid,float sq){
	float px=1./res;
	vec2 e=(s-c-slip)/hs,o=(s-c)/hs;
	if(length(slip)>.003&&length(o)<1.22)col=flesh(s);
	float l=length(e);
	if(l>1.3)return;
	// The middle of the eye travels, its rim stays in the socket.
	float wide=max(0.,lid-1.);
	vec2 from=s-slip-vec2(g.x*.030,-g.y*.020)*smoothstep(1.05,.30,l);
	from=c+(from-c)/vec2(1.+wide*.25,1.+wide*.8);
	if(l<1.12)col=tex(from).rgb;
	float arch=sqrt(max(0.,1.-e.x*e.x*.82));
	float L=clamp(lid,0.,1.);
	float top=mix(.34,-1.30,L)*arch;
	float bot=mix(1.30,.42,clamp(sq,0.,1.))*arch;
	bot=mix(bot,-.30*arch,under);
	if(l<1.22&&e.y<top){
		col=flesh(s)*(1.-.13*smoothstep(.55,.0,top-e.y));
		if(abs(top-e.y-.62)<px/hs.y*.55&&L>.15&&L<.8)col*=.88;            // the fold the lid leaves behind it
	}
	if(l<1.22&&e.y>bot)col=flesh(s)*(1.02-.10*smoothstep(.4,0.,e.y-bot));
	float moved=max(1.-L,max(under,step(.35,sq)*.6));
	if(abs(e.x)<.98&&moved>.08){
		if(abs(e.y-top)<px/hs.y*.62)col=mix(col,vec3(.16,.07,.11),.92*smoothstep(.14,.52,1.-L));
		if(abs(e.y-bot)<px/hs.y*.60&&(sq>.3||under>.1))col=mix(col,vec3(.30,.12,.17),.55);
	}
}
void brow_at(inout vec3 col,vec2 s,vec2 c,float side,float b,float up){
	float px=1./res,x=(s.x-c.x)/.088;
	if(abs(x)>1.)return;
	float inner=-x*side;                                            // +1 at the nose
	float y=c.y-.128-.034*up-.030*b*inner-.010*(1.-x*x);
	float a=smoothstep(.12,.55,max(abs(b),abs(up)));
	float thick=px*(.62+.50*smoothstep(-1.,.4,inner));
	if(abs(s.y-y)<thick)col=mix(col,skin*vec3(.40,.27,.32),a*(.86-.25*abs(x)));
	else if(s.y>y&&s.y<y+px*2.6)col*=1.-.10*a;
}
void fragment(){
	vec2 p=(floor(UV*res)+.5)/res;
	vec4 still=texture(TEXTURE,UV);
	vec4 b0=tex(p);
	vec2 d=p-.5;
	float z=sqrt(max(0.,1.-4.1*dot(d,d)));
	vec2 s=p-vec2(turn.x,-turn.y)*.135*z;                             // the face goes round the head, the head stays where it is
	// Flesh follows: brows pull the forehead, a smile pushes the cheeks up.
	vec2 w=s;
	w.y+=.020*(brow*.6+lift.x)*gauss(s-eye_l+vec2(0.,.14),vec2(.12,.06))+.020*(brow*.6+lift.y)*gauss(s-eye_r+vec2(0.,.14),vec2(.12,.06));
	w.y+=.024*max(0.,smile-smile_side)*gauss(s-vec2(.27,.62),vec2(.10,.09))+.024*max(0.,smile+smile_side)*gauss(s-vec2(.73,.62),vec2(.10,.09));
	vec4 there=tex(w);
	vec3 col=there.a>.5?there.rgb:b0.rgb;                             // never the nothing beside the picture
	float px=1./res;
	// ---- mouth. The painted one is covered with the skin of the chin.
	if(has_mouth>.5){
		vec2 mc=mouth_at;
		float er=smoothstep(1.,.62,length((s-mc)/vec2(.175,.070)));
		if(er>.01){vec3 chin=tex(vec2(mix(.5,s.x,.8),.815+.35*(s.y-mc.y))).rgb;col=mix(col,chin*1.03,er);}
		float mw=.082+.050*stretch+.022*max(smile,0.),u=(s.x-mc.x)/mw;
		if(abs(u)<1.05){
			float sm=clamp(smile+smile_side*u,-1.6,2.2);
			float y0=mc.y+sm*(.016-.040*u*u)-cat*.015*cos(6.2832*clamp(u,-1.,1.))*(1.-.3*abs(u));
			float gap=jaw*.070*sqrt(max(0.,1.-u*u)),dy=s.y-y0-gap*.35;
			if(gap>px*.5&&abs(dy)<gap){
				vec3 in_=vec3(.17,.05,.08);
				if(dy<-gap+px*(1.3+2.2*grin)&&gap>px*1.2&&stretch>-.3)in_=mix(vec3(.90,.84,.78),vec3(.55,.40,.40),step(.80,fract(s.x*res*.34+.1)));
				else if(dy>gap*.30)in_=vec3(.62,.25,.32);
				col=in_;
			}else{
				float away=abs(dy)-gap;
				if(away<px*.62&&abs(u)<1.)col=mix(col,vec3(.34,.12,.18),.88);
				else if(away<px*1.9&&abs(u)<.86)col=mix(col,vec3(.78,.38,.46),.42);
			}
		}
	}
	if(has_l>.5)eye(col,s,eye_l,half_l,gaze_l,slip_l,lid_l,squint-squint_side);
	if(has_r>.5)eye(col,s,eye_r,half_r,gaze_r,slip_r,lid_r,squint+squint_side);
	if(has_l>.5)brow_at(col,s,eye_l+slip_l*.4,-1.,brow-brow_side,lift.x);
	if(has_r>.5)brow_at(col,s,eye_r+slip_r*.4,1.,brow+brow_side,lift.y);
	if(tear>.01&&has_l>.5){
		float ty=s.y-eye_l.y-half_l.y*.8,tx=s.x-eye_l.x+.012+.10*ty;
		if(ty>0.&&ty<tear*.42&&abs(tx)<px*.6)col=mix(col,vec3(.80,.90,.97),.62);
		if(abs(ty-tear*.42)<px&&abs(tx)<px*1.1)col=mix(col,vec3(.90,.97,1.),.80);
	}
	// Open flesh (pip_wound.gd marks it): as fine as it was painted, wet, with a pulse in it, and now and then a bundle that twitches.
	vec2 fine=w+(floor(UV*136.)+.5)/136.-p;
	vec4 raw=tex(fine);
	if(raw.a>.95&&raw.a<.99){
		float jerk=step(.86,h1(vec2(floor(TIME*1.3),7.)))*exp(-fract(TIME*1.3)*7.)*sin(TIME*46.);
		vec4 moved=tex(fine+vec2(.0045,-.003)*jerk*sin(fine.y*70.+fine.x*31.));
		if(moved.a<.99)raw=moved;
		float beat=pow(max(0.,sin(TIME*5.2)),6.)+.6*pow(max(0.,sin(TIME*5.2-.9)),8.);
		vec3 f=raw.rgb*(1.+.10*beat*vec3(1.,.5,.5));
		float shine=h1(floor(fine*136.))*.5+.5*sin(TIME*1.1+fine.x*42.+fine.y*27.);
		f+=vec3(.55,.36,.34)*smoothstep(.80,.98,shine)*smoothstep(.12,.45,raw.r)*.42;
		col=f;
	}
	// The dark rim of the head is never covered.
	col=mix(col,b0.rgb,smoothstep(.12,.05,z));
	vec4 mine=vec4(col,step(.5,b0.a));
	COLOR=mix(still,mine,live)*tint;
}
