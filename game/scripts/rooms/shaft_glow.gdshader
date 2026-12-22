shader_type spatial;
render_mode unshaded,blend_add,cull_disabled,depth_draw_never,fog_disabled,shadows_disabled;
// A lamp seen through a lot of damp air. Always faces you and never gets smaller than a spark.
uniform float pull = 0.;
uniform float lit_from = -9999.;
uniform float lit_to = -2.;
uniform vec3 tone : source_color = vec3(1.,.62,.31);
uniform float size = 1.5;
uniform float strength = 1.;
uniform float haze = .0026;
uniform float least = .011;       // never smaller than this, as a share of the distance
uniform bool one = false;          // a single light rather than the shaft's lamps
varying float on;
float deep(float y){float d=max(0.,-y-2.5);return y-pull*1.15*d*d/(d+7.);}
// What is left of any light at this depth: all of it at the platform, none at all by about 90 m. Same in shaft_wall, shaft_glow and shaft.gd.
float reach(float y){return exp(min(0.,y+3.)/34.)*(1.-smoothstep(38.,92.,-y));}
void vertex(){
	vec3 at=MODEL_MATRIX[3].xyz;
	on=one||(at.y<=lit_to&&at.y>=lit_from)?1.:0.;
	if(!one){on*=reach(at.y);at.y=deep(at.y);}
	vec3 v=(VIEW_MATRIX*vec4(at,1.)).xyz;
	float far=length(v);
	float wide=max(size,far*least);
	on*=exp(-far*haze)*min(1.,size/(far*least)+.25);
	float nearer=1.-min(.7,far*.5)/far;v*=nearer;wide*=nearer;       // in front of its own shade, the same size
	on*=smoothstep(.25,1.6,far);
	v.xy+=VERTEX.xy*wide;
	POSITION=PROJECTION_MATRIX*vec4(v,1.);
}
void fragment(){
	float r=length(UV-.5)*2.;
	float g=pow(max(0.,1.-r),3.)*.55+smoothstep(.16,.03,r)*1.6;
	ALBEDO=tone*g*on*strength;
}
