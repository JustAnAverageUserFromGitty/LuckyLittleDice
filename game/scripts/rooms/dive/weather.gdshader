shader_type spatial;
uniform sampler2D grain : source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D relief : hint_normal,filter_linear_mipmap_anisotropic,repeat_enable;
uniform vec3 base;
uniform float size;
uniform float oxidation;
uniform float moss;
varying vec3 p;
varying vec3 n;
void vertex(){
	p=VERTEX;
	n=NORMAL;
}
void fragment(){
	vec3 w=pow(abs(normalize(n)),vec3(5.));
	w/=max(.001,w.x+w.y+w.z);
	vec3 a=p*size;
	vec3 rock=texture(grain,a.zy).rgb*w.x+texture(grain,a.xz).rgb*w.y+texture(grain,a.xy).rgb*w.z;
	vec3 ridges=texture(relief,a.zy).rgb*w.x+texture(relief,a.xz).rgb*w.y+texture(relief,a.xy).rgb*w.z;
	float pits=texture(relief,vec2(p.x+.64*p.z,p.y)*size*3.7).g;
	vec2 uv=vec2(p.x+.61*p.z,p.y)*size;
	float patch=texture(relief,uv*.34).r*.55+texture(relief,uv*vec2(1.6,.23)).g*.27+pits*.18;
	float rust=smoothstep(.40,.53,patch+.44*(ridges.g-.5))*oxidation;
	float colony=.50+.066*sin(uv.x*9.+sin(uv.y*3.))+.042*cos(uv.y*5.5+sin(uv.x*7.));
	float growth=smoothstep(.49,.57,colony+.38*(pits-.5)+.058*n.y+.23*(ridges.x-.5))*moss;
	vec3 paint=base*(.37+rock*2.45)*(.49+pits);
	paint=mix(paint,vec3(.19,.033,.007)*(.04+1.7*pits*pits),rust);
	ALBEDO=mix(paint,vec3(.039,.12,.012)*(.07+1.63*ridges.y),growth);
	ROUGHNESS=.86+.14*pits;
	vec3 norm=normalize(NORMAL);
	vec3 dx=dFdx(VERTEX),dy=dFdy(VERTEX);
	float h=(ridges.x+pits*.31+growth*.61-rust*.22)*.007/size;
	vec3 grad=cross(dy,norm)*dFdx(h)+cross(norm,dx)*dFdy(h);
	float det=dot(dx,cross(dy,norm));
	NORMAL=normalize(norm-grad*sign(det)/max(abs(det),.0000001));
}
