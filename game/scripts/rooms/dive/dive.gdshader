shader_type canvas_item;
uniform sampler2D screen : hint_screen_texture,filter_linear_mipmap;
uniform float blur;
uniform float lid;
uniform float depth;
uniform float clock;
uniform bool wet;
uniform float bubbles = 1.;
float rand2(vec2 v){return fract(sin(dot(v,vec2(15.27,91.4)))*17461.4);}
void fragment(){
	vec2 q=SCREEN_UV-.5;
	vec2 uv=SCREEN_UV;
	if(wet)uv+=.00086*sin(q.yx*17.+clock);
	vec3 c=textureLod(screen,uv,blur).rgb;
	if(wet){
		// Night water: no sun shafts. Particles are real 3D marine snow now.
		for(int j=0;j<13;j++){
			float k=float(j), phase=clock*(.28+.013*k)+k*.862;
			float x=sign(sin(k*4.+1.))*(.33+.115*sin(k*21.)+.025*sin(phase*12.));
			vec2 d=(q-vec2(x,.56-fract(phase)*1.15))*vec2(1.77,1.);
			float r=.003+.009*fract(k*.341)+.006*fract(phase);
			float f=length(d)/r;
			// Exhaled bubbles at the edge of the lens: refract, with a thin rim lit by the torch.
			if(f<1.)c=mix(c,textureLod(screen,uv-d*.55,0.).rgb,.55)+vec3(.32,.36,.36)*bubbles*(.16*pow(f,5.)+.3*(1.-smoothstep(.04,.29,length(d/r+vec2(.24,.58)))));
		}
	}
	if(!wet){
		c*=1.-smoothstep(.09,.57,dot(q,q))*.86;
		c+=.025*(rand2(floor(FRAGCOORD.xy)+floor(clock*18.))-.5);
	}
	COLOR=vec4(c*(1.-smoothstep(lid-.08,lid,abs(q.y)+q.x*q.x*.45)),1.);
}
