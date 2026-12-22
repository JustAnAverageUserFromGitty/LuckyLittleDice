shader_type spatial;
render_mode cull_disabled;
#include "res://scripts/rooms/dive/crust.gdshaderinc"
// Painted steel after years on the seabed, from scanned Poly Haven plates (CC0).
// The scan is recoloured to the object's original paint, which fades and chalks but stays
// recognisable. Rust breaks through in patches and runs in streaks, silt settles on upward
// faces and growth colonises the rest. Projected in object space in metres, so any mesh works.
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D arm_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rust_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 tex_mean = vec3(.0179, .045, .0705);   // average colour of albedo_tex, linear
uniform vec3 paint : source_color = vec3(.12, .2, .32);
uniform vec3 lower : source_color = vec3(.3, .06, .04);
uniform float waterline = -100000.;
uniform float tile = 3.;            // metres one texture repeat covers
uniform float rusty = .5;
uniform float silt = .6;
uniform float growth = .5;
uniform float glass = 0.;
uniform float downwell = .05;       // faint moonlight from above, fading with depth
uniform vec3 box_half = vec3(0.);   // for boxes: half size, so edges and corners rust first
uniform float seams = 1.;           // how strongly welds, bolts and ridges in the scan attract rust
varying vec3 p;
varying vec3 n;
varying vec3 wp;
varying float seed;

