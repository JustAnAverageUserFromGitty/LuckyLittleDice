shader_type canvas_item;
// His own eyelids: two soft curves that meet a little below the middle. Through a narrow gap nothing is sharp yet.
uniform sampler2D frame : hint_screen_texture,filter_linear_mipmap,repeat_disable;
uniform float open=0.;         // 0 shut, 1 wide
uniform float sleep=0.;        // how much is still blurred
void fragment(){
	vec2 u=UV;
	float x=(u.x-.5)*2.;
	float arch=1.-.42*x*x;
	float o=open*1.35;
	float top=.54-o*.74*arch;
	float low=.54+o*.62*arch;
	float soft=.05+.07*(1.-open);
	float lit=smoothstep(top-soft,top+soft,u.y)*(1.-smoothstep(low-soft,low+soft,u.y));
	vec3 c=textureLod(frame,SCREEN_UV,sleep*4.2).rgb;
	// Warm light comes through skin.
	vec3 skin=vec3(.018,.006,.004)*(.5+open);
	COLOR=vec4(mix(skin,c,lit),1.);
}
