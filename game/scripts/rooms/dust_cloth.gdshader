shader_type spatial;
render_mode unshaded,cull_disabled,shadows_disabled,fog_disabled;
// A dust sheet, seen from under it (f031.gd, the end). Daylight comes through. Somebody stands on the other side, and then lays their face
// against it: brow, sockets, a nose, a chin, and no eyes. Everything is one height field h(), so that the light on it is right.
uniform float near_:hint_range(0,1)=0.;      // the shadow of whoever stands there: 0 far off and soft, 1 close
uniform float push:hint_range(0,1)=0.;       // the face
uniform vec2 face_at=vec2(0.);               // metres, on the sheet
uniform float tilt=0.;
uniform float light=1.;
uniform float sway=0.;
varying vec2 p_;
float bump(vec2 p,vec2 c,vec2 s){vec2 q=(p-c)/s;return exp(-dot(q,q));}
float face(vec2 p){
	p-=face_at;
	float c=cos(tilt),s=sin(tilt);
	p=vec2(c*p.x-s*p.y,s*p.x+c*p.y);
	vec2 q=p/vec2(.074,.108);
	float r=length(q);
	float skull=sqrt(max(0.,1.-r*r))*.055;
	// Round the head it hangs like a tent, and pulls.
	float tent=.050*exp(-pow(max(r-.72,0.)*1.25,1.35));
	float a=atan(p.y,p.x);
	float pulls=.0030*sin(a*7.+1.3+3.*sin(a*2.))*smoothstep(.8,1.25,r)*exp(-(r-1.)*.9);
	float h=max(skull,tent*.94)+.010*smoothstep(1.,.6,r);
	h+=.0085*bump(p,vec2(0.,.036),vec2(.050,.010));                              // brow
	h-=.0165*(bump(p,vec2(-.030,.014),vec2(.017,.013))+bump(p,vec2(.030,.014),vec2(.017,.013)));
	h+=.0170*bump(p,vec2(0.,-.010),vec2(.0085,.024))+.0110*bump(p,vec2(0.,-.024),vec2(.013,.008));
	h+=.0050*(bump(p,vec2(-.042,-.014),vec2(.017,.013))+bump(p,vec2(.042,-.014),vec2(.017,.013)));
	h-=.0060*bump(p,vec2(0.,-.0545),vec2(.024,.0045));                            // where a mouth would be
	h+=.0045*bump(p,vec2(0.,-.046),vec2(.018,.005))+.0050*bump(p,vec2(0.,-.063),vec2(.016,.006));
	h+=.0085*bump(p,vec2(0.,-.088),vec2(.020,.013));
	return h+pulls;
}
float hangs(vec2 p){
	return .0045*sin(p.x*21.+1.6*sin(p.y*3.1+.4)+sway*2.)+.0022*sin(p.x*47.+p.y*5.)+.0030*sin(p.y*6.+p.x*9.+sway*3.);
}
float h(vec2 p){return hangs(p)*(1.-.75*push*exp(-dot(p-face_at,p-face_at)*40.))+face(p)*push;}
void vertex(){
	p_=VERTEX.xy;
	VERTEX.z+=h(p_);                          // towards him
}
void fragment(){
	float e=.0016;
	vec2 g=vec2(h(p_+vec2(e,0.))-h(p_-vec2(e,0.)),h(p_+vec2(0.,e))-h(p_-vec2(0.,e)))/(2.*e);
	vec3 n=normalize(vec3(-g,1.));
	float d=dot(n,normalize(vec3(-.55,.72,.42)));
	float weave=.94+.03*sin(p_.x*5200.)+.03*sin(p_.y*5200.);
	float thread=.965+.035*sin(p_.x*830.+4.*sin(p_.y*37.))*sin(p_.y*610.);
	vec3 col=vec3(.86,.82,.72)*weave*thread*(.52+.50*clamp(d,-.6,1.));
	// whoever stands behind it, against the window
	vec2 q=p_-face_at;
	float soft=mix(.115,.026,near_);
	float head=smoothstep(1.+soft*6.,1.-soft*4.,length((q-vec2(0.,.004))/vec2(.088,.124)));
	float neck=smoothstep(soft*.9,-soft*.6,abs(q.x)-.046)*smoothstep(.02,-.06,q.y+.08);
	vec2 s=vec2(abs(q.x)/.255,(q.y+.36)/.225);
	float body=smoothstep(1.+soft*3.,1.-soft*2.,pow(pow(abs(s.x),2.6)+pow(abs(s.y),2.6),1./2.6))+smoothstep(soft,-soft,q.y+.36)*smoothstep(.255+soft,.255-soft,abs(q.x));
	float dark=clamp(max(head,max(neck,min(body,1.))),0.,1.)*smoothstep(0.,.35,near_);
	col*=mix(1.,mix(.60,.30,near_),dark);
	col*=1.-.30*push*smoothstep(.0,-.02,g.y*.02);
	col*=1.-.55*push*smoothstep(.02,.055,face(p_))*(1.-clamp(d+.25,0.,1.));
	ALBEDO=pow(col,vec3(1.9))*light;
}
