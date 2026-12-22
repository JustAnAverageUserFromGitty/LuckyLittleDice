shader_type spatial;
render_mode cull_disabled;
uniform vec3 pigment : source_color;
uniform float metal;
uniform float matte;
uniform bool aged;
uniform bool cloth;
uniform sampler2D patina : source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D grit : hint_normal,filter_linear_mipmap_anisotropic,repeat_enable;
varying vec3 local;
varying vec3 axis;
void vertex(){
	local=VERTEX;
	axis=abs(NORMAL);
}
void fragment(){
	vec2 q=axis.y>max(axis.x,axis.z)?local.xz:(axis.x>axis.z?local.zy:local.xy);
	vec3 mottling=texture(patina,q*1.38).rgb;
	float grain=texture(patina,q*vec2(3.3,.59)+vec2(.36)).r;
	float coat=smoothstep(.09,.41,grain*.5+mottling.r*.5);
	float wear=clamp((grain+mottling.g)*1.53,.32,1.34);
	ALBEDO=pigment*wear;
	ALBEDO=mix(ALBEDO,vec3(.196,.073,.03)*wear,metal*coat*.65);
	ROUGHNESS=clamp(matte+.19*coat-.12*grain,.17,.98);
	METALLIC=metal*(1.-coat);
	vec2 bump=texture(grit,q*.93).xy-.5;
	NORMAL=normalize((FRONT_FACING?NORMAL:-NORMAL)+vec3(bump,.0)*.38);
	if(aged || cloth){
		float dirt=texture(patina,q*vec2(.78,.19)+.211).r;
		float grain2=texture(patina,q*vec2(6.1,2.28)).g;
		float pits=smoothstep(.26,.43,grain2*.7+grain*.3);
		if(aged){
			float flake=smoothstep(.27,.34,dirt*.35+mottling.g*.25+grain2*.4);
			float edge=1.-smoothstep(.01,.66,local.y+.36*grain);
			ALBEDO=mix(ALBEDO,vec3(.185,.115,.062)*wear,.74*flake+.12*pits);
			ALBEDO*=1.-.63*edge;
			ROUGHNESS+=.17*flake;
		}else{
			float warp=sin(q.x*1831.)*sin(q.y*1536.);
			float threads=1.-smoothstep(.0009,.002,length(fwidth(q)));
			ALBEDO*=clamp(.36+grain2*2.3+warp*.25*threads,.28,1.47);
			ALBEDO*=mix(vec3(.34,.19,.09),vec3(1.),smoothstep(.044,.24,dirt));
			NORMAL=normalize(NORMAL+vec3(bump,.0)*.45);
		}
	}
}
