extends Node3D
## The Marco Polo mannequin: an original figure built in code. The front is -Z and the feet are at 0.
## pose(u, side, hurry) moves it: u is 0 to 1 through one heavy step.

const CLOTH := preload("res://scripts/rooms/clown_cloth.gdshader")
const WORN := preload("res://scripts/rooms/clown_worn.gdshader")
const FACE := preload("res://scripts/rooms/clown_face.gdshader")

var body := Node3D.new()
var head := Node3D.new()
var arms: Array = []
var legs: Array = []
var eyes: Array = []
var dice := RandomNumberGenerator.new()

const HIP := .105
const THIGH := .43
const SHIN := .425
const AHEAD := .21               # the new foot lands this far in front of where the body stops
var soles: Array = []            # where each foot stands, in the parent's space
var _placed := false
var _was := Vector3.ZERO
var _speed := Vector3.ZERO
var _u := 1.0
var _side := 0
var _hang := [Vector2.ZERO,Vector2.ZERO]
var _swinging := [Vector2.ZERO,Vector2.ZERO]
var _nod := Vector3.ZERO
var _nodding := Vector3.ZERO
var _found := Vector2.ZERO
var _seen := false

func _ready() -> void:
	dice.seed = 34
	add_child(body)
	body.position.y = .98
	_body()
	_head()
	for s in [-1,1]:
		_arm(s)
		_leg(s)
	pose(1,1,0)

func _mat(tone: String, rough := .4) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(tone)
	m.roughness = rough
	return m

## Cloth, paper and hair that has been dirty for a long time.
func _worn(tone: String, blood: float, size := 24.0, matte := .7) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = WORN
	m.set_shader_parameter("tone",Color(tone))
	m.set_shader_parameter("blood",blood)
	m.set_shader_parameter("size",size)
	m.set_shader_parameter("matte",matte)
	return m

func _cloth(halves := 1.0, flip := false, dry := -9.0, soaked := -10.0) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = CLOTH
	m.set_shader_parameter("halves",halves)
	m.set_shader_parameter("dry_at",dry)
	m.set_shader_parameter("soaked_at",soaked)
	if flip:
		m.set_shader_parameter("left_tone",Color("786640"))
	return m

func _part(mesh: Mesh, material: Material, parent: Node3D, at: Vector3, size := Vector3.ONE) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.material_override = material
	part.position = at
	part.scale = size
	parent.add_child(part)
	return part

func _ball(r: float) -> SphereMesh:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r*2
	return s

## A shape turned round the Y axis. rings: [height, half width, half depth], from the bottom up.
func _turned(rings: Array, sides := 40, folds := 0.0) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	for r in rings.size():
		for i in sides:
			var a := TAU*i/sides
			var ruck := 1.0+folds*(sin(a*9+r*1.7)*.5+sin(a*5-r)*.5)
			st.add_vertex(Vector3(sin(a)*rings[r][1]*ruck,rings[r][0],cos(a)*rings[r][2]*ruck))
	for r in rings.size()-1:
		for i in sides:
			var j := (i+1)%sides
			for k in [r*sides+i,(r+1)*sides+i,r*sides+j,r*sides+j,(r+1)*sides+i,(r+1)*sides+j]:
				st.add_index(k)
	st.generate_normals()
	return st.commit()

