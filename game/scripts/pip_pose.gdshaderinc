// Pip's body, for every shader that can sit on main.pip_rect: a shift in screen pixels, a squash and a lean, from the foot up.
// Done here and not on the node, so it adds to whatever main, anim and pip_touch are doing with it. Nothing by default.
uniform vec2 shift=vec2(0.);
uniform vec2 squash=vec2(1.);
uniform float lean=0.;
uniform float size=68.;                    // how big the node is: 68 at the table, 80 on the start screen
vec2 posed(vec2 v){
	vec2 foot=vec2(34.,62.)*size/68.;
	v=(v-foot)*squash;
	return foot+shift+vec2(cos(lean)*v.x-sin(lean)*v.y,sin(lean)*v.x+cos(lean)*v.y);
}
