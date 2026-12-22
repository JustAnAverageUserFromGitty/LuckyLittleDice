shader_type spatial;
render_mode unshaded,blend_mix,cull_disabled,depth_draw_never,shadows_disabled;
// Damp air lying across the shaft. Looking down you look through several of these, and there is always another.
uniform float pull = 0.;
uniform float clock = 0.;
uniform float seed = 0.;
uniform float thick = .4;
varying vec2 flat_at;
float deep(float y){float d=max(0.,-y-2.5);return y-pull*1.15*d*d/(d+7.);}
float h1(vec2 p){vec3 q=fract(vec3(p.xyx)*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
float n2(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(h1(i),h1(i+vec2(1,0)),f.x),mix(h1(i+vec2(0,1)),h1(i+vec2(1,1)),f.x),f.y);}
float fb(vec2 p){return .5*n2(p)+.26*n2(p*2.07+7.)+.15*n2(p*4.3+3.)+.09*n2(p*8.9);}
void vertex(){
	flat_at=VERTEX.xz;
	vec3 at=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;at.y=deep(at.y);
	POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(at,1.);
}
void fragment(){
	vec2 p=flat_at*.075+seed;
	float f=fb(p+vec2(clock*.011,clock*.006)+.8*fb(p*1.6-clock*.008));
	ALBEDO=vec3(.0012,.0018,.0020);
	ALPHA=thick*smoothstep(.34,.68,f);
}