func _body() -> void:
	# Narrow at the shoulders, hanging loose and full at the belly.
	_part(_turned([[-.16,.02,.02],[-.15,.19,.15],[-.04,.225,.185],[.10,.215,.185],[.26,.19,.165],[.40,.185,.145],
		[.50,.175,.12],[.56,.13,.095],[.60,.07,.065],[.62,.05,.05]],56,.045),_cloth(1.0,false,.02,.56),body,Vector3.ZERO)
	var black := _mat("17131a",.95)
	for y in [.44,.27,.08]:
		var tuft := _curls(150,.034,.008,black)
		body.add_child(tuft)
		tuft.position = Vector3(0,y,-.145-.045*(1.0-smoothstep(.1,.45,y)))
		_part(_ball(.034),black,tuft,Vector3.ZERO)
	# The ruff: two stiff, torn paper rings.
	for ring in 2:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var n := 72
		for i in n:
			var pts := []
			for j in [i,i+1]:
				var a: float = TAU*(j%n)/n
				var up: float = (.028 if j%2==0 else -.022)
				var torn: float = (hash(str(ring,"-",j%n))%100)/100.0
				var out: float = (.175 if ring==0 else .135)*(.80+.28*torn)
				pts.append(Vector3(sin(a)*.052,up*.4,cos(a)*.052))
				pts.append(Vector3(sin(a)*out,up-.03*torn+.01,cos(a)*out*.92))
			for k in [0,1,2,2,1,3]:
				st.add_vertex(pts[k])
		st.generate_normals()
		var paper := _worn("8f8465",.56,19,.85)
		_part(st.commit(),paper,body,Vector3(0,.625+ring*.032,0))
	_part(_ball(.045),_worn("8f8870",.6,26,.5),body,Vector3(0,.675,0))  # the neck joint

func _head() -> void:
	body.add_child(head)
	head.position = Vector3(0,.825,-.012)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	var w := 96
	var h := 80
	for j in h+1:
		for i in w+1:
			var a := TAU*i/w
			var b := PI*j/h
			st.add_vertex(_skull(Vector3(sin(b)*sin(a),cos(b),sin(b)*cos(a))))
	for j in h:
		for i in w:
			var k := j*(w+1)+i
			for v in [k,k+1,k+w+1,k+1,k+w+2,k+w+1]:
				st.add_index(v)
	st.generate_normals()
	var paint := ShaderMaterial.new()
	paint.shader = FACE
	_part(st.commit(),paint,head,Vector3.ZERO)
	_part(_ball(.0165),_mat("2a0d10",.22),head,Vector3(0,-.012,-.113),Vector3(1,.92,.9))
	for s in [-1,1]:
		var eye := Node3D.new()
		head.add_child(eye)
		eye.position = Vector3(s*.034,.030,-.079)
		_part(_ball(.0205),_mat("d8d4c4",.08),eye,Vector3.ZERO)
		# Painted irises, set a little too small. They always find you.
		_part(_ball(.0088),_mat("7f9aa0",.06),eye,Vector3(0,0,-.0155),Vector3(1,1,.62))
		_part(_ball(.0040),_mat("050506",.05),eye,Vector3(0,0,-.0193),Vector3(1,1,.62))
		eyes.append(eye)
		_part(_ball(.02),_mat("a39b80",.4),head,Vector3(s*.084,0,.008),Vector3(.4,1.2,.8))
		# Hair only at the sides: hard plastic curls, rust on one side and faded teal on the other.
		var puff := _curls(780,.088,.0125,_worn("5a3122" if s<0 else "334a48",.42,15,.6))
		head.add_child(puff)
		puff.position = Vector3(s*.122,.062,.028)
		puff.rotation.z = -s*.28
		puff.scale = Vector3(.82,1.12,.95)

func _skull(d: Vector3) -> Vector3:
	var v := d*Vector3(.083,.142,.098)
	var low := clampf(-d.y,0,1)
	v.x *= 1.0-.40*low*low
	v.z *= 1.0-.16*low
	if d.z<0:
		var bump := func(cx: float, cy: float, r: float) -> float:
			return exp(-(pow(absf(v.x)-cx,2)+pow(v.y-cy,2))/(r*r))
		var push := 0.0
		push += bump.call(.034,.030,.019)*.017        # sockets
		push -= bump.call(.050,-.028,.020)*.013       # cheeks, pushed up by the smile
		push -= bump.call(.0,-.118,.020)*.012         # chin
		push -= bump.call(.034,.064,.018)*.006        # brow
		var curve := -.066+pow(v.x/.066,2)*.046
		push += exp(-pow((v.y-curve)/.011,2))*(1.0-smoothstep(.05,.07,absf(v.x)))*.009
		v.z += push*smoothstep(0,.35,-d.z)
	return v

