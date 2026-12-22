shader_type canvas_item;
render_mode unshaded;
// Wide-angle action or body camera: barrel distortion, slight lateral colour at the far edges,
// shutter blur from turning, sensor noise that rises in the dark, and a natural lens falloff.
uniform sampler2D screen : hint_screen_texture, filter_linear_mipmap, repeat_disable;
uniform float barrel = 0.;
uniform float fringe = 0.;
uniform float grain = 0.;
uniform vec3 balance = vec3(1.);
uniform float gain = 1.;
uniform float vignette = 0.;
uniform vec2 smear = vec2(0.);
uniform float clock = 0.;

float hash(vec2 p){
	vec3 p3 = fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));
	p3 += dot(p3, p3.yzx+33.33);
	return fract((p3.x+p3.y)*p3.z);
}
vec2 lens(vec2 uv, float k){
	vec2 d = (uv-.5)*vec2(16./9., 1.);
	float r2 = dot(d,d);
	float corner = dot(vec2(16./9.,1.)*.5, vec2(16./9.,1.)*.5);
	// Corners stay corners: the middle is magnified slightly, the edges are squeezed.
	float s = (1.+k*r2)/(1.+k*corner);
	return .5+(uv-.5)*s;
}
vec3 take(vec2 uv){
	vec3 c = vec3(0.);
	float n = 0.;
	for(int i=0;i<7;i++){
		float f = float(i)/6.-.5;
		float w = 1.-abs(f);
		c += textureLod(screen, uv+smear*f, 0.).rgb*w;
		n += w;
	}
	return c/n;
}
void fragment(){
	vec2 uv = SCREEN_UV;
	vec2 q = uv-.5;
	float r2 = dot(q*vec2(16./9.,1.), q*vec2(16./9.,1.));
	vec3 c;
	if(fringe > 0.){
		float f = fringe*.0016*r2;
		c.r = take(lens(uv, barrel*(1.+f*6.))).r;
		c.g = take(lens(uv, barrel)).g;
		c.b = take(lens(uv, barrel*(1.-f*6.))).b;
	}else{
		c = take(lens(uv, barrel));
	}
	// Camera white balance: a body camera set for artificial light partly undoes the water's blue-green.
	c *= balance*gain;
	// Natural cos^4-like falloff of a wide lens, never a black ring.
	c *= 1.-vignette*smoothstep(.05, 1.15, r2);
	// Sensor noise, 30 frames a second, strongest in the shadows.
	float tick = floor(clock*30.);
	float y = dot(c, vec3(.2126,.7152,.0722));
	float dark = 1.-smoothstep(.0, .5, y);
	float n = hash(FRAGCOORD.xy+tick*91.7)-.5;
	vec2 blk = floor(FRAGCOORD.xy/2.);
	vec3 chroma = vec3(hash(blk+tick*3.1), hash(blk+tick*5.3+7.), hash(blk+tick*7.7+3.))-.5;
	// Gain amplifies the sensor's noise along with the picture.
	c += grain*mix(1., gain, .7)*(.012+.05*dark*dark)*(n+chroma*.45*dark);
	COLOR = vec4(max(c, vec3(0.)), 1.);
}
