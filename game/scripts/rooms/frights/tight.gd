extends "res://scripts/rooms/frights/own.gd"
## Fear of tight spaces. Nobody shows himself: the room gets smaller, heavier, and shut.
##   settles  tons of paper give a little, over his head. Dust comes down in front of his eyes
##   leans    the shelves come a hand's breadth nearer, stop, and after a while go back
##   locked   upstairs the only door is closed, and a key is turned
const LESS:=.07
var dust:=CPUParticles3D.new()
var was:=0.

func names()->Array:return ["settles","leans","locked"]
func _init(room):
	super(room)
	read(["archive/groan0","archive/groan1","attic/dust","goodbye/close","goodbye/latch","night/cant_open"])
	var grain:=QuadMesh.new()
	grain.size=Vector2(.006,.006)
	var round_:=GradientTexture2D.new()
	round_.width=16
	round_.height=16
	round_.fill=GradientTexture2D.FILL_RADIAL
	round_.fill_from=Vector2(.5,.5)
	round_.fill_to=Vector2(1.,.5)
	round_.gradient=Gradient.new()
	round_.gradient.colors=PackedColorArray([Color(1,1,1,1),Color(1,1,1,0)])
	var m:=StandardMaterial3D.new()
	m.shading_mode=BaseMaterial3D.SHADING_MODE_PER_VERTEX
	m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
	m.albedo_color=Color(.72,.67,.58,.55)
	m.albedo_texture=round_
	grain.material=m
	dust.mesh=grain
	dust.amount=420
	dust.lifetime=2.6
	dust.one_shot=true
	dust.explosiveness=.55
	dust.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	dust.emission_box_extents=Vector3(.34,.03,.42)
	dust.direction=Vector3.DOWN
	dust.spread=25.
	dust.initial_velocity_min=.05
	dust.initial_velocity_max=.5
	dust.gravity=Vector3(0,-1.3,0)
	dust.damping_min=.3
	dust.damping_max=1.1
	dust.scale_amount_min=.3
	dust.scale_amount_max=1.5
	dust.emitting=true                           # once while the room is made, so the card knows it
	r.view.add_child(dust)

func begin():dust.emitting=false

func may(kind:String)->bool:
	var inside:bool=r.cam.position.z<-.6
	match kind:
		"settles":return inside
		"leans":return inside and r.phase=="fetch" and is_equal_approx(r.gap,r.gap_to) and r.gap>.90
	return true

func play(kind:String,u:float,dt:float):
	due(u)
	call("_"+kind,u,dt,f._first())

func _settles(_u:float,_dt:float,first:bool):
	if first:
		var p:Vector3=r.cam.position+ahead()*.55
		sound("archive/groan%d"%(randi()%2),p+Vector3(.4,1.,0),0.,.82)
		at(.7,func():
			dust.position=Vector3(clampf(p.x,-.2,.2),2.35,p.z)
			dust.restart()
			sound("attic/dust",p+Vector3(0,.7,0),-9.))
		at(.8,func():r.bearing.startle(.35 if not calm() else .15))
	f._over(4.)

func _leans(_u:float,_dt:float,first:bool):
	if first:
		was=r.gap_to
		r.shove(was-LESS,.17)
		at(.42,func():r.bearing.startle(.45 if not calm() else .2))
		at(5.5,func():if is_equal_approx(r.gap_to,was-LESS):r.shove(was,.022))
	f._over(9.5)

func _locked(_u:float,_dt:float,first:bool):
	if first:
		var door:=Vector3(-3.,5.2,2.)
		sound("goodbye/close",door,5.,.86)
		at(1.5,func():sound("goodbye/latch",door,6.,.8))
		at(3.3,func():sound("night/cant_open",door,-2.,.8))
	f._over(5.)
