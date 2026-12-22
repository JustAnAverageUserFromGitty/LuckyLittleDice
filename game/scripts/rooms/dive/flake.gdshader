shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, ambient_light_disabled, specular_disabled, shadows_disabled, fog_disabled;
// Marine snow: pale, ragged, slowly turning flakes that exist only where a light finds them.
// The light each flake can take is capped, so one passing close to a flare stays a pale
// scrap of matter instead of burning out into a star.
uniform sampler2D shape : source_color, filter_linear_mipmap, repeat_disable;
uniform vec4 tint : source_color = vec4(.75, .8, .74, .7);
uniform float gone = 7.;          // thinned out completely by this distance
uniform float cap = .62;
uniform float own = 0.;           // how much shows without a torch on it
uniform float catches = 4.;       // how strongly a speck glints in a beam
varying float far;

void vertex(){
	mat4 w = mat4(normalize(INV_VIEW_MATRIX[0]), normalize(INV_VIEW_MATRIX[1]), normalize(INV_VIEW_MATRIX[2]), MODEL_MATRIX[3]);
	float a = INSTANCE_CUSTOM.x;
	w = w*mat4(vec4(cos(a), -sin(a), 0., 0.), vec4(sin(a), cos(a), 0., 0.), vec4(0., 0., 1., 0.), vec4(0., 0., 0., 1.));
	w = w*mat4(vec4(length(MODEL_MATRIX[0].xyz), 0., 0., 0.), vec4(0., length(MODEL_MATRIX[1].xyz)*(.55+.45*sin(a*7.)), 0., 0.), vec4(0., 0., 1., 0.), vec4(0., 0., 0., 1.));
	MODELVIEW_MATRIX = VIEW_MATRIX*w;
	far = length((MODELVIEW_MATRIX*vec4(0., 0., 0., 1.)).xyz);
}
void fragment(){
	ALBEDO = tint.rgb;
	EMISSION = vec3(.72, .9, 1.)*own;
	// Very near the lens a flake is out of focus: large, soft and almost transparent.
	float near = smoothstep(.12, .7, far);
	ALPHA = texture(shape, UV).a*tint.a*near*(1.-smoothstep(gone*.35, gone, far));
}
void light(){
	vec3 l = LIGHT_COLOR*ATTENUATION*catches/PI;
	float m = max(l.r, max(l.g, l.b));
	DIFFUSE_LIGHT += l*(cap/(cap+m));
}