## A tuft of little rings, for hair and pom-poms.
func _curls(count: int, r: float, curl: float, material: Material) -> MultiMeshInstance3D:
	var ring := TorusMesh.new()
	ring.inner_radius = curl*.62
	ring.outer_radius = curl
	ring.rings = 9
	ring.ring_segments = 5
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.mesh = ring
	many.instance_count = count
	for i in count:
		var d := Vector3(dice.randfn(),dice.randfn(),dice.randfn()).normalized()
		var turn := Basis.from_euler(Vector3(dice.randf(),dice.randf(),dice.randf())*TAU).scaled(Vector3.ONE*dice.randf_range(.7,1.5))
		many.set_instance_transform(i,Transform3D(turn,d*r*dice.randf_range(.72,1.12)))
	var out := MultiMeshInstance3D.new()
	out.multimesh = many
	out.material_override = material
	return out

func _arm(s: int) -> void:
	var white := _worn("a39d88",.68 if s>0 else .55,21,.75)
	var upper := Node3D.new()
	body.add_child(upper)
	upper.position = Vector3(s*.165,.515,0)
	upper.rotation.z = s*.10
	_part(_turned([[-.36,.036,.038],[-.30,.06,.062],[-.14,.066,.07],[.0,.062,.066],[.03,.03,.035]],24,.05),_cloth(0.0,s>0),upper,Vector3.ZERO)
	_part(_ball(.034),_mat("b5ad92",.35),upper,Vector3(0,-.372,0))
	var lower := Node3D.new()
	upper.add_child(lower)
	lower.position.y = -.372
	# A little too long.
	_part(_turned([[-.385,.04,.04],[-.33,.072,.072],[-.16,.06,.06],[-.02,.036,.038]],24,.06),_cloth(0.0,s<0,-.08,-.36),lower,Vector3.ZERO)
	var hand := Node3D.new()
	lower.add_child(hand)
	hand.position.y = -.41
	_part(_ball(.042),white,hand,Vector3(0,-.02,0),Vector3(.62,1.05,1))
	for i in 5:
		var root := Node3D.new()
		hand.add_child(root)
		root.position = Vector3(0,-.052,-.030+i*.0185) if i<4 else Vector3(-s*.012,-.005,-.038)
		root.rotation = Vector3(-.16+i*.10,0,-s*.10) if i<4 else Vector3(-.95,0,0)
		var long: float = [.052,.06,.056,.045,.04][i]
		var bone := CapsuleMesh.new()
		bone.radius = .0098
		bone.height = long+.018
		_part(bone,white,root,Vector3(0,-long*.5,0))
		var tip := Node3D.new()
		root.add_child(tip)
		tip.position.y = -long
		tip.rotation.z = -s*.42
		_part(bone,white,tip,Vector3(0,-long*.5,0))
	arms.append([upper,lower,hand,s])

func _leg(s: int) -> void:
	var thigh := Node3D.new()
	body.add_child(thigh)
	thigh.position = Vector3(s*.105,-.08,0)
	_part(_turned([[-.44,.05,.05],[-.40,.085,.09],[-.24,.112,.115],[-.04,.115,.12],[.06,.07,.08]],28,.05),_cloth(0.0,s>0),thigh,Vector3.ZERO)
	var shin := Node3D.new()
	thigh.add_child(shin)
	shin.position.y = -.43
	_part(_turned([[-.40,.04,.045],[-.375,.055,.06],[-.30,.108,.112],[-.10,.098,.10],[.02,.05,.05]],28,.06),_cloth(0.0,s<0,-.16,-.46),shin,Vector3.ZERO)
	var foot := Node3D.new()
	shin.add_child(foot)
	foot.position.y = -.425
	var leather := _mat("1d1517",.28)
	_part(_ball(.06),leather,foot,Vector3.ZERO,Vector3(.95,.75,1.2))
	_part(_ball(.075),leather,foot,Vector3(s*.012,0,-.135),Vector3(1.02,.68,1.35))
	legs.append([thigh,shin,s,foot])
	soles.append({"at":Vector3.ZERO,"yaw":0.,"from":Vector3.ZERO,"from_yaw":0.})

