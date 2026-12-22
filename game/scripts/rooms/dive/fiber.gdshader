shader_type spatial;
uniform vec3 dye : source_color;
uniform bool skin;
varying vec3 p;
void vertex(){p=VERTEX;}
void fragment(){
	vec2 uv=vec2(p.x+.56*p.z,p.y);
	vec2 stitch=uv*vec2(192.,283.);
	float wave=sin(6.283*(stitch.y+.48*abs(fract(stitch.x)-.5)));
	float yarn=sin(6.283*stitch.x);
	float fade=1.-smoothstep(.45,1.56,length(fwidth(stitch)));
	float fleck=fract(sin(dot(floor(uv*1261.),vec2(17.12,41.87)))*4518.);
	if(skin){
		float blush=1.-smoothstep(.0,.035,length(vec2(abs(p.x)-.06,p.y-.046)));
		ALBEDO=dye*vec3(1.,1.-.23*blush,1.-.21*blush)*(.94+.11*fleck);
		ROUGHNESS=.55+.16*fleck;
		SSS_STRENGTH=.16;
	}else{
		ALBEDO=dye*(.85+.18*fleck+.13*(wave+yarn)*fade);
		ROUGHNESS=.91;
		RIM=.17;
		RIM_TINT=.69;
		NORMAL=normalize(NORMAL+vec3(yarn,wave,0.)*.16*fade);
	}
}
