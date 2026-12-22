shader_type spatial;
uniform sampler2D albedo_tex : source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D normal_tex : hint_normal,filter_linear_mipmap_anisotropic,repeat_enable;
uniform bool flooring;
varying vec3 p;
varying vec3 axis;
void vertex(){
	p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	axis=abs(MODEL_NORMAL_MATRIX*NORMAL);
}
void fragment(){
	vec2 q=axis.y>max(axis.x,axis.z)?p.xz:(axis.x>axis.z?p.zy:p.xy);
	q/=flooring?3.0:3.65;
	vec3 paint=texture(albedo_tex,q).rgb;
	float stain=texture(albedo_tex,q*.37+.11).g;
	ALBEDO=mix(paint,vec3(dot(paint,vec3(.30,.59,.11))),.47)*(.65+.57*stain);
	float grime=texture(albedo_tex,q.yx*.59+vec2(.72,.27)).r;
	float damp=smoothstep(.15,.42,grime*.67+stain*.33);
	float foot=1.-smoothstep(.0,.42,p.y+.23*grime);
	ALBEDO*=1.-.29*damp-.44*foot*float(!flooring);
	float wet=smoothstep(.08,.28,texture(albedo_tex,q*.64+.45).r*.6+stain*.27);
	ROUGHNESS=flooring?mix(.65,.21,wet):mix(.86,.57,foot);
	ALBEDO*=1.-.25*wet*float(flooring);
	float runs=texture(albedo_tex,q*vec2(2.12,.3)+.42).r;
	float leak=smoothstep(.21,.32,runs*.48+stain*.38+grime*.14);
	ALBEDO*=mix(vec3(1.),vec3(.57,.52,.39),leak);
	if(flooring){
		float pool=smoothstep(.226,.246,grime*.54+stain*.34+runs*.12);
		ROUGHNESS=mix(ROUGHNESS,.105,pool);
		ALBEDO*=1.-.43*pool;
		vec2 slab=abs(fract(p.xz*vec2(.79,.65)+.173)-.5);
		float seam=smoothstep(.495,.5,max(slab.x,slab.y));
		ALBEDO*=1.-seam*.46;
		ROUGHNESS+=seam*.13;
	}
	NORMAL_MAP=texture(normal_tex,q).rgb;
	NORMAL_MAP_DEPTH=flooring?mix(.13,.84,smoothstep(.1,.49,ROUGHNESS)):.91;
}
