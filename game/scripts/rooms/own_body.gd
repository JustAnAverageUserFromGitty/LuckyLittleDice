extends Node3D
## His own body under the camera: look down and there are legs, boots that land when the step is heard, arms that swing.
## It is the same man as in the mirrors (maker.gd) without a head, on a layer only his own eyes see.
## What he wears is cut for this view: the jumper ends at his hips, his arms hang, and his shadow has the outline of his own head (tools/head_shade.gd).
## Where the floor is not at 0 a room has boot_floor(p): how high it is there (F051, the stairs). Its boots then find every step.
## A room asks for it with own_body = true. He throws a real shadow, but not from the lamp in his own hand.
const Maker:=preload("res://scripts/rooms/maker.gd")
const Running:=preload("res://scripts/rooms/running_arms.gd")
const LAYER:=262144
const UNLIT:=524288                    # the same, but the lamp beside his own eyes leaves it alone: a hand held up right in front of it burns white
const HEAD:=preload("res://assets/night/head_shade.res")
static var cut:ArrayMesh               # the shorter jumper, made once
var man:Node3D
var size:=1.
var carry:=0.
var skull:MeshInstance3D
var last=null
var shown:=false
var since:=0
var in_front:=false

func build(room,shadow:bool):
	size=room.eye/Maker.STAND
	scale=Vector3.ONE*size
	man=Maker.new()
	add_child(man)
	for part in man.find_children("*","MeshInstance3D",true,false):
		part.layers=LAYER
		part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for part in man.bones.find_children("*","MeshInstance3D",true,false):
		if not (part.name.begins_with("leg") or part.name.begins_with("boot") or part.name.begins_with("jumper")):
			if part.name.begins_with("neck") and shadow:part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
			else:part.hide()
		if part.name.begins_with("jumper"):
			if cut==null:cut=_shorter(part.mesh)
			part.mesh=cut
	if shadow:
		skull=MeshInstance3D.new()
		skull.mesh=HEAD
		skull.layers=LAYER
		skull.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		man.add_child(skull)
	room.torch.shadow_caster_mask&=~(LAYER|UNLIT)
	room.torch.light_cull_mask&=~UNLIT
	hide()

