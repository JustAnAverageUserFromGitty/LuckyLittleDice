shader_type canvas_item;
// The drawn Pip with muscles: the same 34 pixels, the same colours, the same shapes as art.gd and pip_faces.gd at rest,
// but eyes, lids, brows, cheeks, mouth and jaw each have a number, so one feeling becomes another without a cut.
#include "res://scripts/pip_pose.gdshaderinc"
uniform sampler2D bare : filter_nearest;     // the head with nothing on it
uniform float live : hint_range(0,1)=1.;
uniform vec2 gaze_l=vec2(0.);
uniform vec2 gaze_r=vec2(0.);
uniform float lid_l=1.;
uniform float lid_r=1.;
uniform float squint=0.;
uniform float squint_side=0.;
uniform float under=0.;
uniform float brow=0.;
uniform float brow_side=0.;
uniform vec2 lift=vec2(0.);
uniform float smile=0.;
uniform float smile_side=0.;
uniform float stretch=0.;
uniform float jaw=0.;
uniform float cat=1.;
uniform float tear=0.;
uniform float blush=1.;
uniform vec2 turn=vec2(0.);
uniform vec2 slip_l=vec2(0.);
uniform vec2 slip_r=vec2(0.);
varying vec4 tint;
const vec3 LID=vec3(.2275,.1412,.2510);
const vec3 EYE=vec3(.1686,.1137,.2275);
void vertex(){tint=COLOR;VERTEX=posed(VERTEX);}
float r0(float x){return floor(x+.5);}
void eye(inout vec3 col,vec2 c,vec2 e,float s,float lid,float sq){
	vec2 p=c-e;                                            // from the middle pixel of the eye
	float glad=smoothstep(.45,.60,sq)*step(.35,smile);
	if(sq>.80&&lid<1.1||sq>.7&&lid<.3){                   // screwed shut:  > <
		float x=p.x*s;
		if((abs(p.y)==1.&&(x==0.||x==1.))||(p.y==0.&&(x==-1.||x==-2.)))col=LID;
		return;
	}
	if(lid<.22||glad>.5){
		// Shut: hanging when asleep or blinking, arched when a smile did it.
		float x=abs(p.x);
		if(glad>.5&&lid>.22){if((x<=1.&&p.y==-1.)||(x==2.&&p.y==0.)||(x==3.&&p.y==1.))col=LID;}
		else if((x<=1.&&p.y==1.)||(x==2.&&p.y==0.))col=LID;
		return;
	}
	float wide=step(1.12,lid),hx=1.+wide;
	float top=-3.-wide+r0((1.-min(lid,1.))*5.),bot=2.+wide-r0(clamp(sq,0.,1.)*2.4);
	bot=mix(bot,top,step(.5,under));
	bool in_=abs(p.x)<=hx&&p.y>=top&&p.y<=bot;
	if((p.y==-3.-wide||p.y==2.+wide)&&abs(p.x)==hx)in_=false;
	if(in_){
		col=EYE;
		vec2 k=p+vec2(wide,wide);
		if((k.y==-2.&&k.x<=0.)||(k.y==-1.&&k.x==-1.)||(wide>.5&&k.y==-1.&&k.x==0.))col=vec3(1.);
		if(p.y==1.&&p.x==1.)col=vec3(.5569,.4784,.6588);
	}
	if(lid<.86&&abs(p.x)<=2.&&p.y==top-(abs(p.x)==2.?0.:1.))col=LID;        // the lid itself
	if(sq>.4&&abs(p.x)<=1.&&p.y==bot+1.&&bot>top)col=mix(col,LID,.45);
	if(under>.5&&abs(p.x)<=2.&&p.y==top+(abs(p.x)==2.?1.:0.))col=LID;
}
void brow_at(inout vec3 col,vec2 c,vec2 e,float s,float b,float l){
	float a=smoothstep(.22,.5,max(abs(b),abs(l)));
	if(a<.5)return;
	float x=c.x-e.x;
	if(abs(x)>2.)return;
	float y=e.y-5.-r0(l*1.3+b*.9*(-x*s)*.62+(abs(x)<1.5?.45:0.));
	if(c.y==y)col=LID;
}
void fragment(){
	vec2 c=floor(UV*34.);
	vec4 b=texelFetch(bare,ivec2(c),0);
	vec3 col=b.rgb;
	vec2 go=vec2(r0(turn.x*4.),-r0(turn.y*2.5));
	// How much less of the far side you see when the head goes round.
	vec2 el=vec2(11.,17.)+go+vec2(r0(max(0.,-turn.x)*1.4),0.),er=vec2(22.,17.)+go-vec2(r0(max(0.,turn.x)*1.4),0.);
	vec2 f=c-go;
	bool inside=b.a>.5&&length((c-vec2(16.5,17.))/vec2(15.6,15.1))<.90;
	if(inside){
		float puff=r0(max(0.,smile-.5)*.9);
		vec2 k=vec2(abs(f.x-16.5),f.y+puff);
		if(blush>.3&&((k.y==21.&&k.x>=7.4&&k.x<=10.6)||(k.y==22.&&k.x>=8.4&&k.x<=(blush>1.4?10.6:9.6))||(blush>1.4&&k.y==20.&&k.x>=8.4&&k.x<=9.6)))col=vec3(.957,.525,.671);
		// ---- mouth
		float w=3.5+2.2*clamp(stretch+.25*max(smile-.6,0.),-.9,1.4),u=(f.x-16.5)/w;
		if(abs(u)<=1.02){
			float s=smile+smile_side*u*1.2,ct=cat*(1.-step(.12,jaw));
			float hang=clamp(s,-1.4,2.)*(s<0.?2.6:2.3)*(1.-.75*smoothstep(.08,.30,jaw));
			float y=mix(24.-.5*hang+hang*(1.-u*u)-.4*jaw,23.5-.5*cos(6.2832*clamp(u,-1.,1.)),ct);
			float y2=mix(24.-.5*hang+hang*(1.-pow(min(1.,abs(u)+1./w),2.))-.4*jaw,y,ct);
			float gap=jaw*5.6*mix(sqrt(max(0.,1.-u*u)),max(0.,1.02-u*u),clamp(smile,0.,1.));
			float lo=min(r0(y),r0(y2)+(r0(y2)<r0(y)-1.?1.:0.)),hi=r0(y);
			if(f.y>=min(lo,hi)&&f.y<=hi)col=LID;
			if(gap>.7&&f.y>=hi&&f.y<=hi+r0(gap)){col=LID;if(gap>1.7&&f.y>=hi+r0(gap)-floor(gap*.3)&&abs(u)<.45)col=vec3(1.,.498,.620);
				if(stretch>.5&&smile<.2&&f.y==hi+1.&&abs(u)<.85&&abs(f.x-16.5)>.6)col=vec3(1.,.957,.973);}      // teeth, together
		}
		vec2 gl=vec2(r0(gaze_l.x*1.35),-r0(gaze_l.y*1.2)),gr=vec2(r0(gaze_r.x*1.35),-r0(gaze_r.y*1.2));
		eye(col,c,el+gl+vec2(r0(slip_l.x*34.),r0(slip_l.y*34.)),-1.,lid_l,squint-squint_side);
		eye(col,c,er+gr+vec2(r0(slip_r.x*34.),r0(slip_r.y*34.)),1.,lid_r,squint+squint_side);
		brow_at(col,c,el,-1.,brow-brow_side,lift.x);
		brow_at(col,c,er,1.,brow+brow_side,lift.y);
		float ty=c.y-el.y-3.;
		if(tear>.03&&ty>=0.&&ty<=r0(tear*13.)&&c.x==el.x+r0(ty*.12)+(ty==r0(tear*13.)?0.:0.))col=vec3(.663,.831,.941);
	}
	COLOR=mix(texture(TEXTURE,UV),vec4(col,b.a),live)*tint;
}
