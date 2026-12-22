shader_type spatial;
render_mode cull_disabled;
// Turns a clean imported model (Poly Haven glTF) into something that has lain underwater for
// years: colours fade and darken, silt settles on every upward face, growth spreads in
// patches. Keeps the model's own textures and construction detail underneath.
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D arm_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D noise_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform vec3 tint : source_color = vec3(1.);
uniform float fade = .35;
uniform float silt = .7;
uniform float growth = .5;
uniform float metal = 0.;
uniform int kind = 0;               // 0 wood, 1 painted steel, 2 rope
uniform float scale = 1.;           // object scale, so the silt pattern stays in metres
uniform float downwell = .05;
varying vec3 wp;
varying vec3 wn;

void vertex(){
	wp = (MODEL_MATRIX*vec4(VERTEX, 1.)).xyz;
	wn = normalize((MODEL_MATRIX*vec4(NORMAL, 0.)).xyz);
}
float lum(vec3 c){ return dot(c, vec3(.2126, .7152, .0722)); }
void fragment(){
	vec3 tex = texture(albedo_tex, UV).rgb*tint;
	vec3 arm = texture(arm_tex, UV).rgb;
	vec3 c = mix(tex, vec3(lum(tex))*vec3(.9, .97, 1.), fade)*(1.-.35*fade);
	float crevice = 1.-arm.r;
	vec3 nmap = texture(normal_tex, UV).rgb;
	float relief = smoothstep(.1, .45, length(nmap.xy*2.-1.));
	vec3 w = abs(wn);
	w = pow(w, vec3(4.)); w /= w.x+w.y+w.z;
	vec3 q = wp*.21;
	float nz = texture(noise_tex, q.zy).r*w.x + texture(noise_tex, q.xz).r*w.y + texture(noise_tex, q.xy).r*w.z;
	float fine = texture(noise_tex, q.xz*5.3).g;
	float up = smoothstep(.25, .9, (FRONT_FACING ? 1. : -1.)*wn.y);
	float settled = up*silt*smoothstep(.32, .58, nz + .2*fine);
	c = mix(c, vec3(.12, .112, .09)*(.75+.5*fine), settled);
	float colony = growth*smoothstep(.55, .75, nz*.8 + fine*.35 + up*.15);
	c = mix(c, vec3(.03, .045, .02)*(.6+.8*fine), colony*.8);
	float rot = 0.;
	float rust = 0.;
	if(kind == 0){
		// Wood: grey and soft at the surface, eaten darker along grain and joints, never rusty.
		rot = smoothstep(.35, .7, crevice*.8 + relief*.4 + nz*.3);
		c = mix(c, vec3(lum(c))*vec3(.85, .9, .88)*.75, .35);
		c = mix(c, c*.45, rot);
	}else if(kind == 1){
		// Painted steel: rust at bolts, joints and crevices first, paint flaking around it.
		float line = relief*.7 + crevice*1.1 + (nz-.5)*.9 + fine*.3 + (1.-up)*.1;
		rust = smoothstep(.4, .58, line);
		float peel = smoothstep(.27, .4, line)*(1.-rust);
		c = mix(c, vec3(.3, .29, .27), peel*.5);
		c = mix(c, vec3(.075, .04, .022)*(.7+.6*fine), rust);
	}else{
		// Rope: swollen, dark, furred with algae.
		c = mix(c*.5, vec3(.035, .045, .025), .45);
		rot = .6;
	}
	ALBEDO = c;
	AO = arm.r;
	AO_LIGHT_AFFECT = .6;
	ROUGHNESS = mix(mix(arm.g, .9, rot*.6+rust*.8), .96, max(settled, colony));
	METALLIC = arm.b*metal*(1.-max(settled, colony));
	NORMAL_MAP = mix(texture(normal_tex, UV).rgb, vec3(.5, .5, 1.), .7*max(settled, colony));
	EMISSION = c*downwell*exp(wp.y/16.)*(.3+.7*max(wn.y, 0.));
}