void vertex(){
	p = VERTEX;
	n = NORMAL;
	wp = (MODEL_MATRIX*vec4(VERTEX, 1.)).xyz;
	seed = INSTANCE_ID >= 0 ? INSTANCE_CUSTOM.x : 0.;
}
float lum(vec3 c){ return dot(c, vec3(.2126, .7152, .0722)); }
void fragment(){
	vec3 nn = normalize(n);
	vec3 an = abs(nn);
	vec2 uv; vec3 U; vec3 V; vec3 N;
	if(an.y > an.x && an.y > an.z){
		uv = p.xz; U = vec3(1., 0., 0.); V = vec3(0., 0., -1.); N = vec3(0., sign(nn.y), 0.);
	}else if(an.x > an.z){
		uv = vec2(-p.z*sign(nn.x), -p.y); U = vec3(0., 0., -sign(nn.x)); V = vec3(0., 1., 0.); N = vec3(sign(nn.x), 0., 0.);
	}else{
		uv = vec2(p.x*sign(nn.z), -p.y); U = vec3(sign(nn.z), 0., 0.); V = vec3(0., 1., 0.); N = vec3(0., 0., sign(nn.z));
	}
	uv = uv/tile + seed*vec2(7.13, 3.71);
	// Two placements of the scan, swapped in large irregular patches, so it never reads as tiles.
	float swap = smoothstep(.75, 1.15, dot(texture(rust_tex, uv*.11+.17).rgb, vec3(.2126, .7152, .0722))/.06);
	vec2 uvb = uv*.77+vec2(.37, .61);
	vec3 tex = mix(texture(albedo_tex, uv).rgb, texture(albedo_tex, uvb).rgb, swap);
	tex = mix(tex, tex_mean*(.6+.4*lum(tex)/max(lum(tex_mean), .001)), .3);
	vec3 arm = mix(texture(arm_tex, uv).rgb, texture(arm_tex, uvb).rgb, swap);
	vec3 t = mix(texture(normal_tex, uv).rgb, texture(normal_tex, uvb).rgb, swap)*2.-1.;
	// Recolour the painted parts of the scan, keep its rust and grime.
	vec3 target = p.y < waterline ? lower : paint;
	float l = lum(tex), m = lum(tex_mean);
	vec3 recol = tex/max(tex_mean, vec3(.002))*target;
	vec3 c = mix(tex, recol, smoothstep(.45*m, .95*m, l));
	c = mix(c, vec3(lum(c)), .34)*.86;        // decades of sea: paint chalks and dulls
	// Rust starts where paint fails first: welds, bolts and ridges (strong relief in the scan),
	// crevices (its occlusion), box edges and corners, then spreads in patches and runs down.
	float relief = smoothstep(.12, .5, length(t.xy));
	float crevice = 1.-arm.r;
	float edge = 0.;
	if(box_half.x > 0.){
		vec3 d = box_half-abs(p);
		vec3 dn = d + an*100.;                 // ignore the face's own axis
		edge = 1.-smoothstep(0., .22, min(dn.x, min(dn.y, dn.z)));
		edge = max(edge, (1.-smoothstep(0., .55, p.y+box_half.y))*.8);   // the bottom rail sits in water longest
	}
	float run = 0.;
	for(int k=1; k<5; k++){
		vec2 above = uv - vec2(0., float(k)*.045);
		run += smoothstep(.15, .5, length(texture(normal_tex, above).rg*2.-1.))*(1.-float(k)*.2);
	}
	run *= smoothstep(.4, 1., lum(texture(rust_tex, vec2(uv.x*1.3, uv.y*.05)).rgb)/.06);
	// Large, slow variation (tens of metres) decides which regions of a hull are worse, so rust
	// gathers in places instead of spotting the whole surface evenly.
	float field = texture(rust_tex, uv*.035+.31).g/.04;
	float rustline = relief*seams*.5 + crevice*.2 + edge*.85 + run*.25 + (field-1.)*.4 + (seed-.5)*.25;
	float rust = smoothstep(.5, .66, rustline*rusty + rusty*.12);
	// Paint lifts in a band around each rust patch: primer and bare steel show through.
	float peel = smoothstep(.46, .52, rustline*rusty + rusty*.12)*(1.-rust);
	vec3 rc = texture(rust_tex, uv*.8).rgb;
	rc = mix(rc, vec3(lum(rc)), .3)*.62;                     // wet rust is dark, not bright orange
	vec3 primer = vec3(.32, .31, .29);
	c = mix(c, primer, peel*.55);
	c = mix(c, rc, rust);
	// Silt on upward faces, growth in patches everywhere, thicker on top.
	float up = smoothstep(.3, .9, nn.y);
	float patchy = lum(texture(rust_tex, uv*.07+.7).rgb)/.06;
	float settled = up*silt*smoothstep(.7, 1.2, patchy+.3);
	c = mix(c, vec3(.11, .105, .085)*(.7+.5*l/m*.3), settled);
	// Growth clusters: small colonies that gather on upper faces and along seams and rust.
	float tuft = lum(texture(rust_tex, uv*3.1+.2).rgb)/.06;
	float colony = growth*smoothstep(1.25, 1.5, patchy*.7 + .35*up + relief*.25 + rust*.25 + tuft*.25);
	c = mix(c, mix(vec3(.03, .042, .02), vec3(.07, .06, .035), smoothstep(.7, 1.3, tuft)), colony*.85);
	float coat = 1.;
	float height = crust(p+seed*37., max(up, 0.), .45, vec4(growth*1.2, rusty*.6, silt*.35, growth*1.3)*(1.-glass), c, coat);
	c = mix(c, vec3(.004, .006, .008), glass);
	ALBEDO = c;
	AO = arm.r;
	AO_LIGHT_AFFECT = .6;
	ROUGHNESS = mix(mix(mix(arm.g, .38, peel*.6), .93, max(max(rust, settled), colony)), .08, glass);
	METALLIC = peel*.45*(1.-max(settled, colony));
	SPECULAR = mix(.45, .9, glass);
	// Flatten the scan's relief under silt and growth.
	t.xy *= 1.-.7*max(settled, colony);
	vec3 no = normalize(U*t.x + V*t.y + N*max(t.z, .2));
	vec3 nv = normalize((VIEW_MATRIX*MODEL_MATRIX*vec4(no, 0.)).xyz);
	NORMAL = crust_bump(FRONT_FACING ? nv : -nv, VERTEX, height*(1.-glass), .4);
	// The faint light that still reaches this depth from the surface, mostly from above.
	vec3 nw = normalize((MODEL_MATRIX*vec4(no, 0.)).xyz);
	EMISSION = c*downwell*exp(wp.y/16.)*(.3+.7*max(nw.y, 0.));
}
