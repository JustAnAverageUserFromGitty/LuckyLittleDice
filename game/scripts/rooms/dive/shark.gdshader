shader_type spatial;
render_mode cull_disabled;
varying vec3 p;
void vertex(){
	p = VERTEX;
	float flex = smoothstep(0.,32.,-p.x);
	VERTEX.z += flex*flex*4.*sin(TIME*1.03+p.x*.107);
}
float h(vec2 v){return fract(sin(dot(v,vec2(31.31,89.4)))*18752.125);}
float n(vec2 q){
	vec2 v=floor(q), f=smoothstep(vec2(0.),vec2(1.),fract(q));
	return mix(mix(h(v),h(v+vec2(1.,0.)),f.x),mix(h(v+vec2(0.,1.)),h(v+1.),f.x),f.y);
}
void fragment(){
	vec2 q=p.xy+vec2(0.,.19)*abs(p.z);
	float grain=n(q*vec2(11.,29.));
	float patch=n(q*1.3)+n(q*4.)*.38;
	float pale=1.-smoothstep(-1.6,-1.1,p.y+patch*.64);
	vec3 hide=mix(vec3(.048,.10,.135),vec3(.47,.52,.48),pale)*(.52+patch*.46+grain*.28);
	float gills=abs(fract((p.x+.07*p.y*p.y)*1.08)-.5);
	if(p.x>9. && p.x<13.7 && abs(p.y)<2.6) hide*=.13+.87*smoothstep(.018,.14,gills);
	if(p.x>16. && p.x<25.) hide*=.08+.92*smoothstep(.04,.19,abs(p.y+1.66-.016*(p.x-18.)*(p.x-18.)));
	vec2 rim=vec2(p.x-19.6,(p.y-.87-.13*(p.x-19.6))*1.31);
	hide*=.28+.72*smoothstep(.78,1.48,length(rim)+.07*patch);
	float scar=abs(p.y-1.81+.29*(p.x-16.)+.073*patch);
	hide+=vec3(.11,.11,.095)*(1.-smoothstep(.006,.066,scar))*(1.-smoothstep(1.1,2.1,abs(p.x-16.3)));
	ALBEDO=hide;
	ROUGHNESS=.34+.24*grain;
}
