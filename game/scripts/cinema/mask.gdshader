shader_type canvas_item;
render_mode unshaded;
uniform sampler2D scene : hint_screen_texture,filter_linear;
uniform float amount;
void fragment(){
	vec2 p=(SCREEN_UV-.5)*2.;
	vec2 v=p+vec2(0.,(1.-amount)*.58);
	float bridge=.114*exp(-v.x*v.x*39.)*smoothstep(.52,1.,v.y);
	vec2 fit=abs(v)*vec2(.877,.859);
	float edge=pow(pow(fit.x,3.6)+pow(fit.y,3.6),1./3.6)+bridge*.66-(1.-amount)*1.34;
	float lip=smoothstep(.873,.957,edge);
	vec3 rgb=texture(scene,clamp(SCREEN_UV-p*lip*.012,vec2(0.),vec2(1.))).rgb;
	vec3 rubber=vec3(.012,.016,.019)+vec3(.038,.055,.068)*pow(max(0.,-v.y*.72+.29),2.);
	rubber+=vec3(.16,.18,.2)*exp(-pow(abs(edge-.968)*123.,2.))*(.46-.35*v.y);
	rubber*=1.-.88*smoothstep(.98,1.14,edge);
	COLOR=vec4(mix(rgb*(1.-.28*lip),rubber,smoothstep(.928,.961,edge)),1.);
}
