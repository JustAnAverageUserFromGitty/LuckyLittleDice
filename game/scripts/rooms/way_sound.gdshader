shader_type canvas_item;
// The table on the way into the fear of sounds: it is only a skin, and something knocks on it from behind. Then it is only a line (ui_in.gd "sound").
uniform sampler2D table:source_color,filter_linear;
uniform vec4 hits[4];          // where, how long ago (below 0: not yet), how hard
uniform float line_=0.;        // 0 the table, 1 a line
uniform float wave=0.;         // how much there is on that line
uniform float s=0.;
void fragment(){
	vec2 p=UV*vec2(640.,360.);
	float tall=mix(1.,.004,line_);
	float x=p.x*.045;
	float y0=180.+wave*70.*exp(-pow((p.x-320.)/190.,2.))*sin(x*5.3+s*60.)*(.55+.45*sin(x*1.7-s*23.));
	float off=abs(p.y-y0);
	vec2 q=vec2(p.x,180.+(p.y-mix(180.,y0,line_))/tall);
	float light=0.;
	for(int i=0;i<4;i++){
		float a=hits[i].z; if(a<0.||a>1.6)continue;
		vec2 d=q-hits[i].xy; float l=length(d)+.01; float r=a*620.;
		float ring=exp(-pow((l-r)/42.,2.))*exp(-a*2.1)*hits[i].w;
		float bulge=exp(-l*l/(2.*46.*46.))*exp(-a*7.)*hits[i].w;
		q-=d/l*(ring*15.*sin((l-r)*.13)+bulge*24.);
		light+=ring*sin((l-r)*.13+.8)*.55+bulge*.35*dot(d/l,vec2(-.5,-.8));
	}
	vec3 col=texture(table,clamp(q/vec2(640.,360.),0.,1.)).rgb*(1.+light);
	col*=step(0.,q.y)*step(q.y,360.)*(1.-line_);
	col+=vec3(.93,.90,.84)*line_*(exp(-off*off/1.6)+.30*exp(-off*.16));
	COLOR=vec4(col*COLOR.rgb,1.);
}
