shader_type canvas_item;
// A paper tissue, bunched up under a hand (wipe_smudge.gd): soft, a little see-through, creased from where it is held, red where it has been.
uniform float crumple=0.;
uniform float pressed=.5;
uniform vec2 pull;                           // which way it is dragged, 0..1
uniform vec3 stains[8];                      // where, how much
uniform vec2 tips[5];                        // the fingertips, thumb first
uniform vec2 toward=vec2(0.,-1.);            // the way the fingers point
uniform bool front=false;                    // only the paper that comes up over and between the fingers
varying vec2 p;
void vertex(){p=VERTEX;}
float h2(vec2 q){return fract(sin(dot(q,vec2(127.1,311.7)))*43758.5);}
float n2(vec2 q){vec2 i=floor(q),f=fract(q);f=f*f*(3.-2.*f);return mix(mix(h2(i),h2(i+vec2(1,0)),f.x),mix(h2(i+vec2(0,1)),h2(i+vec2(1,1)),f.x),f.y);}
float ridge(float v){return 1.-abs(2.*v-1.);}
float off(vec2 q,vec2 a,vec2 b){vec2 d=b-a;return length(q-a-d*clamp(dot(q-a,d)/max(dot(d,d),.001),0.,1.));}
float height(vec2 q){
	float r=length(q),a=atan(q.y,q.x);
	vec2 w=q+7.*vec2(n2(q*.06+crumple),n2(q*.06+9.-crumple));
	// folds running out from the palm, and the small crumples across them
	float rays=pow(ridge(n2(vec2(cos(a),sin(a))*3.1+vec2(crumple*1.3,r*.012))),3.);
	float small=pow(ridge(n2(w*.085+crumple*2.)),4.)+.5*pow(ridge(n2(w*.19-crumple)),3.);
	float grip=0.;
	for(int i=0;i<5;i++){
		// Every fingertip pulls its own little star of creases into the paper
		vec2 d=q-tips[i];
		float l=length(d);
		grip+=pow(ridge(n2(d/max(l,.1)*2.6+float(i)*3.7+crumple)),2.5)*smoothstep(2.,6.,l)*(1.-smoothstep(8.,22.,l))*1.5;
	}
	return rays*smoothstep(4.,26.,r)*(front?.8:1.3)+small*(front?.6:.8)+grip*(front?.15:1.);
}
void fragment(){
	vec2 q=p+pull*pow(length(p)/36.,2.)*7.;     // the loose edge is left behind
	float a=atan(q.y,q.x);
	float side=pow(pow(abs(q.x),3.2)+pow(abs(q.y*1.04),3.2),1./3.2);
	float edge=36.+7.*(n2(vec2(cos(a),sin(a))*2.2+crumple)-.5)+3.5*(n2(vec2(cos(a),sin(a))*7.+crumple*2.)-.5)+.8*(n2(p*.9)-.5);
	float in_=edge-side;
	float cover=smoothstep(-.7,.9,in_);
	// How far inside the paper in front of the fingers: a lip over their ends, and a tuft squeezed up between each two
	float lap=-99.;
	for(int i=1;i<5;i++){
		vec2 end=tips[i]+toward*1.5;
		lap=max(lap,3.0+1.3*(n2(q*.32+float(i)*5.+crumple)-.5)*2.-length(p-end-toward*1.2));
		if(i<4){
			vec2 m=(tips[i]+tips[i+1])*.5;
			float up=5.+5.*n2(vec2(float(i)*4.,crumple));
			float k=clamp(dot(m+toward*5.-p,toward)/(5.+up),0.,1.);     // it narrows to a fold where they press together
			lap=max(lap,mix(4.4,1.3,k)+1.1*(n2(q*.27+float(i)*9.-crumple)-.5)*2.-off(p,m+toward*5.,m-toward*up));
		}
	}
	lap=max(lap,3.6+1.3*(n2(q*.30+2.+crumple)-.5)*2.-off(p,tips[0]+toward*5.,tips[0]+toward*1.));
	float near=99.;
	for(int i=0;i<5;i++)near=min(near,length(p-tips[i]));
	float h=height(q);
	vec2 slope=vec2(height(q+vec2(.8,0.))-h,height(q+vec2(0.,.8))-h)/.8;
	float light=dot(slope,normalize(vec2(-.6,-.8)))*1.7;
	vec3 c=vec3(.955,.95,.94)+vec3(.10,.10,.09)*clamp(light,-1.,.6)-vec3(.10,.09,.075)*clamp(-light,0.,1.5);
	c-=.025*n2(p*1.7);                          // fibres
	c*=mix(.93,1.,smoothstep(0.,5.,in_));       // it curls at the edge
	float red=0.;
	for(int i=0;i<8;i++){
		vec2 d=q-stains[i].xy;
		float grow=stains[i].z;
		red=max(red,grow*smoothstep(5.+15.*grow,1.,length(d)+7.*(n2(q*.16+float(i))-.4)));
	}
	c=mix(c,c*vec3(.62,.12,.13),clamp(red*1.1,0.,.88));
	if(!front)c*=mix(.72,1.,smoothstep(2.,10.,near));      // it is pressed in where they hold it
	float thick=mix(.80,.95,smoothstep(0.,14.,in_)*(.75+.25*h));
	// The shadow under it, further away when it is lifted
	vec2 far=vec2(2.,3.)+vec2(5.,8.)*(1.-pressed);
	vec2 s=p-far;
	float under=smoothstep(41.+6.*(1.-pressed),33.,pow(pow(abs(s.x),3.2)+pow(abs(s.y),3.2),1./3.2))*.22;
	if(front){
		float up=smoothstep(-.5,.6,lap)*cover;
		c=mix(c*1.03+.015,c*.90,1.-smoothstep(0.,1.4,lap));      // it rolls over at the edge
		float cast=smoothstep(-3.6,.3,lap)*.34*cover;               // and shades the finger under it
		COLOR=vec4(mix(vec3(.20,.06,.08),c,up/max(up+cast*(1.-up),.001)),up+cast*(1.-up));
	}else
	COLOR=vec4(mix(vec3(.08,.05,.08),c,cover*thick/max(cover*thick+under*(1.-cover*thick),.001)),cover*thick+under*(1.-cover*thick));
}
