extends Node3D
## The living things of the dive, smallest first: herring under the boat, moon jellies beside the
## wreck, shoals round the rig, a blue whale that overtakes the diver, a jellyfish the size of a
## house, a coiled siphonophore, and tuna circling the stone giant's head like flies.
## Shapes are lofted from measured proportions; swimming is done in shaders, so hundreds of
## animals cost one draw each. Fish beat sideways, whales beat up and down.
const CALL := preload("res://assets/m032/pacific.wav")
var whale := Node3D.new()
var whale_s := -1.               # seconds since the whale began its pass, -1 before it
var voice := AudioStreamPlayer3D.new()

## A body along +X from cross-sections [x, half width, top, bottom]; rings are ellipses.
static func loft(cuts: Array, seg := 16) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for c in cuts:
		for j in seg:
			var a := TAU*j/seg
			var y: float = (c[2] if sin(a) > 0. else -c[3])*absf(sin(a))
			st.add_vertex(Vector3(c[0], y, cos(a)*c[1]))
	for k in cuts.size()-1:
		for j in seg:
			var a := k*seg+j
			var b := k*seg+(j+1)%seg
			for i in [a, b, a+seg, b, b+seg, a+seg]: st.add_index(i)
	st.generate_normals()
	return st.commit()

## Adds a flat, thin-edged fin: root edge p0..p1, outline points out to the tip.
static func _fin(st: SurfaceTool, outline: Array, thick: Vector3):
	var mid := Vector3.ZERO
	for p in outline: mid += p
	mid /= outline.size()
	for side in [1., -1.]:
		for k in outline.size():
			var a: Vector3 = outline[k]
			var b: Vector3 = outline[(k+1)%outline.size()]
			var tri := [mid+thick*side, a, b] if side > 0 else [mid+thick*side, b, a]
			for v in tri: st.add_vertex(v)

static func _curve(points: Array, n := 22) -> Array:
	# Catmull-Rom through cross-sections, so outlines are curves and not facets.
	var out := []
	for k in n+1:
		var t := float(k)/n*(points.size()-1)
		var i := mini(int(t), points.size()-2)
		var u := t-i
		var p := [points[maxi(i-1,0)], points[i], points[i+1], points[mini(i+2,points.size()-1)]]
		var c := []
		for q in 4:
			c.append(maxf(.5*(2.*p[1][q]+(p[2][q]-p[0][q])*u+(2.*p[0][q]-5.*p[1][q]+4.*p[2][q]-p[3][q])*u*u+(3.*p[1][q]-p[0][q]-3.*p[2][q]+p[3][q])*u*u*u), .0005 if q else -1e9))
		out.append(c)
	return out

static func fish_mesh() -> ArrayMesh:
	var mesh := loft(_curve([[.5,.004,.004,.004],[.44,.03,.034,.034],[.3,.055,.075,.08],[.1,.062,.1,.108],[-.12,.045,.082,.085],[-.3,.02,.038,.038],[-.38,.008,.02,.02]], 12), 10)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_fin(st, [Vector3(-.36,.015,0),Vector3(-.53,.15,0),Vector3(-.43,0,0),Vector3(-.53,-.15,0),Vector3(-.36,-.015,0)], Vector3(0,0,.004))
	_fin(st, [Vector3(.08,.095,0),Vector3(-.02,.165,0),Vector3(-.1,.075,0)], Vector3(0,0,.003))
	_fin(st, [Vector3(-.08,-.08,0),Vector3(-.17,-.14,0),Vector3(-.2,-.055,0)], Vector3(0,0,.003))
	for s in [-1.,1.]: _fin(st, [Vector3(.2,-.03,s*.055),Vector3(.06,-.07,s*.12),Vector3(.1,-.05,s*.06)], Vector3(0,.003,0))
	st.generate_normals()
	return st.commit(mesh)

