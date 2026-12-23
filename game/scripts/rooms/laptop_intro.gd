extends RefCounted
## The way from the dice game into a room, in one shot. The game was on the laptop in the father's
## hands. He sees where he is, slams it shut, throws it at a wall, and it dies in sparks and smoke.
## A room makes one, then calls build(self) and frame(dt) until `END`, and after() while playing.

const Hand := preload("res://scripts/rooms/hands.gd")
const SCREEN := Vector2(.312,.1755)
const PULL := .7          # the camera starts to leave the screen
const SEATED := 3.7
const REACH := 5.25        # his right hand lets go and goes to the lid
const SLAM := 5.85
const SHUT := 6.02
const GRAB := 6.55
const LIFT := 6.8
const SWING := 7.62
const RELEASE := 7.78
const HIT := 8.08
const REST := 8.75
const SPEAK := 10.5
const END := 12.2
const EYE := Vector3(0,1.38,-1.2)
const OPEN := -.50         # how far the lid leans back
const HELD := Transform3D(Vector3(1,0,0),Vector3(0,.9888,.1494),Vector3(0,-.1494,.9888),Vector3(0,1.055,-1.60))
const GRIP := Vector2(-.11,1.05)   # fingers, thumb
const BURSTS := [8.08,8.7,9.4,10.15,11.3]

var h                      # the room
var wall := Vector3(1.75,1.12,-5.36)     # where it hits
var floor_at := Vector3(1.42,.015,-4.72)
var laptop := Node3D.new()
var lid := Node3D.new()
var base := Node3D.new()
var screen := MeshInstance3D.new()
var glow := OmniLight3D.new()
var arc_light := OmniLight3D.new()
var hands: Array = []
var cover := TextureRect.new()
var sparks: Array = []
var smoke := CPUParticles3D.new()
var arcs := MultiMeshInstance3D.new()
var keys: Array = []
var lamps: Array = []
var fired := {}
var burst_at := -9.0
var power := 0.0
var next_fizz := 0.0
var arc_tick := 0.0
var look_from := Basis.IDENTITY
var ended := false
var crackle: AudioStream
var smash: AudioStream
var rush: AudioStream

func build(room) -> void:
	h = room
	lamps = h.view.find_children("*","Light3D",true,false).filter(func(l): return l != h.torch and l != h.shade).map(func(l): return [l,l.light_energy])
	_laptop()
	for s in [-1,1]:
		var hand: Node3D = Hand.new().make(s)
		h.view.add_child(hand)
		hand.hide()
		hands.append(hand)
	_wreck()
	crackle = h._wave(.55,func(s: float) -> float:
		var gate := 1.0 if fmod(s*37.0+sin(s*211.0)*1.3,1.0)<.42 else .12
		return (randf_range(-1,1)*.55*gate+signf(sin(TAU*100*s))*.16*gate)*exp(-s*5.5))
	smash = h._wave(.9,func(s: float) -> float:
		return randf_range(-1,1)*exp(-s*26)*.8+sin(TAU*88*s)*exp(-s*15)*.6+(sin(TAU*1730*s)+sin(TAU*2411*s)+sin(TAU*3127*s))*exp(-s*13)*.11)
	rush = h._wave(.35,func(s: float) -> float: return randf_range(-.4,.4)*sin(PI*minf(1,s/.35))*(.4+.6*sin(PI*s*4)))
	# The real dice table, for the few frames before the 3D picture is ready.
	cover.texture = h.picture
	cover.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	cover.size = Vector2(640,360)
	cover.mouse_filter = Control.MOUSE_FILTER_IGNORE

