shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, shadows_disabled, fog_disabled;
// The dark in the shaft, rising like water with no light in it. A sheet right in front of the eyes: whatever lies below `level`
// (metres, the deck is 0) is gone. Its surface rolls slowly and has no edge you could point at.
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
uniform float level = -200.0;
void vertex() { POSITION = vec4(VERTEX.xy * 2.0, 1.0, 1.0); }
void fragment() {
	vec4 v = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, texture(depth_tex, SCREEN_UV).r, 1.0);
	vec3 p = (INV_VIEW_MATRIX * vec4(v.xyz / v.w, 1.0)).xyz;
	vec3 eye = INV_VIEW_MATRIX[3].xyz;
	float far = length(p - eye);
	// Thin near him, deep and loose further down.
	float soft = mix(0.35, 9.0, smoothstep(2.0, 45.0, far));
	float roll = sin(p.x * 0.9 + TIME * 0.8) + sin(p.z * 1.1 - TIME * 0.6) + sin((p.x + p.z) * 2.3 + TIME * 1.3) * 0.5;
	float top = level + roll * mix(0.07, 1.2, smoothstep(2.0, 45.0, far));
	float dark = 1.0 - smoothstep(top - soft * 0.3, top + soft, p.y);
	// Once it is over his eyes there is nothing to see through.
	dark = max(dark, smoothstep(-0.25, 0.30, level - eye.y));
	ALBEDO = vec3(0.0);
	ALPHA = dark;
}