## A whitetip reef shark: slim, blunt snout, two dorsal fins, long upper tail lobe.
static func shark_mesh() -> ArrayMesh:
	var mesh := loft(_curve([[.5,.016,.01,.012],[.475,.036,.02,.024],[.4,.05,.036,.036],[.28,.058,.05,.05],[.12,.055,.056,.054],[-.06,.044,.048,.044],[-.22,.026,.032,.028],[-.35,.012,.017,.016],[-.4,.008,.013,.012]], 22), 16)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_fin(st, [Vector3(.12,.048,0),Vector3(.06,.105,0),Vector3(.005,.158,0),Vector3(-.005,.12,0),Vector3(.0,.045,0)], Vector3(0,0,.005))
	_fin(st, [Vector3(-.19,.03,0),Vector3(-.235,.072,0),Vector3(-.27,.085,0),Vector3(-.262,.024,0)], Vector3(0,0,.004))
	_fin(st, [Vector3(-.385,.012,0),Vector3(-.45,.055,0),Vector3(-.55,.115,0),Vector3(-.515,.05,0),Vector3(-.46,.005,0),Vector3(-.48,-.045,0),Vector3(-.43,-.03,0),Vector3(-.39,-.012,0)], Vector3(0,0,.005))
	_fin(st, [Vector3(-.2,-.024,0),Vector3(-.25,-.058,0),Vector3(-.262,-.018,0)], Vector3(0,0,.003))
	for s in [-1.,1.]:
		_fin(st, [Vector3(.2,-.028,s*.05),Vector3(.12,-.05,s*.125),Vector3(.05,-.062,s*.175),Vector3(.065,-.045,s*.1),Vector3(.1,-.032,s*.05)], Vector3(0,.005,0))
		_fin(st, [Vector3(-.06,-.035,s*.03),Vector3(-.12,-.052,s*.07),Vector3(-.125,-.034,s*.025)], Vector3(0,.003,0))
	st.generate_normals()
	return st.commit(mesh)

## A manta, wingspan 1 along Z: swept wings, head fins, whip tail.
static func manta_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 26
	var grid := func(i: int, j: int, top: float) -> Vector3:
		var z := -.5+float(i)/n
		var a := absf(z)*2.
		var lead := .24-.20*a-.22*pow(a,3.)+.03*exp(-a*a*60.)
		var trail := -.2+.06*a-.02*pow(a,3.)+.1*smoothstep(.0,.3,a)*(1.-a)
		trail = lerpf(trail, lead-.005, pow(a,9.))
		var u := float(j)/8.
		var thick := .052*pow(maxf(1.-a,0.),1.15)*pow(maxf(sin(PI*pow(u,.65)),0.),.8)+.0012
		return Vector3(lerpf(lead,trail,u), thick*top, z)
	for top in [1.,-1.]:
		for i in n:
			for j in 8:
				var q := [grid.call(i,j,top),grid.call(i+1,j,top),grid.call(i+1,j+1,top),grid.call(i,j+1,top)]
				for k in ([0,1,2,0,2,3] if top > 0 else [0,2,1,0,3,2]): st.add_vertex(q[k])
	for s in [-1.,1.]: _fin(st, [Vector3(.23,.0,s*.085),Vector3(.33,-.02,s*.075),Vector3(.325,-.03,s*.055),Vector3(.23,-.01,s*.06)], Vector3(0,.004,0))
	_fin(st, [Vector3(-.17,.006,.006),Vector3(-.62,0,0),Vector3(-.17,.006,-.006)], Vector3(0,.004,0))
	st.index()
	st.generate_normals()
	return st.commit()

static func oar_mesh() -> ArrayMesh:
	var cuts := []
	for k in 61:
		var u := float(k)/60.
		var w := sin(PI*clampf(.08+u*.9,0.,1.))
		cuts.append([.5-u, .0045*w+.0004, .021*pow(w,.5)+.0005, .016*pow(w,.5)+.0005])
	return loft(cuts, 8)

