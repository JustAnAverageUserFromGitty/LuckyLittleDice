shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
// Flare smoke and gas bubbles, lit by the flame they leave. The colour each particle carries
// cools with its age; `lit` follows the flame, so they dim and flicker with it.
uniform sampler2D shape : source_color, filter_linear_mipmap, repeat_disable;
uniform float lit = 1.;
uniform bool soft = true;
uniform sampler2D depth_texture : hint_depth_texture, filter_nearest;

void vertex(){
	mat4 w = mat4(normalize(INV_VIEW_MATRIX[0]), normalize(INV_VIEW_MATRIX[1]), normalize(INV_VIEW_MATRIX[2]), MODEL_MATRIX[3]);
	float a = INSTANCE_CUSTOM.x;
	w = w*mat4(vec4(cos(a), -sin(a), 0., 0.), vec4(sin(a), cos(a), 0., 0.), vec4(0., 0., 1., 0.), vec4(0., 0., 0., 1.));
	w = w*mat4(vec4(length(MODEL_MATRIX[0].xyz), 0., 0., 0.), vec4(0., length(MODEL_MATRIX[1].xyz), 0., 0.), vec4(0., 0., 1., 0.), vec4(0., 0., 0., 1.));
	MODELVIEW_MATRIX = VIEW_MATRIX*w;
}
void fragment(){
	vec4 s = texture(shape, UV);
	ALBEDO = s.rgb*COLOR.rgb*lit;
	float a = s.a*COLOR.a;
	if(soft){
		// Melt into whatever stands behind, so a puff never shows a cut edge.
		float z = texture(depth_texture, SCREEN_UV).r;
		vec4 v = INV_PROJECTION_MATRIX*vec4(SCREEN_UV*2.-1., z, 1.);
		a *= clamp((VERTEX.z-v.z/v.w)/.12, 0., 1.)*smoothstep(.1, .35, -VERTEX.z);
	}
	ALPHA = a;
}
