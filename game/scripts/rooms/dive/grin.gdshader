shader_type spatial;
#include "res://scripts/rooms/dive/crust.gdshaderinc"
// Old scarred hide, ivory teeth, black eyes (vertex colour: r crevice, g tooth, b eye).
// Nose at +X, body 4 units long. It swims with its whole weight: the beat starts behind the
// head, travels back and grows, and the head swings slowly against it.
uniform float clock = 0.;
uniform float beat = 1.;
uniform float jaw = 0.;
uniform float metres = 54.;
uniform sampler2D grain : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D relief : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
varying vec3 p;
varying vec3 n;
varying vec3 mark;
varying vec2 maw;     // depth inside the mouth, and how far this point is below the lip line
void vertex(){
	p = VERTEX;
	n = NORMAL;
	mark = COLOR.rgb;
	// The jaw swings on its hinge below the eye. Mouth numbers as in tools/build_grin.py.
	float u = atan(VERTEX.z/.44, (VERTEX.x-.26)/.50)/1.25;
	float lower = 1.-UV.y;
	maw = vec2(UV.x, lower);
	float swing = -jaw*.46*lower*smoothstep(.10, .46, VERTEX.x)*(1.-smoothstep(.78, 1.06, abs(u)));
	vec2 arm = VERTEX.xy-vec2(.12, -.09);
	float cs = cos(swing), sn = sin(swing);
	VERTEX.xy = vec2(.12, -.09)+vec2(arm.x*cs-arm.y*sn, arm.x*sn+arm.y*cs);
	NORMAL.xy = vec2(NORMAL.x*cs-NORMAL.y*sn, NORMAL.x*sn+NORMAL.y*cs);
	// The snout lifts as it gapes.
	VERTEX.y += jaw*.05*smoothstep(.45, 1., VERTEX.x)*(1.-lower);
	float b = clamp((.45-VERTEX.x)/3.4, 0., 1.);
	float amp = beat*(.035*(1.-b)+.46*b*b);
	float phase = clock*1.05-b*3.5;
	float dz = amp*sin(phase);
	float slope = beat*((-.035+.92*b)*sin(phase)-amp*3.5*cos(phase))/3.4;
	// Turn each slice with the curve instead of sliding it, so the body bends like muscle.
	float ang = atan(slope);
	VERTEX.x += VERTEX.z*sin(ang);
	VERTEX.z = VERTEX.z*cos(ang)+dz;
	NORMAL = normalize(vec3(NORMAL.x*cos(ang)+NORMAL.z*sin(ang), NORMAL.y, NORMAL.z*cos(ang)-NORMAL.x*sin(ang)));
	// Loose hide shivers a moment after each stroke.
	VERTEX += NORMAL*.0016*beat*sin(VERTEX.x*23.+phase*2.)*(1.-mark.g)*(1.-mark.b);
}
vec3 tri(sampler2D t, vec3 q, vec3 w){
	return texture(t, q.zy).rgb*w.x+texture(t, q.xz).rgb*w.y+texture(t, q.xy).rgb*w.z;
}
void fragment(){
	vec3 w = pow(abs(normalize(n)), vec3(4.)); w /= w.x+w.y+w.z;
	float a = tri(grain, p*1.1, w).g/.16, b = tri(grain, p*4.3+.4, w).g/.16;
	// Wet hide: near-black slate above, a soft ragged line along the flank, pale and dirty below.
	float cloud = cf(p*3.1)*.65+cf(p*9.)*.35;
	float flank = smoothstep(-.16, .10, p.y-.10+(cloud-.5)*.34);
	vec3 c = mix(vec3(.30, .32, .31), vec3(.040, .054, .064), flank);
	c *= .72+.56*cloud;
	// Faint pale freckles and the scuffs of a very long life.
	c = mix(c, vec3(.20, .23, .24), smoothstep(.66, .74, cn(p*26.+3.))*smoothstep(.45, .62, cf(p*5.+12.))*flank*.45);
	c *= .93+.07*a;
	c *= mix(1., .35, smoothstep(.56, .82, mark.r));
	// Wet raw gum at the lips, dark red behind it, nothing at all in the throat.
	float mouth = smoothstep(.10, .22, maw.x);
	vec3 flesh = mix(vec3(.20, .055, .05), vec3(.045, .010, .010), smoothstep(.25, .75, maw.x));
	flesh = mix(flesh, vec3(.001), smoothstep(.75, 1., maw.x));
	c = mix(c, flesh*(.7+.6*cloud), mouth);
	vec3 tooth = mix(vec3(.5, .46, .36), vec3(.26, .2, .12), smoothstep(.7, 1.4, b));
	c = mix(c, tooth, step(.3, mark.g));
	float eye = step(.5, mark.b);
	float bare = 1.-max(max(step(.3, mark.g), eye), mouth);
	float rough = mix(.34, .46, cloud);
	float height = 0.;
	// Old wounds: long pale ragged slashes.
	float slash = (1.-smoothstep(0., .009, abs(cf(vec3(p.x*1.7+p.y*2.6, p.y*.8-p.x*.5, p.z*.9)*2.1+8.)-.5)))*smoothstep(.5, .6, cf(p*1.9+33.));
	c = mix(c, vec3(.36, .31, .28), slash*.5*bare);
	height -= slash*.30*bare;
	c = mix(c, vec3(.002), eye);
	ALBEDO = c;
	ROUGHNESS = mix(mix(rough, .35, step(.3, mark.g)), .06, eye);
	vec3 r = (tri(relief, p*9., w)-.5)*.5;
	NORMAL = normalize(NORMAL+(VIEW_MATRIX*MODEL_MATRIX*vec4(0., r.y, r.x, 0.)).xyz*.01*(1.-eye));
	NORMAL = crust_bump(NORMAL, VERTEX, height*bare, .6);
}
void light(){
	// Never burnt out by the torch, however close it comes.
	vec3 l = LIGHT_COLOR*ATTENUATION/PI;
	float m = max(l.r, max(l.g, l.b));
	l *= .8/(.8+m);
	DIFFUSE_LIGHT += l*clamp(dot(NORMAL, LIGHT), 0., 1.);
	SPECULAR_LIGHT += l*pow(clamp(dot(NORMAL, normalize(LIGHT+VIEW)), 0., 1.), mix(160., 12., ROUGHNESS))*.34*(1.-smoothstep(.45, .9, maw.x));
}