## A blue whale, length 1, nose at +X: a flat U-shaped head a quarter of the body, the deepest
## point just behind the flippers, a long tapering tail stock, a tiny far-back dorsal fin and
## flukes a quarter of the body wide.
static func whale_mesh() -> ArrayMesh:
	var mesh := loft(_curve([[.5,.003,.003,.003],[.485,.022,.012,.016],[.44,.045,.022,.036],[.37,.058,.034,.056],[.28,.064,.046,.07],[.17,.067,.054,.074],[.04,.063,.055,.066],[-.1,.052,.048,.052],[-.24,.033,.036,.038],[-.36,.014,.025,.026],[-.44,.006,.013,.013],[-.465,.003,.006,.006]], 40), 24)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for s in [-1.,1.]:
		_fin(st, [Vector3(-.425,0,0),Vector3(-.437,0,s*.03),Vector3(-.468,.002,s*.075),Vector3(-.505,.004,s*.122),Vector3(-.492,.003,s*.085),Vector3(-.478,.002,s*.04),Vector3(-.472,.001,0)], Vector3(0,.0045,0))
		_fin(st, [Vector3(.245,-.04,s*.058),Vector3(.2,-.062,s*.095),Vector3(.13,-.085,s*.13),Vector3(.085,-.09,s*.138),Vector3(.12,-.078,s*.112),Vector3(.185,-.05,s*.062)], Vector3(0,.006,0))
	_fin(st, [Vector3(-.235,.034,0),Vector3(-.268,.054,0),Vector3(-.285,.03,0)], Vector3(0,0,.002))
	st.generate_normals()
	return st.commit(mesh)

