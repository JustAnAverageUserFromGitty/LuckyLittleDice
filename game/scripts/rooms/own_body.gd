extends Node3D
## His own body under the camera: look down and there are legs, boots that land when the step is heard, arms that swing.
## It is the same man as in the mirrors (maker.gd) without a head, on a layer only his own eyes see.
## A room asks for it with own_body = true. He throws a real shadow, but not from the lamp in his own hand.
const Maker:=preload("res://scripts/rooms/maker.gd")
const LAYER:=262144
var man:Node3D
var size:=1.
var carry:=0.
var skull:MeshInstance3D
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
		if not (part.name.begins_with("leg") or part.name.begins_with("boot") or part.name.begins_with("jumper")):part.hide()
	if shadow:
		# A plain shape is enough for the shadow of a head, and far cheaper than his hair.
		skull=MeshInstance3D.new()
		var ball:=SphereMesh.new()
		ball.radius=.098
		ball.height=.27
		ball.radial_segments=20
		ball.rings=10
		skull.mesh=ball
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
	var way:=Basis(Vector3.UP,room.yaw)
	# The eyes sit in front of the neck. A little further back, so he sees down his chest and not into his collar.
	var at:Vector3=(room.cam.position+way*Vector3(0,0,.085))/size
	var will:={"phase":room.tread/PI-.75,"hands":{}}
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
	man.step(dt,at,room.yaw,clampf(room.pitch,-.5,.4),will)
	since+=1
	if since==4:show()          # by now his arms hang where they should
	if skull:skull.position=Basis(Vector3.UP,0.)*Vector3(0,.055,.075)
