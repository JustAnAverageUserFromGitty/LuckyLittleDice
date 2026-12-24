extends Node3D
## His own body under the camera: look down and there are legs, boots that land when the step is heard, arms that swing.
## It is the same man as in the mirrors (maker.gd) without a head, on a layer only his own eyes see.
## What he wears is cut for this view: the jumper ends at his hips, his arms hang, and his shadow has the outline of his own head (tools/head_shade.gd).
## A room asks for it with own_body = true. He throws a real shadow, but not from the lamp in his own hand.
const Maker:=preload("res://scripts/rooms/maker.gd")
const LAYER:=262144
const HEAD:=preload("res://assets/night/head_shade.res")
static var cut:ArrayMesh               # the shorter jumper, made once
var man:Node3D
var size:=1.
var carry:=0.
var skull:MeshInstance3D
var last=null
var shown:=false
var since:=0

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
	room.torch.shadow_caster_mask&=~LAYER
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
	var at:Vector3=(room.cam.position+way*Vector3(0,0,.085))/size
	var will:={"phase":room.tread/PI-.75,"hands":{},"hang":true,"walks":Vector3(room.cam.position.x,0,room.cam.position.z)/size}
	var arms:Dictionary=room.arms if "arms" in room else {}
	for side in [-1,1]:
		var busy:=false
		if arms.has(side):
			var a=arms[side]
			busy=a._weight>.01 and a.arm.visible
			if busy:
				var there:Transform3D=global_transform.affine_inverse()*a.arm.global_transform
				will.hands[side]={"raise":smoothstep(0.,.8,a._weight),"place":there.orthonormalized(),"curls":a.curl.duplicate()}
		man.hands[0 if side<0 else 1].visible=not busy
	if room.loose!=null and room.loose.held!=null and not will.hands.has(1):
		# His own hand goes round what he carries.
		carry=move_toward(carry,1.,dt*5.)
		will.hands[1]={"aim":global_transform.affine_inverse()*(room.loose.held.global_position as Vector3),"raise":smoothstep(0.,1.,carry),"grip":smoothstep(.6,1.,carry)}
	else:carry=0.
	man.step(dt,at,chest,clampf(room.pitch,-.5,.4),will)
	since+=1
	if since==4:show()          # by now his arms hang where they should
	if skull:skull.transform=man._pose("Head")*(man.rests["Head"] as Transform3D).affine_inverse()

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