func frame(room,dt:float):
	var on:bool=room.t>=room.controls_at and room.exiting<0. and room.scare<0.
	if on!=shown:
		shown=on
		since=0
		visible=false
		man.place()
	if not on:return
	# Put somewhere else in one go: he stands there, he doesn't reach for it with a leg from where he was.
	if last!=null and room.cam.position.distance_to(last)>1.:
		since=0
		visible=false
		man.place()
	last=room.cam.position
	var chest:float=room.chest_at()                 # he looks down: his head turns, his boots stay where they are
	var way:=Basis(Vector3.UP,chest)
	# The eyes sit in front of the neck. A little further back, so he sees down his chest and not into his collar.
	var stairs:bool=room.has_method("boot_floor")
	if stairs:position.y=room.cam.position.y-room.eye+room.tempo.squat      # the slope he goes along; each boot has its own step
	var at:Vector3=(room.cam.position-position+way*Vector3(0,0,.085))/size
	# His knees shake while the soles stay where they are.
	if "shaky" in room and room.shaky>.05:
		var s_:float=smoothstep(.15,1.,room.shaky)*(.35 if room.mild else 1.)*(.6+.4*sin(room.t*3.1)*sin(room.t*1.7))
		at+=way*Vector3(.0075*sin(room.t*55.),0,.0060*sin(room.t*47.+1.))*s_
	var will:={"phase":room.tread/PI-.75,"hands":{},"hang":true,"own":true,"walks":Vector3(room.cam.position.x,0,room.cam.position.z)/size}
	if "square" in room:will["square"]=room.square
	if stairs:will["floor"]=func(p:Vector3)->float:return (room.boot_floor(p*size+position)-position.y)/size
	# Low down he sits back on his heels with his back up, or he would never see his own knees.
	if room.tempo.squat>.01:will["bow"]=-1.15*room.tempo.squat/size
	var arms:Dictionary=room.arms if "arms" in room else {}
	var runs:=0.
	if not "arms" in room:runs=smoothstep(1.75,2.35,room.going)*(1. if "running" in room and room.running else room.tempo.hurry)
	for side in [-1,1]:
		var busy:=false
		if arms.has(side):
			var a=arms[side]
			busy=a._weight>.01 and a.arm.visible
			if busy:
				var there:Transform3D=global_transform.affine_inverse()*a.arm.global_transform
				will.hands[side]={"raise":smoothstep(0.,.8,a._weight),"place":there.orthonormalized(),"curls":a.curl.duplicate()}
		man.hands[0 if side<0 else 1].visible=not busy
		if runs>.01 and not busy:
			var q:=Running.pose(room.tread,side)
			var there:Transform3D=global_transform.affine_inverse()*(room.cam.global_transform*Transform3D(q[1],q[0]))
			will.hands[side]={"raise":runs,"place":there.orthonormalized(),"curls":[q[2],q[2]+.03,q[2]+.06,q[2]+.08,Running.THUMB]}
	if (runs>.02)!=in_front:                             # his hands hang out of sight at that moment
		in_front=runs>.02
		for h in man.hands:
			for part in h.find_children("*","MeshInstance3D",true,false):part.layers=UNLIT if in_front else LAYER
	if room.loose!=null and room.loose.held!=null and not will.hands.has(1):
		# His own hand goes round what he carries.
		carry=move_toward(carry,1.,dt*5.)
		will.hands[1]={"aim":global_transform.affine_inverse()*(room.loose.held.global_position as Vector3),"raise":smoothstep(0.,1.,carry),"grip":smoothstep(.6,1.,carry)}
	else:carry=0.
	man.step(dt,at,chest,clampf(room.pitch,-.5,.4),will)
	since+=1
	if since==4:show()          # by now his arms hang where they should
	if skull:skull.transform=man._pose("Head")*(man.rests["Head"] as Transform3D).affine_inverse()

## The room has put him somewhere else that looks the same (the stairs go round again): his feet come along, and nothing is seen of it.
func shift(by:Vector3):
	if last==null:return
	last+=by
	var d:=Vector3(by.x,0,by.z)/size
	man._was+=d
	for f in man.feet:
		for k in ["at","from","to"]:f[k]+=d

## Its shoulders stood out like a coat hanger, and it hung to the middle of his thighs. Everything below the waist is drawn up to the hips and in a little; the sleeves stay as they are.
func _shorter(from:Mesh)->ArrayMesh:
	var sleeves:=[man.bones.find_bone("LeftArm"),man.bones.find_bone("RightArm")]
	var a:=from.surface_get_arrays(0)
	var points:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
	var who=a[Mesh.ARRAY_BONES]
	var much=a[Mesh.ARRAY_WEIGHTS]
	var n:int=who.size()/points.size()
	for i in points.size():
		var v:=points[i]
		if absf(v.x)>.115 and v.y>-.34:                   # shoulders are round, and slope down from the neck
			var c:=Vector3(signf(v.x)*.172,-.292,.016)
			var d:=v-c
			var r:=lerpf(.115,.074,smoothstep(.115,.165,absf(v.x)))
			if d.y>-.02 and d.length()>r:points[i]=v.lerp(c+d.normalized()*r,smoothstep(-.02,.02,d.y))
		if v.y>-.60:continue
		var arm:=0.
		for j in n:
			if who[i*n+j] in sleeves:arm+=much[i*n+j]
		var k:=1.-smoothstep(.1,.6,arm)
		var low:=smoothstep(-.60,-.92,v.y)
		points[i]=v.lerp(Vector3(v.x*(1.+.02*low),-.60+(v.y+.60)*.69,(v.z-.012)*(1.+.06*low)+.012),k)
	a[Mesh.ARRAY_VERTEX]=points
	var m:=ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a,[],{},from.surface_get_format(0)&Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS)
	return m
