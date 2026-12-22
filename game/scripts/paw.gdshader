shader_type canvas_item;
// One flat drawing of a hand, with a joint in every finger: each finger turns at its knuckle and folds (gets shorter, and its tip
// goes into shade) on its own. Order: thumb, index, middle, ring, little. Lengths are parts of the picture. See paw_pose.gd.
uniform vec2 base[5];
uniform vec2 tip[5];
uniform float curl[5];
uniform float bend[5];                       // sideways, in radians
uniform float cut=.905;                      // the drawing's own end of the wrist: paw_arm.gd goes on from here
varying vec4 tint;
void vertex(){tint=COLOR;}
const float WIDE=.066;
vec2 in_finger(vec2 p,int i){                // along (0 knuckle .. 1 tip), across (in half widths)
	vec2 d=tip[i]-base[i];
	float l=length(d);
	d/=l;
	vec2 q=p-base[i];
	return vec2(dot(q,d)/l,dot(q,vec2(-d.y,d.x))/(WIDE*(i==0?1.35:1.)));
}
int whose(vec2 p){                           // which finger this bit of the drawing belongs to. -1: the hand itself
	int who=-1;
	float best=1.32;
	for(int i=0;i<5;i++){
		vec2 a=in_finger(p,i);
		if(a.x>0.&&a.x<1.35&&abs(a.y)<best){best=abs(a.y);who=i;}
	}
	return who;
}
void fragment(){
	vec2 p=UV;
	vec4 c=vec4(0.);
	if(p.y<cut&&whose(p)<0)c=texture(TEXTURE,p);
	for(int k=0;k<5;k++){
		int i=4-k;                              // the thumb lies on top
		vec2 d=tip[i]-base[i];
		float l=length(d);
		d/=l;
		vec2 q=p-base[i];
		float a=dot(q,d)/l;
		if(a<-.05)continue;
		float s=mix(1.,.36,curl[i]);
		float turn=-bend[i]*smoothstep(0.,.35,a/s);
		q=vec2(cos(turn)*q.x-sin(turn)*q.y,sin(turn)*q.x+cos(turn)*q.y);
		a=dot(q,d)/l;
		float far=a/s;                          // folded away: the knuckle end keeps its length, the tip end loses most
		far=mix(far,pow(max(far,0.),.82),curl[i]);
		vec2 from=base[i]+d*far*l+vec2(-d.y,d.x)*dot(q,vec2(-d.y,d.x));
		if(far<=0.||whose(from)!=i)continue;
		vec4 f=texture(TEXTURE,from);
		f.rgb*=1.-curl[i]*.34*smoothstep(.25,1.,far);
		c=mix(c,vec4(f.rgb,1.),f.a);
	}
	COLOR=c*tint;
}
