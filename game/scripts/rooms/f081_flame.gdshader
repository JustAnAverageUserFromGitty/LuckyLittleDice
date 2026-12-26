shader_type spatial;
render_mode unshaded,blend_premul_alpha,depth_draw_never,cull_disabled,shadows_disabled;
// Flames that stand (F081): filmed-looking pictures, turned to the camera. INSTANCE_CUSTOM: how far along the corridor, its own number, size, kind
// (0 a flame on the floor, 1 a ball of fire that goes with the front).
uniform sampler2D flame:source_color,filter_linear_mipmap;
uniform sampler2D ball:source_color,filter_linear_mipmap;
uniform float front=-99.;             // the fire has come so far, metres
uniform float heat=1.;
uniform float big=1.;
uniform float reach=11.;              // behind that it is not drawn: one cannot see through it
varying flat vec4 q;
varying flat float k;
varying flat float at;
void vertex(){
	q=INSTANCE_CUSTOM;
	vec3 o=(MODEL_MATRIX*vec4(0.,0.,0.,1.)).xyz;
	float past=front-q.x;
	k=q.w>.5?1.:smoothstep(0.,1.6,past)*(1.-smoothstep(reach-1.5,reach,past));
	k*=.25+.75*heat;
	float size=q.z*k*(q.w>.5?big:1.)*(1.+.14*sin(TIME*(5.+4.*q.y)+q.y*40.));
	vec3 to=CAMERA_POSITION_WORLD-o;
	vec3 x=normalize(vec3(to.z,0.,-to.x));
	vec3 y=q.w>.5?normalize(cross(normalize(to),x)):vec3(0.,1.,0.);
	vec2 v=VERTEX.xy;                   // -.5 .. .5
	if(q.w<.5)v=vec2(v.x*.62,v.y+.46);
	vec3 p=o+(x*v.x+y*v.y)*size;
	if(q.y>.5)UV.x=1.-UV.x;
	at=fract(TIME*(.55+.35*q.y)+q.y*7.)*64.;
	VERTEX=(inverse(MODEL_MATRIX)*vec4(p,1.)).xyz;
}
vec4 pic(sampler2D s,vec2 grid,float n,vec2 uv){
	float c=mod(floor(n),64.);
	return texture(s,(vec2(mod(c,grid.x),floor(c/grid.x))+clamp(uv,.01,.99))/grid);
}
void fragment(){
	vec4 a;
	if(q.w>.5)a=mix(pic(ball,vec2(8.),at,UV),pic(ball,vec2(8.),at+1.,UV),fract(at));
	else a=mix(pic(flame,vec2(16.,4.),at,UV),pic(flame,vec2(16.,4.),at+1.,UV),fract(at));
	if(q.w>.5)a.a=max(a.r,max(a.g,a.b));
	// Softly where it comes to him.
	float near=smoothstep(.25,.9,-VERTEX.z);
	// It covers what is behind it a little, so that many of them together stay yellow and don't become white.
	float cover=clamp(a.a*1.15,0.,1.)*near*smoothstep(0.,.3,k);
	vec3 c=pow(a.rgb,vec3(1.25,1.7,2.1))*vec3(1.,.62,.36);
	ALBEDO=c*cover*(q.w>.5?.62:.72);
	ALPHA=cover*(q.w>.5?.86:.72);
}
