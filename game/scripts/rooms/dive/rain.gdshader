shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never;
varying vec2 p;
void vertex(){p=VERTEX.xy;}
float hash1(vec2 v){return fract(sin(dot(v,vec2(13.42,57.73)))*8149.61);}
void fragment(){
	float wet=0.;
	for(int i=0;i<2;i++){
		vec2 v=p*vec2(54.,21.)*(1.+float(i)*.58);
		float col=hash1(vec2(floor(v.x),.32));
		v.y+=TIME*(.31+col*2.3)+col*34.;
		float r=hash1(floor(v));
		vec2 q=fract(v)-vec2(.5+.31*sin(v.y*1.5+col*34.),.18);
		float drip=1.-smoothstep(.08,.132,length(q*vec2(1.,1.76)));
		float streak=(1.-smoothstep(.006,.049,abs(q.x)))*(1.-smoothstep(.0,.72,abs(q.y)));
		wet+=step(.59,r)*(.38*drip+.19*streak);
	}
	ALBEDO=mix(vec3(.07,.18,.28),vec3(.66,.43,.18),smoothstep(.5,1.8,-p.x));
	ALPHA=clamp(wet,0.,.55);
}
