shader_type canvas_item;
render_mode unshaded;
uniform sampler2D frame : hint_screen_texture, filter_linear, repeat_disable;
uniform float amount;
uniform float beam;
uniform float fault;
uniform float gain = 1.0;
uniform bool tape = true;
uniform float wear = 0.;
uniform bool moving_noise = true;
uniform vec2 lag;
// Extra VHS character for rooms that ask for it (the dive). 0 leaves every other room unchanged.
uniform float vhs = 0.;
uniform float abyss = 0.;
// A better tape for rooms where small things matter (the mirror). 0 leaves every other room unchanged.
uniform float clean = 0.;
// How dark the corners get. The shaft turns it down: there, the corners are what you came to see.
uniform float edge = .88;
// scripts/rooms/seen.gd: how far the picture moved while the shutter was open; soft all over.
uniform vec2 swing = vec2(0.);
uniform float blear = 0.;
uniform vec2 hunt = vec2(0.);
// The lens bends the corners outwards, past the edge of the picture. There is only black there: stay inside.
vec4 take(vec2 at){vec2 rim=3./vec2(textureSize(frame,0));return texture(frame,clamp(at,rim,1.-rim));}
float noise_at(vec2 p){
	vec3 p3=fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));
	p3+=dot(p3,p3.yzx+33.33);
	return fract((p3.x+p3.y)*p3.z);
}
float lum(vec3 v){return dot(v,vec3(.299,.587,.114));}
vec3 seen(vec2 at){
	vec3 c=vec3(0.);
	// Every point starts its row of looks somewhere else, so a fast turn smears instead of showing nine pictures.
	float grain=fract(52.9829189*fract(dot(floor(at*vec2(1280.,720.)),vec2(.06711056,.00583715))));
	for(int i=0;i<12;i++)c+=take(at+swing*((float(i)+grain)/12.-.5)).rgb;
	c/=12.;
	if(blear>0.){
		float far=blear*(.35+2.6*dot(at-.5,at-.5));
		vec3 b=vec3(0.);
		for(int i=0;i<10;i++){
			float a=float(i)*2.39996;
			b+=take(at+vec2(cos(a),sin(a)*1.78)*far*sqrt((float(i)+.5)/10.)).rgb;
		}
		c=mix(c,b/10.,.85);
	}
	return c;
}
void fragment(){
	vec2 d=UV-.5;
	float r=dot(d,d);
	float tick=moving_noise ? floor(TIME*23.976) : 1.;
	float row=noise_at(vec2(floor(UV.y*42.),tick));
	float tear=fault*step(.74,row)*.13*(row-.84);
	vec2 sample_uv=UV-d*abyss*smoothstep(.054,.39,r)*.085;
	vec2 src=sample_uv+d*r*.036+vec2(tear,0.);
	vec3 rgb;
	if(tape){
		// Simulate the camera sensor before compositing any game text.
		vec2 px=1./(mix(vec2(704.,396.),vec2(592.,333.),wear)*(1.+clean));
		vec2 cell=floor(sample_uv/px);
		float line=noise_at(vec2(cell.y,tick));
		vec2 lens=(cell+.5)*px-.5;
		vec2 jitter=(vec2(noise_at(vec2(tick,17.)),noise_at(vec2(6.,tick)))-.5)*px*.37;
		vec2 at=.5+lens*mix(1.,.900+.268*r,amount)+jitter+vec2(tear+px.x*(line-.5)*.5,0.);
		// A cheap sensor is read from the top down: turn quickly, and what stands upright leans.
		at.x+=swing.x*(UV.y-.5)*1.1;
		vec2 out_of=max(abs(at-.5)-.5,vec2(0.));
		float tracking=max(smoothstep(.965,.993,UV.y),vhs*smoothstep(.93,.985,UV.y));
		at.x+=wear*px.x*(.47*sin(UV.y*47.+tick*.24)+tracking*(line-.44)*7.);
		// Time-base error: every line wanders a little, the picture never sits quite still.
		float slow=moving_noise ? TIME : 0.;
		at.x+=vhs*px.x*(1.1*sin(UV.y*7.3+slow*1.9)+.7*sin(UV.y*31.+slow*5.3));
		// A soft tracking bar that rolls down the frame every few seconds.
		float bar_y=fract(slow*.071+.37);
		float bar=vhs*exp(-pow((UV.y-bar_y)*22.,2.));
		at.x+=bar*px.x*(line-.5)*6.;
		vec2 dx=vec2(px.x,0.);
		vec2 dy=vec2(0.,px.y);
		vec2 shift=dx*(1.46+wear*1.22+vhs*1.9)+px*d*(1.6+8.*r);
		vec3 center=take(at).rgb;
		vec3 soft=.32*center+.17*(take(at+dx).rgb+take(at-dx).rgb+
			take(at+dy+lag).rgb+take(at-dy-lag).rgb);
		vec3 early=take(at-shift).rgb;
		vec3 late=take(at+shift+vec2(.01*fault,0.)).rgb;
		// While he turns, or can't focus, the picture is already soft when it reaches the tape.
		float loose=max(clamp(length(swing)*70.,0.,1.),step(.00001,blear));
		if(loose>0.){
			vec3 s=seen(at);
			center=mix(center,s,loose);
			soft=mix(soft,s,loose);
			early=mix(early,s,loose*.85);
			late=mix(late,s,loose*.85);
		}
		// The chroma signal has less horizontal bandwidth than luma.
		vec3 color=.45*soft+.26*early+.29*late;
		float y=lum(soft)*.78+lum(center)*.22;
		rgb=vec3(y)+(color-lum(color))*.74;
		rgb.r+=.23*(late.r-early.r);
		rgb.b+=.29*(early.b-late.b);
		vec3 haze=.25*(take(at+dx*4.).rgb+take(at-dx*4.).rgb+
			take(at+dy*3.).rgb+take(at-dy*3.).rgb);
		rgb+=max(haze-.49,vec3(0.))*(.32+.34*wear);
		rgb=max(vec3(.0),rgb*gain*1.16-.033);
		rgb=rgb*vec3(.94,1.035,1.015)+vec3(.011,.018,.019);
		rgb*=(1.+hunt.x)*vec3(1.+hunt.y,1.,1.-hunt.y);
		rgb*=1.-edge*smoothstep(.086,.41,r);
		// the lens is rounder than the picture: nothing in the last of the corners
		rgb*=1.-smoothstep(0.,.006,out_of.x+out_of.y);
		float grit=noise_at(cell+vec2(tick,tick*37.))-.5;
		float chroma=noise_at(floor(cell/vec2(4.,2.))+tick)-.5;
		rgb+=((.085-.043*smoothstep(.09,.65,y))*grit+.017*(line-.5))*(1.-.62*clean);
		rgb+=vec3(.025,-.008,.029)*chroma*(1.-.62*clean);
		rgb*=1.-.044*mod(cell.y,2.);
		// Sparse horizontal oxide dropouts, no full-screen flashes.
		float dropout=step(.9988-.0042*vhs,line)*step(.77-.12*vhs,noise_at(vec2(floor(cell.x/57.),cell.y+tick)));
		rgb+=.125*dropout;
		// The rolling bar carries its own noise and a slight lift; colour bleeds right on bright edges.
		rgb+=bar*(.11*grit+.025);
		rgb+=vhs*vec3(.035,-.01,-.012)*max(lum(late)-lum(early),0.)*4.;
		rgb=mix(rgb,vec3(lum(rgb)),.12*vhs);
		rgb+=wear*((.039+tracking*.12)*grit+.013*(line-.5));
		rgb=mix(rgb,vec3(lum(rgb))*vec3(.91,1.06,1.01),.19*wear);
	}else{
		rgb=length(swing)+blear>.0001 ? seen(src) : take(src).rgb;
		rgb.r=take(src+vec2(.009*fault,0.)).r;
		rgb*=1.-.79*smoothstep(.09,.44,r);
		rgb=mix(rgb,vec3(lum(rgb)),.14);
	}
	rgb+=beam*vec3(.81,.79,.68)*exp(-16.*r);
	COLOR=vec4(rgb,smoothstep(0.,.16,max(amount,fault)));
}
