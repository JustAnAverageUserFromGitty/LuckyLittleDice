shader_type spatial;
render_mode unshaded,shadows_disabled;
#include "res://scripts/rooms/people_noise.gdshaderinc"
// Cloud, seen from above by the moon. It goes by slowly: they are a long way up.
varying vec3 p;
void vertex(){p=VERTEX;}
void fragment(){
	vec2 q=p.xz*.011+vec2(0.,-TIME*.075);
	float a=n3(vec3(q,1.))*.5+n3(vec3(q*2.3,2.+TIME*.01))*.28+n3(vec3(q*5.1,3.))*.14+n3(vec3(q*11.,4.))*.08;
	float b=n3(vec3(q+vec2(.05,.03),1.))*.5+n3(vec3((q+vec2(.05,.03))*2.3,2.+TIME*.01))*.28+n3(vec3((q+vec2(.05,.03))*5.1,3.))*.14;
	float lit=clamp(.5+(a-b-.04)*3.4,0.,1.);
	vec3 c=mix(vec3(.010,.014,.026),vec3(.105,.125,.175),lit*smoothstep(.30,.62,a));
	// a town, a long way down, where the cloud is thin
	vec2 t=p.xz*.09+vec2(0.,-TIME*.62);
	float lamp=step(.965,n3(vec3(floor(t*5.),7.)))*smoothstep(.40,.28,a);
	c+=vec3(1.,.62,.28)*lamp*.35*smoothstep(500.,60.,length(p.xz));
	ALBEDO=mix(c,vec3(.020,.027,.045),smoothstep(260.,820.,length(p.xz)));
}
