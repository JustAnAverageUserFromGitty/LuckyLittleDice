shader_type canvas_item;
// The way into the fear of fire (F081): the table is paper after all. It begins at one die, goes up faster than down, and leaves nothing.
#include "res://scripts/rooms/people_noise.gdshaderinc"
uniform sampler2D table:filter_linear;
uniform sampler2D flame:source_color,filter_linear_mipmap;
uniform vec2 from=vec2(160.,190.);      // in the table's own small pixels, 640 x 360
uniform float go=0.;                    // how far it has come, pixels
uniform float now=0.;
uniform float hot=0.;                   // the die glows first
vec4 lick(vec2 p,float seed,float size){
	vec2 uv=vec2(p.x/(size*.62)+.5,p.y/size);
	if(uv.x<0.||uv.x>1.||uv.y<0.||uv.y>1.)return vec4(0.);
	float c=mod(floor(now*30.+seed*64.),64.);
	return texture(flame,(vec2(mod(c,16.),floor(c/16.))+uv)/vec2(16.,4.));
}
float far(vec2 p){
	vec2 d=p-from;
	d.y*=d.y<0.?.62:1.25;
	return length(d)+46.*(n3(vec3(p*.021,3.))-.5)+20.*(n3(vec3(p*.08,8.))-.5)+7.*n3(vec3(p*.3,1.));
}
void fragment(){
	vec2 p=UV*vec2(640.,360.);
	float d=far(p)-go;                    // < 0: burnt
	// the air over it swims
	vec2 off=vec2(sin(p.y*.11-now*9.),0.)*1.6*smoothstep(70.,0.,d)*step(0.,d);
	vec3 c=texture(table,UV+off/vec2(640.,360.)).rgb;
	c+=vec3(1.,.32,.05)*hot*exp(-dot(p-from,p-from)/420.)*.9;
	c=mix(c,c*vec3(.30,.17,.09),smoothstep(26.,2.,d));                    // brown first
	c+=vec3(1.,.36,.06)*smoothstep(60.,0.,d)*.22;
	float ember=smoothstep(4.5,.0,abs(d+1.));
	float ash=n3(vec3(p*.35,2.));
	vec3 black=vec3(.018,.014,.012)*(.4+ash)+vec3(1.,.22,.02)*smoothstep(.70,.84,n3(vec3(p*.16,now*.9)))*smoothstep(-70.,0.,d)*.8;
	c=mix(c,black,step(d,0.));
	c+=vec3(1.5,.62,.16)*ember;
	// flames stand on its edge
	vec3 f=vec3(0.);
	for(int i=0;i<34;i++){
		float a=float(i)*2.399;
		vec2 q=from+vec2(cos(a),sin(a))*(go*(.80+.32*h3(vec3(float(i),1.,2.))));
		if(sin(a)<0.)q.y-=(1./.62-1.)*go*-sin(a)*.8;
		float size=(30.+58.*h3(vec3(float(i),5.,2.)))*smoothstep(4.,60.,go);
		if(size<4.)continue;
		vec4 l=lick(vec2(p.x-q.x,p.y-q.y+size*.92),h3(vec3(float(i),9.,1.)),size);
		f+=l.rgb*l.a*1.15;
	}
	c+=f;
	COLOR=vec4(c,1.);
}
