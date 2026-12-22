shader_type spatial;
render_mode unshaded, blend_mix, depth_test_disabled, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;
// Light scattered toward the eye by the water in between: distant things fade into the
// colour of the water behind them instead of into a grey fog wall.
#include "res://scripts/rooms/dive/night_sea.gdshaderinc"
uniform sampler2D depth_texture : hint_depth_texture, filter_nearest;
uniform float scatter = .0105;   // per metre; the room thickens it in the stirred-up water near the surface
uniform float veil = 0.;   // 1: whatever is further than arm's length has dissolved into the water

void vertex(){
	POSITION = vec4(VERTEX.xy*2., 1., 1.);
}
void fragment(){
	float z = texture(depth_texture, SCREEN_UV).r;
	vec4 v = INV_PROJECTION_MATRIX*vec4(SCREEN_UV*2.-1., z, 1.);
	vec3 p = v.xyz/v.w;
	vec3 dir = normalize((INV_VIEW_MATRIX*vec4(p, 0.)).xyz);
	ALBEDO = sea_color(dir, false);
	ALPHA = z <= 0.000001 ? 0. : 1.-exp(-scatter*length(p))*(1.-veil*smoothstep(5., 11., length(p)));
}