func _paint(tone: String, rough := .5, metal := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(tone)
	m.roughness = rough
	m.metallic = metal
	return m

func _slab(size: Vector3, m: Material, into: Node, at: Vector3) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	mesh.material_override = m
	mesh.position = at
	into.add_child(mesh)
	return mesh

## The game goes on in there: its screen has the table on it.
func show_table(picture: Texture2D) -> void:
	var image: Image = picture.get_image()
	image.generate_mipmaps()
	screen.material_override.albedo_texture = ImageTexture.create_from_image(image)

func _laptop() -> void:
	h.view.add_child(laptop)
	laptop.transform = HELD
	laptop.add_child(base)
	laptop.add_child(lid)
	var shell := _paint("3d4148",.38,.75)
	_slab(Vector3(.335,.014,.228),shell,base,Vector3.ZERO)
	var key_paint := _paint("121318",.6)
	for r in 5:
		for c in 13:
			_slab(Vector3(.0195,.003,.0165),key_paint,base,Vector3(-.138+c*.023,.0085,-.075+r*.0205))
	_slab(Vector3(.092,.001,.055),_paint("2d3036",.3,.4),base,Vector3(0,.0076,.072))
	lid.position = Vector3(0,.008,-.114)
	_slab(Vector3(.335,.212,.006),shell,lid,Vector3(0,.106,-.004))
	_slab(Vector3(.333,.210,.002),_paint("08090b",.25),lid,Vector3(0,.106,0))
	var quad := QuadMesh.new()
	quad.size = SCREEN
	screen.mesh = quad
	screen.position = Vector3(0,.111,.0016)
	var shown := StandardMaterial3D.new()
	shown.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shown.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	shown.disable_fog = true
	screen.material_override = shown
	if h.picture: show_table(h.picture)
	lid.add_child(screen)
	lid.rotation.x = OPEN
	lid.add_child(glow)
	glow.position = Vector3(0,.11,.16)
	glow.light_color = Color("ffe9d6")
	glow.omni_range = 2.2

## Where a hand holds the laptop, in the laptop's own space: fingers flat underneath, pointing in and
## forward, and the thumb over the edge.
static func grip_at(s: int) -> Transform3D:
	var a := .62
	var ahead := Vector3(-s*cos(a),0,-sin(a))
	var down := Vector3.DOWN
	return Transform3D(Basis(down.cross(-ahead),down,-ahead),Vector3(s*.163,-.033,.030))

## He breathes, so what he holds moves.
func _rest(t: float) -> Transform3D:
	var loose := smoothstep(PULL,SEATED,t)
	return HELD.translated(Vector3(sin(t*1.1)*.002,sin(t*1.9)*.004,0)*loose)

func _wreck() -> void:
	arc_light.light_color = Color("9cc4ff")
	arc_light.omni_range = 7.5
	arc_light.light_energy = 0
	arc_light.shadow_enabled = true
	arc_light.light_specular = .25
	h.view.add_child(arc_light)
	for i in 2:
		var p := CPUParticles3D.new()
		var streak := BoxMesh.new()
		streak.size = Vector3(.011,.085,.011)
		var hot := _paint("ff9a3c")
		hot.emission_enabled = true
		hot.emission = Color("ff7a1e")
		hot.emission_energy_multiplier = 5
		hot.vertex_color_use_as_albedo = true
		streak.material = hot
		p.mesh = streak
		p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		p.particle_flag_align_y = true
		p.emitting = false
		p.one_shot = true
		p.explosiveness = .88
		p.amount = 190 if i==0 else 60
		p.lifetime = 1.05
		p.direction = Vector3(-.2,.55,1) if i==0 else Vector3(0,1,.25)
		p.spread = 68
		p.initial_velocity_min = 1.2
		p.initial_velocity_max = 5.6 if i==0 else 3.4
		p.gravity = Vector3(0,-8.5,0)
		p.scale_amount_min = .4
		p.scale_amount_max = 1.2
		var fade := Curve.new()
		fade.add_point(Vector2(0,1))
		fade.add_point(Vector2(.6,.8))
		fade.add_point(Vector2(1,0))
		p.scale_amount_curve = fade
		p.position = wall+Vector3(0,0,.06) if i==0 else floor_at+Vector3(0,.04,0)
		h.view.add_child(p)
		sparks.append(p)
	var puff := QuadMesh.new()
	puff.size = Vector2(.42,.42)
	var soft := GradientTexture2D.new()
	soft.gradient = Gradient.new()
	soft.gradient.offsets = PackedFloat32Array([0,.45,1])
	soft.gradient.colors = PackedColorArray([Color(1,1,1,.75),Color(1,1,1,.3),Color(1,1,1,0)])
	soft.fill = GradientTexture2D.FILL_RADIAL
	soft.fill_from = Vector2(.5,.5)
	soft.fill_to = Vector2(1,.5)
	var grey := StandardMaterial3D.new()
	grey.albedo_texture = soft
	grey.albedo_color = Color("b4b6bd")
	grey.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	grey.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	grey.billboard_keep_scale = true
	grey.vertex_color_use_as_albedo = true
	grey.proximity_fade_enabled = true
	grey.proximity_fade_distance = .25
	puff.material = grey
	smoke.mesh = puff
	smoke.emitting = false
	smoke.amount = 110
	smoke.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	smoke.lifetime = 4.6
	smoke.direction = Vector3.UP
	smoke.spread = 38
	smoke.initial_velocity_min = .05
	smoke.initial_velocity_max = .42
	smoke.gravity = Vector3(-.03,.10,.05)
	smoke.angle_max = 360
	smoke.angular_velocity_min = -14
	smoke.angular_velocity_max = 14
	smoke.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	smoke.emission_sphere_radius = .09
	var grow := Curve.new()
	grow.max_value = 3
	grow.add_point(Vector2(0,.35))
	grow.add_point(Vector2(1,2.9))
	smoke.scale_amount_curve = grow
	var life := Gradient.new()
	life.offsets = PackedFloat32Array([0,.12,.5,1])
	life.colors = PackedColorArray([Color(1,1,1,0),Color(1,1,1,.85),Color(.85,.85,.85,.5),Color(.7,.7,.7,0)])
	smoke.color_ramp = life
	smoke.position = floor_at+Vector3(.05,.05,0)
	h.view.add_child(smoke)
	var bolt := BoxMesh.new()
	bolt.size = Vector3(.009,1,.009)
	var blue := _paint("e8f2ff")
	blue.emission_enabled = true
	blue.emission = Color("a8ccff")
	blue.emission_energy_multiplier = 9
	bolt.material = blue
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.mesh = bolt
	many.instance_count = 32
	arcs.multimesh = many
	arcs.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	arcs.hide()
	h.view.add_child(arcs)
	for i in 16:
		var bit := _slab(Vector3(.019,.004,.016),_paint("17181d",.5),h.view,wall)
		bit.hide()
		var speed := Vector3(h.ear.randf_range(-1.9,1.3),h.ear.randf_range(.3,2.8),h.ear.randf_range(.5,3.0))
		keys.append([bit,speed,Vector3(h.ear.randf(),h.ear.randf(),h.ear.randf())*11])


# ---------- Every frame ----------

func _once(name: String, when: float) -> bool:
	if h.t<when or fired.has(name):
		return false
	fired[name] = true
	return true

func frame(dt: float) -> void:
	var t: float = h.t
	if cover.get_parent() == null and not fired.has("cover"):
		h.add_child(cover)
		fired["cover"] = true
	cover.modulate.a = 1.0-smoothstep(.12,.45,t)
	cover.visible = cover.modulate.a>0
	var away := smoothstep(PULL,SEATED,t)
	h.lens.material.set_shader_parameter("amount",smoothstep(PULL,PULL+1.8,t))
	for lamp in lamps:
		lamp[0].light_energy = lamp[1]*smoothstep(1.4,4.6,t)
	h.cam.environment.ambient_light_energy = h.AMBIENT*smoothstep(1.0,4.2,t)
	_camera(t,away)
	_hold(t)
	_sounds(t)
	_wreckage(t,dt)
	h.torch.visible = t>11.4
	if _once("torch",11.4):
		h._foley("clink1_0",h.cam.position,-20)
	if _once("words",SPEAK):
		h.say("Where am I?",3.0)
		var voice: AudioStream = h._own("where",func(): return null)
		h._at(voice,h.cam.position,-2)
	if t>=END and not ended:
		finish()

## Where the camera is. It starts exactly on the screen, so the first frame is the dice game.
func _camera(t: float, away: float) -> void:
	var face: Transform3D = HELD*Transform3D(Basis(Vector3.RIGHT,OPEN),lid.position)*Transform3D(Basis.IDENTITY,screen.position) if t<HIT else Transform3D.IDENTITY
	var near: Vector3 = face.origin+face.basis.z*(SCREEN.y*.5/tan(deg_to_rad(h.cam.fov*.5)))
	var ease_out := away*away*(3-2*away)
	var at := near.lerp(EYE+Vector3(0,sin(t*1.9)*.004,0)*smoothstep(END,END-1,t),ease_out)
	var desk := HELD.origin+Vector3(0,.07,-.05)
	# Screen, then left, then right, then back to the laptop. After that he watches it fly.
	var aim := desk
	for look in [[3.5,4.15,Vector3(-3.4,1.25,-6.5)],[4.25,4.95,Vector3(3.2,1.45,-7.0)],[5.0,5.5,desk],
			[7.0,7.5,Vector3(.35,1.0,-3.2)],[7.64,8.0,wall],[8.3,8.9,floor_at+Vector3(0,.30,0)],[10.0,11.0,Vector3(.7,1.15,-5.0)]]:
		aim = aim.lerp(look[2],smoothstep(look[0],look[1],t))
	var seen := Basis.looking_at((aim-at).normalized())
	h.cam.position = at
	h.cam.basis = Basis(face.basis.get_rotation_quaternion().slerp(seen.get_rotation_quaternion(),smoothstep(.15,.95,away)))
	# The blows reach his head.
	var kick := 0.0
	for blow in [[SHUT,.011],[RELEASE,.02],[HIT,.016]]:
		if t>blow[0]:
			kick += blow[1]*exp(-(t-blow[0])*9)*sin((t-blow[0])*52)
	if not h.game.menus.flashes_ok:
		kick *= .3
	h.cam.rotate_object_local(Vector3.RIGHT,kick)
	h.cam.rotate_object_local(Vector3.BACK,kick*.6)

func _from_eye(p: Vector3, turn: Vector3) -> Transform3D:
	var eye := Transform3D(Basis.looking_at((Vector3(.35,1.0,-3.2)-EYE).normalized()),EYE)
	return eye*Transform3D(Basis.from_euler(turn),p)

## The laptop and the hands on it.
func _hold(t: float) -> void:
	var closing := smoothstep(SLAM,SHUT,t)
	lid.rotation.x = lerpf(OPEN,PI/2-.03,closing*closing)
	screen.visible = t<SHUT
	glow.light_energy = .75*(1-closing)*smoothstep(PULL,2.0,t)
	var raised := _from_eye(Vector3(.05,.13,-.46),Vector3(1.05,.12,-.20))
	var let_go := _from_eye(Vector3(.04,.0,-.62),Vector3(.10,.1,-.1))
	var now := _rest(t)
	if t>SHUT-.02 and t<LIFT+.3:
		now.origin.y -= .045*exp(-(t-SHUT)*7)*sin(minf((t-SHUT+.02)*22,PI))   # the blow
	if t>=LIFT:
		now = now.interpolate_with(raised,smoothstep(LIFT,SWING-.14,t))
		# He shakes with it up there.
		now.origin += Vector3(sin(t*61),sin(t*47),0)*.0022*smoothstep(7.1,7.5,t)
	if t>=SWING:
		var u := clampf((t-SWING)/(RELEASE-SWING),0,1)
		now = raised.interpolate_with(let_go,u*u)
	var held := now
	if t>=RELEASE:
		var u := clampf((t-RELEASE)/(HIT-RELEASE),0,1)
		now = Transform3D(let_go.basis*Basis(Vector3(.7,.3,.64).normalized(),u*9.5),let_go.origin.lerp(wall,u)+Vector3(0,.22*sin(u*PI),0))
		held = let_go
	if t<HIT:
		laptop.transform = now
	else:
		_broken(t)
	for hand in hands:
		_hand(hand,t,held)

func _hand(hand: Node3D, t: float, held: Transform3D) -> void:
	var s: int = hand.side
	hand.visible = t>PULL and t<RELEASE+.9
	if not hand.visible:
		return
	held = held.orthonormalized()
	var now := held*grip_at(s)
	var pole := Vector3(s*.6,-1,.1)
	var fingers := GRIP.x
	var thumb := GRIP.y
	# The right hand goes over the top of the lid, drives it down, and comes back to hold.
	var away := smoothstep(REACH,SLAM-.05,t)*(1-smoothstep(SHUT+.16,GRAB,t)) if s>0 else 0.0
	if away>0:
		var edge: Vector3 = held*(lid.transform*Vector3(.085,.212,-.004))
		var shut := smoothstep(SLAM,SHUT,t)
		var over := Transform3D(Basis.from_euler(Vector3(lerpf(-.35,-.10,shut),.45,.06)),edge+Vector3(.012,.026,lerpf(.035,-.040,shut)))
		# Out round the corner, not through the keyboard.
		var round_corner := Transform3D(now.basis.orthonormalized().slerp(over.basis,.5),held*Vector3(.27,.11,.07))
		now = now.interpolate_with(round_corner,away*2) if away<.5 else round_corner.interpolate_with(over,away*2-1)
		pole = pole.lerp(Vector3(1,-.45,0),away)
		fingers = lerpf(GRIP.x,.24,away)
		thumb = lerpf(GRIP.y,.15,away)
	if t>RELEASE:
		var u := (t-RELEASE)/.9
		# The throw turns his palms down and leaves his fingers open.
		var follow := _from_eye(Vector3(s*.15,-.13,-.55),Vector3(.12,s*.16,-s*.35))
		var down := Transform3D(Basis.from_euler(Vector3(-.5,0,s*.5)),EYE+Vector3(s*.30,-.72,-.12))
		now = now.interpolate_with(follow,smoothstep(0,.16,u)).interpolate_with(down,smoothstep(.22,1,u))
		fingers = lerpf(.02,.28,smoothstep(.1,1,u))
		thumb = .1
	hand.fold(fingers,thumb,smoothstep(RELEASE,RELEASE+.1,t))
	hand.reach(now,EYE+Vector3(s*.19,-.20,.04),pole)

## Two halves that come off the wall, drop and slide.
func _broken(t: float) -> void:
	var u := clampf((t-HIT)/(REST-HIT),0,1)
	var drop := u*u
	laptop.transform = Transform3D.IDENTITY
	var hop := .07*absf(sin(u*PI*2))*step_up(u)
	base.transform = Transform3D(Basis.from_euler(Vector3(1.2,2.0,-.8)*(1-u)+Vector3(.03,.55,.06)),
		Vector3(lerpf(wall.x,floor_at.x,u),lerpf(wall.y,floor_at.y,drop)+hop,lerpf(wall.z,floor_at.z,u)))
	lid.transform = Transform3D(Basis.from_euler(Vector3(-2.4,-1.3,1.7)*(1-u)+Vector3(-1.50,-.65,0)),
		Vector3(lerpf(wall.x,2.02,u),lerpf(wall.y,.012,drop)+hop*1.4,lerpf(wall.z,-4.45,u)))

func step_up(u: float) -> float:
	return smoothstep(.5,.6,u)*(1-u)*2.0

func _sounds(t: float) -> void:
	var from := HELD.origin
	if _once("shut",SHUT-.03):
		h._foley("drawer_close",from,-1)
		h._at(h.thud,from,-7,1.5)
	if _once("pick",LIFT):
		h._foley("pickup_keys",from,-18)
	if _once("swing",SWING):
		h._at(rush,from+Vector3(0,.5,0),-5)
	if _once("smash",HIT):
		h._at(smash,wall,3)
		h._foley("clang_glass",wall,0)
	if _once("down",HIT+.42):
		h._at(smash,floor_at,-9,1.3)

func _wreckage(t: float, dt: float) -> void:
	if t<HIT:
		return
	if _once("smoke",HIT+.1):
		smoke.emitting = true
	for i in BURSTS.size():
		if _once("burst"+str(i),BURSTS[i]):
			_burst(1.0 if i==0 else h.ear.randf_range(.45,.75),i==0)
	for bit in keys:
		var b: MeshInstance3D = bit[0]
		if b.position.y<=.004 and b.visible:
			continue
		b.show()
		bit[1].y -= 9.8*dt
		b.position += bit[1]*dt
		b.rotation += bit[2]*dt
		if b.position.y<.004:
			b.position.y = .004
			b.rotation = Vector3(0,b.rotation.y,0)
	_electric(dt)

func _burst(strength: float, on_wall := false) -> void:
	burst_at = h.t
	power = strength
	var p: CPUParticles3D = sparks[0] if on_wall else sparks[1]
	p.restart()
	p.emitting = true
	arc_light.position = (wall+Vector3(0,0,.3)) if on_wall else (floor_at+Vector3(0,.25,.15))
	h._at(crackle,arc_light.position,lerpf(-12,-3,strength),h.ear.randf_range(.9,1.15))

## One soft-edged flash for each burst, never a strobe. With flashing images off it only glows.
func _electric(dt: float) -> void:
	var since: float = h.t-burst_at
	var calm: bool = not h.game.menus.flashes_ok
	var light := exp(-since*4.2)*smoothstep(0,.05,since)*power
	arc_light.light_energy = 1.1*smoothstep(0,.5,since)*exp(-since*1.2)*power if calm else 7.5*light
	arcs.visible = since<.34 and since>=0
	arc_tick -= dt
	if not arcs.visible or arc_tick>0:
		return
	arc_tick = .3 if calm else .07
	var from := arc_light.position-(Vector3(0,0,.3) if arc_light.position.y>.6 else Vector3(0,.22,.15))
	for a in 4:
		var p := from
		var to := from+Vector3(h.ear.randf_range(-.34,.34),h.ear.randf_range(-.02,.36),h.ear.randf_range(-.02,.3))
		for k in 8:
			var q := from.lerp(to,(k+1)/8.0)+Vector3(h.ear.randf_range(-1,1),h.ear.randf_range(-1,1),h.ear.randf_range(-1,1))*.028
			var d := q-p
			var y := d.normalized()
			var x := y.cross(Vector3(.3,.2,1)).normalized()
			arcs.multimesh.set_instance_transform(a*8+k,Transform3D(Basis(x,y*d.length(),x.cross(y)),(p+q)*.5))
			p = q

## Hands the camera to the player exactly where it is.
func finish() -> void:
	ended = true
	for hand in hands:
		hand.hide()
	cover.hide()
	var turn: Vector3 = h.cam.basis.get_euler()
	h.yaw = turn.y
	h.pitch = turn.x
	h.last_view = Vector2(h.pitch,h.yaw)
	h.cam.position = Vector3(0,h.eye,-1.2)
	next_fizz = h.t+4

func skip() -> void:
	for name in ["shut","pick","swing","smash","down"]:
		fired[name] = true
	for i in BURSTS.size():
		fired["burst"+str(i)] = true
	for bit in keys:
		bit[0].position = Vector3(h.ear.randf_range(.6,2.3),.004,h.ear.randf_range(-5.1,-3.6))
		bit[0].show()
	h.t = END-1.6

## The wreck keeps smoking, and spits now and then.
func after(dt: float) -> void:
	if h.t>next_fizz:
		next_fizz = h.t+h.ear.randf_range(5,12)
		_burst(h.ear.randf_range(.2,.5))
	_wreckage(h.t,dt)
