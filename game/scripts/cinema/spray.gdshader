shader_type spatial;
// Torn water: soft ragged puffs facing the camera. None inside the cabin.
render_mode blend_mix,depth_draw_never,cull_disabled,unshaded,shadows_disabled,fog_disabled;
varying vec3 world;
varying float life;
varying float seed;
// Integer hash: the sin() kind gave neighbouring cells different values for a shared corner,
// which showed as hard-edged squares.
float hash(vec2 p){
	uvec2 q=uvec2(ivec2(floor(p*8.+.5)))*uvec2(1597334673u,3812015801u);
	uint n=(q.x^q.y)*1597334673u;
	n^=n>>15u;
	n*=2246822519u;
	n^=n>>13u;
	return float(n>>8u)/16777215.;
}
float noise(vec2 p){
	vec2 k=floor(p),f=fract(p);
	f=f*f*(3.-2.*f);
	return mix(mix(hash(k),hash(k+vec2(1,0)),f.x),mix(hash(k+vec2(0,1)),hash(k+vec2(1,1)),f.x),f.y);
}
void vertex(){
	life=INSTANCE_CUSTOM.y;
	seed=float(INSTANCE_ID%97);
	float size=mix(.1,.95,sqrt(life))*(.6+.7*hash(vec2(seed,3.)));
	// Each puff is turned and drawn out its own way, so no two are the same ball.
	float spin=seed*2.4;
	vec2 q=mat2(vec2(cos(spin),sin(spin)),vec2(-sin(spin),cos(spin)))*(VERTEX.xy*vec2(1.,.62+.3*hash(vec2(seed,9.))));
	vec3 c=MODEL_MATRIX[3].xyz;
	world=c+(INV_VIEW_MATRIX[0].xyz*q.x+INV_VIEW_MATRIX[1].xyz*q.y)*size;
	MODELVIEW_MATRIX=VIEW_MATRIX;
	VERTEX=world;
}
void fragment(){
	if(world.x>-3.&&world.x<3.&&world.z>-2.1&&world.z<1.7&&world.y<2.35)discard;
	vec2 p=UV-.5;
	float body=smoothstep(.5,.0,length(p));
	float cloud=noise(UV*4.+seed*3.1)*.6+noise(UV*9.+seed)*.4;
	// Fine drops inside thin mist; the mist goes first, the drops fall on.
	float drops=smoothstep(.8,.93,noise(UV*vec2(82.,64.)+seed*7.))*smoothstep(.05,.45,body);
	float mist=body*body*smoothstep(.3,.8,cloud)*(1.-smoothstep(.2,.85,life));
	float a=(mist*.36+drops*.34)*smoothstep(0.,.07,life)*(1.-smoothstep(.6,1.,life));
	vec3 to=world-vec3(0.,2.8,-8.1);
	float lit=1./(1.+dot(to,to)*.25);
	ALBEDO=vec3(.06,.078,.092)+vec3(.24,.21,.175)*lit;
	ALPHA=a*smoothstep(.5,1.8,distance(world,CAMERA_POSITION_WORLD));
}