## Its eyes find you, and the head follows as far as the neck lets it.
func look(at: Vector3) -> void:
	var d := global_transform.affine_inverse()*at-Vector3(0,1.75,0)
	_found = Vector2(clampf(atan2(-d.x,-d.z),-.75,.75),clampf(atan2(d.y,Vector2(d.x,d.z).length()),-.45,.3))
	_seen = true
	for eye in eyes:
		if eye.global_position.distance_to(at)>.1:
			eye.look_at(at)
			eye.rotation = eye.rotation.clamp(Vector3(-.4,-.6,0),Vector3(.4,.6,0))

## It has him. u: seconds since its hands closed. The arms come up past both sides of his head, and the head goes over to one side,
## further than a neck goes, in two jerks. Its eyes do not move with it.
func seize(u: float, at: Vector3) -> void:
	pose(1,_side,1.)
	look(at)
	var up := smoothstep(0.,.13,u)
	var jerk := .30*smoothstep(.10,.15,u)+.42*smoothstep(.27,.31,u)-.95*smoothstep(.80,.85,u)
	body.rotation = Vector3(-.10*up,.05*sin(u*61.)*up,0)
	head.rotation = Vector3(-.10*up+.02*sin(u*83.),.03*sin(u*71.),jerk+.02*sin(u*97.))
	for i in 2:
		var s := i*2-1
		arms[i][0].rotation = Vector3(lerpf(.5,1.50,up)+.05*sin(u*67.+i),0,s*lerpf(.1,.22,up))
		arms[i][1].rotation = Vector3(lerpf(.5,.10,up),0,-s*.10*up)
		arms[i][2].rotation = Vector3(-.5*up,s*-.35,0)
	for eye in eyes:
		if eye.global_position.distance_to(at)>.05: eye.look_at(at)

