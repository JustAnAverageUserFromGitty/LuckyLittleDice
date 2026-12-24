shader_type canvas_item;
// The picture of one of Pip's hands on the table (paw_arm.gd), rounded off at the wrist. Black vertex colour draws its shadow.
uniform bool pixels=false;
uniform vec2 wrist;
uniform vec2 toward=vec2(0.,-1.);            // the way the fingers point
uniform float big=.5;                        // how long the hand is
uniform vec2 shift;                          // how far the shadow falls
uniform float soft=.01;
uniform float cold=0.;                        // 1: nobody's. No blood in it
uniform vec4 ink:source_color=vec4(.37,.19,.33,1.);
varying vec4 tint;
void vertex(){tint=COLOR;}
// How far inside the hand this is: a round heel behind the wrist, no arm.
float kept(vec2 p){
	vec2 d=(p-wrist)/big;
	float along=dot(d,toward),across=dot(d,vec2(-toward.y,toward.x));
	return along+.02+.15*sqrt(max(0.,1.-across*across/.0361));
}
float ink_at(sampler2D pic,vec2 p){return texture(pic,p).a*step(0.,kept(p));}
void fragment(){
	vec4 c=texture(TEXTURE,UV);
	if(tint.r+tint.g+tint.b<.01){
		float a=0.;
		for(int i=0;i<12;i++){
			float k=float(i)*2.4;
			a+=ink_at(TEXTURE,UV+vec2(cos(k),sin(k))*soft*sqrt(float(i)/11.));
		}
		COLOR=vec4(.10,.03,.10,a/12.*tint.a*(1.-ink_at(TEXTURE,UV+shift)));
	}else{
		float k=kept(UV);
		if(c.a>.001)c.rgb/=c.a;
		float seen;
		if(pixels){
			seen=step(.5,ink_at(TEXTURE,UV));
			if(seen<.5){
				vec2 s=TEXTURE_PIXEL_SIZE;
				if(max(max(ink_at(TEXTURE,UV+vec2(s.x,0.)),ink_at(TEXTURE,UV-vec2(s.x,0.))),max(ink_at(TEXTURE,UV+vec2(0.,s.y)),ink_at(TEXTURE,UV-vec2(0.,s.y))))>.5){c=ink;seen=1.;}
			}
		}else{
			float w=max(fwidth(k),.002);
			seen=c.a*smoothstep(-w,w,k);
			c.rgb*=mix(.74,1.,smoothstep(0.,.10,k));      // it turns away there, like the rest of the edge
		}
		c.rgb=mix(c.rgb,(.20+.80*dot(c.rgb,vec3(.34,.45,.21)))*vec3(.93,.98,1.02),cold);
		COLOR=vec4(c.rgb,seen)*tint;
	}
}