static func _paint(code: String, values := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = code
	for k in values: m.set_shader_parameter(k, values[k])
	return m

const SWIM := """
shader_type spatial;
render_mode cull_disabled;
uniform float size = .3;
uniform float speed = 1.;
uniform vec3 stretch = vec3(1.);
uniform int kind = 0;
varying vec3 q;
void vertex(){
	// custom: start angle, ring radius, height, seed
	float seed = INSTANCE_CUSTOM.w;
	float r = INSTANCE_CUSTOM.y*(1.+.08*sin(TIME*.13+seed*40.));
	float a = INSTANCE_CUSTOM.x+TIME*speed/max(INSTANCE_CUSTOM.y, 1.)*(.85+.3*fract(seed*7.3));
	vec3 at = vec3(cos(a)*r, INSTANCE_CUSTOM.z+sin(TIME*.21+seed*25.+a*2.)*r*.06, sin(a)*r)*stretch;
	vec3 f = normalize(vec3(-sin(a), .08*cos(TIME*.21+seed*25.), cos(a))*stretch);
	vec3 side = normalize(cross(f, vec3(0., 1., 0.)));
	vec3 up = cross(side, f);
	q = VERTEX;
	float s = size*(.7+.6*fract(seed*3.1));
	vec3 v = VERTEX;
	float bend = 1.-smoothstep(-.55, .35, v.x);
	float beat = TIME*speed*6.5/max(size, .25)*.35+seed*60.;
	if(kind == 2){
		// Wings: a slow travelling beat, strongest at the tips.
		float w = v.z*v.z*4.;
		v.y += w*(.34*sin(TIME*1.05+seed*60.-abs(v.z)*1.6)+.04);
	}else if(kind == 3) v.z += .022*sin(TIME*1.6-v.x*26.+seed*9.)*(1.-smoothstep(.3, .5, v.x))+.05*sin(TIME*.35+v.x*6.);
	else v.z += bend*bend*(kind == 1 ? .085 : .11)*sin(beat+v.x*(kind == 1 ? 7. : 5.));
	mat3 m = mat3(f, up, side);
	VERTEX = at+m*(v*s);
	NORMAL = m*NORMAL;
}
void fragment(){
	if(kind == 1){
		// Whitetip reef shark: grey-brown, pale below, white tips on the dorsal and tail, gill slits.
		float above = smoothstep(-.03, .02, q.y);
		ALBEDO = mix(vec3(.46, .47, .45), vec3(.115, .12, .115), above);
		float tip = max(smoothstep(.142, .155, q.y)*step(-.2, q.x), smoothstep(.085, .10, q.y)*step(q.x, -.38));
		ALBEDO = mix(ALBEDO, vec3(.75), tip);
		float gill = (1.-smoothstep(.0015, .0035, abs(fract((q.x-.2)*55.)-.5)/55.))*step(.2, q.x)*step(q.x, .285)*step(abs(q.y+.01), .028);
		ALBEDO *= 1.-.7*gill;
		ALBEDO = mix(ALBEDO, vec3(.01), 1.-smoothstep(.0055, .008, length(q.xy-vec2(.418, .008))));
		ROUGHNESS = .5;
	}else if(kind == 2){
		// Manta: black above with pale shoulder bars, white underneath.
		float top = step(0., q.y);
		ALBEDO = mix(vec3(.5, .52, .51), vec3(.018, .022, .026)+vec3(.3)*(1.-smoothstep(0., .035, abs(q.x-.17-abs(q.z)*.25)))*step(abs(q.z), .22), top);
		ROUGHNESS = .55;
	}else if(kind == 3){
		// Oarfish: silver ribbon with dark bars and a red crest along the whole back.
		ALBEDO = mix(vec3(.5, .55, .58)*(.75+.25*sin(q.x*150.)), vec3(.5, .03, .02), smoothstep(.018, .021, q.y));
		METALLIC = .3;
		ROUGHNESS = .3;
	}else{
	// Dark barred back, bright silver flank, pale belly: countershading.
	float back = smoothstep(.0, .05, q.y);
	float bars = smoothstep(.1, .5, sin(q.x*70.+sin(q.y*60.)*1.5))*back;
	ALBEDO = mix(vec3(.42, .5, .52), vec3(.03, .07, .085), back*(.75+.25*bars));
	float eye = length(q.xy-vec2(.4, .012));
	ALBEDO = mix(ALBEDO, vec3(.005), 1.-smoothstep(.009, .013, eye));
	METALLIC = .35*(1.-back);
	ROUGHNESS = .38;
	if(kind == 4){
		// Lanternfish: almost black, with rows of cold light along the belly.
		ALBEDO *= .2;
		float row = (1.-smoothstep(.004, .012, length(vec2(fract(q.x*14.)-.5, (q.y+.045)*14.)/14.)))*step(-.3, q.x)*step(q.x, .35);
		EMISSION = vec3(.12, .55, .9)*row*2.2;
	}
	}
}
"""
func shoal(parent: Node, at: Vector3, n: int, size: float, speed: float, near: float, wide: float, high: float, stretch := Vector3.ONE, kind := 0) -> MultiMeshInstance3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(at)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = [fish_mesh, shark_mesh, manta_mesh, oar_mesh, fish_mesh][kind].call()
	mm.instance_count = n
	for i in n:
		# Fish keep together in clumps with ragged gaps, never an even ring.
		var clump := rng.randi_range(0, 4)
		mm.set_instance_transform(i, Transform3D.IDENTITY)
		mm.set_instance_custom_data(i, Color(clump*1.31+rng.randfn(0., .42), lerpf(near, wide, clampf(.5+rng.randfn(0., .22), 0., 1.)), rng.randfn(0., .4)*high+sin(clump*2.4)*high*.4, rng.randf()))
	var inst := MultiMeshInstance3D.new()
	inst.multimesh = mm
	inst.material_override = _paint(SWIM, {"size": size, "speed": speed, "stretch": stretch, "kind": kind})
	inst.custom_aabb = AABB(Vector3(-wide,-high*2.-wide*.1,-wide)*1.5, Vector3(wide*2,high*4.+wide*.2,wide*2)*1.5)
	inst.position = at
	if near < 30.: inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(inst)
	return inst

const JELLY := """
shader_type spatial;
render_mode cull_disabled, blend_mix, depth_draw_never, shadows_disabled;
uniform float glow = .02;
uniform float rate = 1.;
uniform vec3 tint = vec3(.55, .75, .85);
varying vec3 q;
varying float ph;
void vertex(){
	q = VERTEX;
	ph = INSTANCE_CUSTOM.x*6.28;
	float beat = sin(TIME*1.7*rate+ph);
	float squeeze = .5+.5*beat;
	if(q.y > -.12) VERTEX.xz *= 1.-.17*squeeze*(1.-smoothstep(-.1, .42, q.y));
	else {
		// Arms and tentacles trail behind the beat.
		float d = -q.y-.1;
		VERTEX.xz *= .9+.1*sin(TIME*1.7*rate+ph-d*2.5);
		VERTEX.x += d*d*.05*sin(TIME*.5*rate+ph+d*2.2+q.z*6.);
		VERTEX.z += d*d*.05*cos(TIME*.43*rate+ph+d*1.9+q.x*6.);
	}
	VERTEX.y += .07*sin(TIME*1.7*rate+ph-1.2);
}
void fragment(){
	float edge = pow(1.-abs(dot(normalize(NORMAL), VIEW)), 1.6);
	float r = length(q.xz), a = atan(q.z, q.x);
	float veins = smoothstep(.75, 1., abs(cos(a*8.)))*smoothstep(.12, .45, r);
	float organs = (1.-smoothstep(.03, .07, abs(length(abs(q.xz)-vec2(.14))-.085)))*step(-.05, q.y);
	bool bell = q.y > -.12;
	ALBEDO = tint*(.5+.5*edge)+vec3(.25, .1, .16)*organs;
	ALPHA = bell ? clamp(.09+.6*edge+.16*veins+.4*organs, 0., .85) : .3*smoothstep(-3.4, -.4, q.y);
	EMISSION = tint*glow*(edge+veins*.6+organs);
	ROUGHNESS = .3;
	NORMAL = FRONT_FACING ? NORMAL : -NORMAL;
}
"""
static func jelly_mesh(arms := 26, trail := 1.6, thread := .012) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var seg := 40
	var prof := []
	for k in 13:
		var u := float(k)/12.*1.72
		prof.append(Vector2(.5*sin(minf(u,PI/2))*(1. if u < PI/2 else 1.-.18*(u-PI/2)*6.), .36*cos(u)+(.0 if u < PI/2 else -.02)))
	for k in prof.size()-1:
		for j in seg:
			var a := TAU*j/seg
			var b := TAU*(j+1)/seg
			var v := func(p: Vector2, t: float): return Vector3(cos(t)*p.x, p.y, sin(t)*p.x)
			for w in [v.call(prof[k],a),v.call(prof[k+1],b),v.call(prof[k+1],a),v.call(prof[k],a),v.call(prof[k],b),v.call(prof[k+1],b)]: st.add_vertex(w)
	for k in arms+4:
		var inner := k >= arms
		var t := TAU*k/float(arms) if not inner else TAU*(k-arms)/4.+.4
		var r := .455 if not inner else .09
		var wide := thread if not inner else .075
		var long := trail*(.7+.5*fmod(k*.618,1.)) if not inner else trail*.75
		var dir := Vector3(-sin(t),0,cos(t))
		for s in 10:
			var a := float(s)/10.
			var b := float(s+1)/10.
			var pa := Vector3(cos(t)*r,-.12-a*long,sin(t)*r)
			var pb := Vector3(cos(t)*r,-.12-b*long,sin(t)*r)
			if inner:
				pa += dir.cross(Vector3.UP)*.05*sin(a*16.+k)
				pb += dir.cross(Vector3.UP)*.05*sin(b*16.+k)
			var wa := dir*wide*(1.-.8*a)
			var wb := dir*wide*(1.-.8*b)
			for w in [pa-wa,pb-wb,pb+wb,pa-wa,pb+wb,pa+wa]: st.add_vertex(w)
	st.index()
	st.generate_normals()
	return st.commit()

func jellies(parent: Node, spots: Array, mesh: Mesh, glow: float, rate: float, tint := Vector3(.55,.75,.85)) -> Node3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = spots.size()
	for i in spots.size():
		mm.set_instance_transform(i, spots[i])
		mm.set_instance_custom_data(i, Color(fmod(i*.618,1.),0,0))
	var inst := MultiMeshInstance3D.new()
	inst.multimesh = mm
	inst.material_override = _paint(JELLY, {"glow": glow, "rate": rate, "tint": tint})
	inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	inst.extra_cull_margin = 20.
	parent.add_child(inst)
	return inst

## A siphonophore coiled to feed, as filmed off Western Australia in 2020 (outer ring about 47 m):
## one animal made of thousands of linked bodies. Here the coil is 90 m across.
func _coil(at: Vector3):
	var bead := SphereMesh.new()
	bead.radius = .34
	bead.height = .95
	bead.radial_segments = 8
	bead.rings = 4
	var spots := []
	var a := 1.2
	while a < TAU*4.6:
		var r := 3.2+a*1.46
		var p := Vector3(cos(a)*r, sin(a)*r*.92, sin(a*2.3)*2.2+a*.25)
		var turn := Basis.from_euler(Vector3(sin(a*31.)*.9, a*7., cos(a*23.)*.9))
		for k in 3: spots.append(Transform3D(turn.rotated(Vector3.BACK, k*2.1).scaled(Vector3.ONE*(.55+.5*fmod(a*13.7+k*.31,1.))), p+Vector3(sin(a*47.+k*2.1)*.4, cos(a*39.+k*2.1)*.4, sin(a*29.+k)*.35)))
		a += .42/r
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = bead
	mm.instance_count = spots.size()
	for i in spots.size(): mm.set_instance_transform(i, spots[i])
	var inst := MultiMeshInstance3D.new()
	inst.name = "coil"
	inst.multimesh = mm
	inst.material_override = _paint("""
shader_type spatial;
render_mode world_vertex_coords;
varying vec3 w;
void vertex(){
	w = VERTEX;
	VERTEX += vec3(sin(TIME*.21+w.y*.09), .7*sin(TIME*.17+w.x*.08), 1.6*sin(TIME*.13+w.x*.05+w.y*.04))*.9;
}
void fragment(){
	float wave = pow(.5+.5*sin(w.x*.12-w.y*.15-TIME*.55), 10.);
	ALBEDO = vec3(.62, .72, .74);
	EMISSION = vec3(.1, .34, .5)*(.05+.5*wave);
	ROUGHNESS = .35;
}
""")
	inst.position = at
	inst.rotation = Vector3(.12, .75, 0)
	inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(inst)
	coil = inst

var rock := MeshInstance3D.new()
var reef := Node3D.new()        # the pinnacle with everything growing and lying on it
var coil: Node3D
var giant_jelly: Node3D
var rig_fish: Node3D
var far_fish: Node3D
var reef_sharks: Node3D
## A drowned pinnacle beside the line, its flat top crusted with coral: the last ordinary place.
func _reef(at: Vector3, rest: Callable):
	var noise := FastNoiseLite.new()
	noise.frequency = .09
	noise.fractal_octaves = 5
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows := 90
	var seg := 110
	var spot := func(k: float, j: float) -> Vector3:
		var a := TAU*j/seg
		var u := k/rows
		var r: float = 7.2*sin(minf(u*9.,PI/2)) + 15.*pow(maxf(0.,u-.1),.75)
		var y := -75.*pow(maxf(0.,u-.1)/.9,1.25)-1.2*smoothstep(.06,.14,u)
		var p := Vector3(cos(a)*r, y, sin(a)*r)
		var d := noise.get_noise_3dv(p*1.1)*3.4+absf(noise.get_noise_3dv(p*3.+Vector3(40,0,0)))*2.2
		var out := d*smoothstep(.02,.16,u)
		return p+Vector3(cos(a)*out, d*.55, sin(a)*out)
	var known := []                       # every point once, not once for each triangle on it
	for k in rows+1:
		for j in seg: known.append(spot.call(float(k), float(j)))
		if k%20==19: await rest.call()
	for k in rows:
		for j in seg:
			for w in [[k,j],[k,j+1],[k+1,j+1],[k,j],[k+1,j+1],[k+1,j]]: st.add_vertex(known[w[0]*seg+w[1]%seg])
	await rest.call()
	st.index()
	st.generate_normals()
	await rest.call()
	rock.mesh = st.commit()
	rock.position = at
	add_child(reef)
	reef.add_child(rock)
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	var dome := SphereMesh.new()
	dome.radius = .5
	dome.height = .8
	dome.radial_segments = 24
	dome.rings = 12
	var finger := CapsuleMesh.new()
	finger.radius = .035
	finger.height = .5
	finger.radial_segments = 7
	finger.rings = 3
	var heads := []
	var twigs := []
	for i in 260:
		var k := rng.randf_range(1.,17.)
		var p: Vector3 = spot.call(k, rng.randf()*seg)
		if rng.randf() < .55: heads.append(Transform3D(Basis.from_euler(Vector3(rng.randfn(0,.2),rng.randf()*6.,rng.randfn(0,.2))).scaled(Vector3(1,.75,1)*(.25+1.5*pow(rng.randf(),2.5))), p))
		else:
			for q in rng.randi_range(9,20): twigs.append(Transform3D(Basis.from_euler(Vector3(rng.randfn(0,.55),rng.randf()*6.,rng.randfn(0,.55))).scaled(Vector3.ONE*rng.randf_range(.6,1.5)), p+Vector3(rng.randfn(0,.22),.18,rng.randfn(0,.22))))
	for job in [[dome,heads,0],[finger,twigs,1]]:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = job[0]
		mm.instance_count = job[1].size()
		for i in job[1].size():
			mm.set_instance_transform(i, job[1][i])
			mm.set_instance_custom_data(i, Color(fmod(floorf(i/(1. if job[2]==0 else 14.))*.618,1.),0,0))
		var inst := MultiMeshInstance3D.new()
		inst.multimesh = mm
		inst.position = at
		inst.material_override = _paint("""
shader_type spatial;
uniform int branch = 0;
varying vec3 q;
varying float s;
float maze(vec3 p){ return sin(p.x*34.+4.*sin(p.z*11.+s*9.))*sin(p.z*31.+4.*sin(p.y*13.)); }
void vertex(){
	q = VERTEX;
	s = INSTANCE_CUSTOM.x;
	if(branch == 0) VERTEX += NORMAL*(.05*sin(q.x*7.+s*20.)*sin(q.z*6.));
}
void fragment(){
	vec3 c = s < .3 ? vec3(.14, .10, .04) : (s < .55 ? vec3(.075, .07, .045) : (s < .78 ? vec3(.11, .065, .09) : vec3(.15, .085, .055)));
	float m = sin(q.x*34.+4.*sin(q.z*11.+s*9.))*sin(q.z*31.+4.*sin(q.y*13.));
	ALBEDO = branch == 0 ? c*(.5+.6*smoothstep(-.3, .4, m)) : mix(c*.8, vec3(.3, .29, .25), smoothstep(.17, .27, q.y)*.6);
	ROUGHNESS = .85;
}
""", {"branch": job[2]})
		reef.add_child(inst)

func build(rest: Callable):
	var rng := RandomNumberGenerator.new()
	rng.seed = 40
	# Moon jellies thicken beside the ship, on the open side of the line, then thin out.
	var small := []
	for i in 70:
		var u := rng.randf()
		var base := Vector3(lerpf(-6.,-16.,u), lerpf(-34.,-76.,u), lerpf(-66.,-260.,u))
		small.append(Transform3D(Basis.from_euler(Vector3(rng.randfn(0,.3),rng.randf()*6.,rng.randfn(0,.3))).scaled(Vector3.ONE*rng.randf_range(.35,1.1)), base+Vector3(-rng.randf_range(2.5,34.),rng.randfn(0.,9.),rng.randfn(0.,6.))))
	jellies(self, small, jelly_mesh(), .03, 1.)
	# And then one of them is the size of a house.
	giant_jelly = jellies(self, [Transform3D(Basis.from_euler(Vector3(.16,0,-.1)).scaled(Vector3.ONE*34.), Vector3(46,-88,-398))], jelly_mesh(90,2.3,.0028), .05, .16, Vector3(.75,.62,.6))
	rig_fish = shoal(self, Vector3(-62,-84,-430), 900, .5, 1.5, 24., 44., 15.)
	far_fish = shoal(self, Vector3(-6,-112,-880), 1700, 3.4, 7., 145., 225., 42., Vector3(1.15,1,.95))
	await rest.call()
	_coil(Vector3(-118,-128,-520))
	await rest.call()
	await _reef(Vector3(1,-91,-318), rest)
	await rest.call()
	reef_sharks = shoal(self, Vector3(1,-87.5,-318), 5, 2., .75, 6.5, 12.5, 1.4, Vector3.ONE, 1)
	shoal(self, Vector3(-30,-58,-150), 3, 5.2, 1.5, 12., 24., 4., Vector3.ONE, 2)
	shoal(self, Vector3(-38,-97,-372), 1, 13., .5, 9., 11., .1, Vector3.ONE, 3)
	shoal(self, Vector3(-2,-166,-566), 420, .16, .5, 4., 17., 9., Vector3.ONE, 4)
	await rest.call()
	add_child(whale)
	var body := MeshInstance3D.new()
	body.mesh = whale_mesh()
	body.scale = Vector3.ONE*62.
	body.extra_cull_margin = 20.
	body.material_override = whale_skin()
	whale.add_child(body)
	whale.hide()
	voice.stream = CALL
	voice.bus = "Fx"
	voice.unit_size = 60.
	voice.max_distance = 600.
	whale.add_child(voice)

static func whale_skin() -> ShaderMaterial:
	return _paint("""
shader_type spatial;
render_mode cull_disabled;
#include "res://scripts/rooms/dive/crust.gdshaderinc"
varying vec3 q;
uniform sampler2D grain : source_color, repeat_enable, filter_linear_mipmap;
void vertex(){
	q = VERTEX;
	// The whole back half flexes: slow power stroke up and down, one beat in about eight seconds.
	float b = (1.-smoothstep(-.5, .15, q.x));
	VERTEX.y += b*b*.065*sin(TIME*.78+q.x*3.2);
}
void fragment(){
	float m = texture(grain, q.xy*vec2(9., 14.)).g/.16;
	float m2 = texture(grain, q.xz*vec2(31., 40.)+.3).g/.16;
	// Mottled slate blue, the pattern that names each whale.
	vec3 c = mix(vec3(.03, .05, .065), vec3(.27, .33, .35), smoothstep(.72, 1.28, m*.5+m2*.5));
	// Throat grooves from the chin to the navel, only underneath.
	float throat = (1.-smoothstep(-.03, -.008, q.y))*smoothstep(-.02, .06, q.x)*(1.-smoothstep(.46, .49, q.x));
	float cut = (1.-smoothstep(.0, .25, abs(fract(atan(q.z, -q.y)*11.)-.5)*2.));
	c *= 1.-.65*cut*throat;
	// Mouth line and a small dark eye just above its corner.
	float lip = abs(q.y-(-.004-.03*(1.-smoothstep(.3, .42, q.x))));
	c *= 1.-.7*(1.-smoothstep(.0006, .0022, lip))*smoothstep(.295, .31, q.x);
	c *= smoothstep(.0035, .0055, length(q.xy-vec2(.287, -.026)));
	// Old scratches all over, and colonies of barnacles on the chin, flippers and back.
	float scratch = 1.-smoothstep(0., .02, abs(cf(vec3(q.x*40.+q.y*90., q.y*30., q.z*60.))-.5));
	c = mix(c, vec3(.40, .43, .42), scratch*.3);
	float rough = .5;
	float height = crust(q*62., clamp(q.y*20., 0., 1.), .55, vec4(.35, 0., .3, 1.1), c, rough);
	ALBEDO = c;
	ROUGHNESS = rough;
	NORMAL = crust_bump(NORMAL, VERTEX, height*.7, 1.);
}
""", {"grain": preload("res://assets/dive/stone_diff.jpg"), "crust_noise": preload("res://scripts/rooms/dive/crust.gd").noise()})

## The whale comes from behind on the open side, draws level 24 m away, and goes on ahead, bearing
## off into the blue before the rig. Sixty-two metres pass in about twelve seconds of looking.
func pass_by(level: float):
	if whale_s >= 0.: return
	whale_s = 0.
	whale.show()
	voice.volume_db = linear_to_db(maxf(level, .0001))+2.
	voice.play()

static func whale_at(s: float) -> Vector3:
	var m := s*4.6
	var off := maxf(0., m-190.)
	return Vector3(-58.-off*off*.0035, -70.-m*.045+3.*sin(m*.02), -75.-m*(1.-.0)+off*off*.0012)

func step(dt: float):
	if whale_s < 0. or not whale.visible: return
	whale_s += dt
	var at := whale_at(whale_s)
	var f := (whale_at(whale_s+.5)-at).normalized()
	var side := f.cross(Vector3.UP).normalized()
	whale.transform = Transform3D(Basis(f, side.cross(f), side).rotated(f, .06*sin(whale_s*.3)), at)
	if whale_s > 100.: whale.hide()