## One heavy step at a time. u runs 0 to 1 through the step, side is the leg that moves, `to` is
## where the body will be at the end (in the parent's x and z). The standing foot never slides; the
## hips ride over it, and the arms and head are dead weight that arrives late and overshoots.
func pose(u: float, side: int, hurry: float, dt := 0.0, to := Vector2.INF) -> void:
	var here := position
	var end := here if to==Vector2.INF else Vector3(to.x,0,to.y)
	var turn := Basis(Vector3.UP,rotation.y)
	if not _placed or here.distance_to(_was)>1.1:
		_placed = true
		for i in 2:
			soles[i].at = here+turn*Vector3((i*2-1)*HIP,0,0)
			soles[i].yaw = rotation.y
	if u<_u or side!=_side:
		for sole in soles:
			sole.from = sole.at
			sole.from_yaw = sole.yaw
	var speed := ((here-_was)/dt).limit_length(4.) if dt>.0001 else Vector3.ZERO
	_was = here
	_u = u
	_side = side
	var lift := [0.,0.]
	var toe := [0.,0.]
	for i in 2:
		if i*2-1!=side: continue
		var sole: Dictionary = soles[i]
		# Peels off the heel, swings late, and comes down flat before the body has arrived.
		var k := smoothstep(.08,.80,u)
		sole.at = sole.from.lerp(end+turn*Vector3(side*HIP,0,-AHEAD),k)
		sole.yaw = lerp_angle(sole.from_yaw,rotation.y-side*.14,k)
		var reach: float = clampf(sole.from.distance_to(sole.at)/.4,0.,1.)
		lift[i] = sin(PI*smoothstep(.04,.82,u))*(.055+.045*reach)
		toe[i] = -.62*reach*sin(PI*smoothstep(.0,.52,u))+.24*smoothstep(.5,.72,u)*(1.-smoothstep(.74,.82,u))
	var into := transform.affine_inverse()
	var foot := [into*soles[0].at,into*soles[1].at]
	var gap: float = absf(foot[1].z-foot[0].z)
	var swing := sin(u*PI)
	# The hips pass highest over the standing leg and drop onto the new one.
	var drop := smoothstep(.72,.86,u)*(1.-smoothstep(.86,1.,u))
	body.position = Vector3(-side*.034*swing+side*.016*smoothstep(.8,1.,u),.965-.11*minf(gap,.75)-.022*drop-.03*hurry,.012+.03*hurry)
	body.rotation = Vector3(-.035-.15*hurry-.05*swing,clampf((foot[0].z-foot[1].z)*.26,-.2,.2),side*(.05*swing-.028))
	for i in 2: _stand(i,foot[i],lift[i],toe[i])
	# Loose parts, as pendulums: pulled by what the body does, never posed by it.
	var pull := (turn.inverse()*(speed-_speed)/maxf(dt,.004)).limit_length(30.) if dt>0. else Vector3.ZERO
	_speed = speed
	var left := minf(dt,.1)
	while left>.00001:
		var h := minf(left,1./120.)
		left -= h
		for i in 2:
			var want := Vector2((.95 if i==0 else .62)*hurry-body.rotation.x*.7-(foot[i].z-foot[1-i].z)*-.30,(i*2-1)*(.13+.05*hurry)-body.rotation.z*.8)
			_swinging[i] += ((want-_hang[i])*(26.+22.*hurry)-_swinging[i]*3.4+Vector2(pull.z,-pull.x)*.20)*h
			_hang[i] += _swinging[i]*h
		var aim := _found if _seen else Vector2(0,-.05)
		_nodding += ((Vector3(aim.y-body.rotation.x*.8,aim.x-body.rotation.y,-body.rotation.z*.6+.07)-_nod)*34.-_nodding*4.6+Vector3(pull.z*.11,0,-pull.x*.09))*h
		_nod += _nodding*h
	if dt<=0.:
		for i in 2: _hang[i] = Vector2(0,(i*2-1)*.13)
		_nod = Vector3(.05,0,.07)
	head.rotation = _nod.clamp(Vector3(-.5,-.85,-.32),Vector3(.42,.85,.32))
	for i in 2:
		var arm: Array = arms[i]
		var bend: float = .16+.10*absf(_hang[i].x)+hurry*(.42 if i==0 else .20)-clampf(_swinging[i].x*.05,-.12,.12)
		arm[0].rotation = Vector3(clampf(_hang[i].x,-.9,1.5),0,clampf(_hang[i].y,-.1,.5) if i==1 else clampf(_hang[i].y,-.5,.1))
		arm[1].rotation = Vector3(bend,0,0)
		# The wrist hangs from the arm, whatever the arm is doing.
		arm[2].rotation = Vector3(clampf(-(arm[0].rotation.x+bend)*.55-_swinging[i].x*.08,-.95,.5),(i*2-1)*-.35,0)
	_seen = false

func _stand(i: int, sole: Vector3, lift: float, toe: float) -> void:
	var leg: Array = legs[i]
	var flat := Basis(Vector3.UP,angle_difference(rotation.y,soles[i].yaw))
	var hip: Vector3 = body.transform*leg[0].position
	var ankle := sole+Vector3.UP*(.051+lift)
	var over := ankle.distance_to(hip)-(THIGH+SHIN-.005)
	if over>0.:
		# The back leg runs out of length: the heel comes up and it stands on the toe.
		var rise := minf(.15,over*1.5)
		toe -= rise*4.4
		ankle += Vector3.UP*rise+flat*Vector3(0,0,-rise*.5)
	var line := ankle-hip
	var far := clampf(line.length(),.2,THIGH+SHIN-.002)
	line = line.normalized()
	var along := (far*far+THIGH*THIGH-SHIN*SHIN)/(2.*far)
	var fore := (flat*Vector3((i*2-1)*.12,0,-1)).slide(line).normalized()
	var knee := hip+line*along+fore*sqrt(maxf(0.,THIGH*THIGH-along*along))
	var thigh := _bone(hip-knee,fore)
	var shin := _bone(knee-(hip+line*far),fore)
	leg[0].basis = body.basis.inverse()*thigh
	leg[1].basis = thigh.inverse()*shin
	leg[3].basis = shin.inverse()*flat*Basis(Vector3.RIGHT,toe)

func _bone(up: Vector3, fore: Vector3) -> Basis:
	var y := up.normalized()
	var z := -fore.slide(y).normalized()
	return Basis(y.cross(z),y,z)
