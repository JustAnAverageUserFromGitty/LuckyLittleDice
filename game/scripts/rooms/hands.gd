extends Node3D
## One of the father's arms, for first-person scenes. Model: tools/build_hands.py.
## This node is the palm: the fingers point along -Z, the palm faces down, and the thumb is inside.
## reach() puts the hand somewhere and bends the arm back to his shoulder. fold() closes the fingers.

const ARM := preload("res://assets/night/father_arm.glb")
const SKIN := preload("res://scripts/rooms/skin.gdshader")
const WOOL := preload("res://scripts/rooms/wool.gdshader")
const FINGERS := ["index","middle","ring","little"]

var scene := ARM           # the same bones with another skin on them: long_hand.gd
var side := 1              # -1 left, 1 right
var model: Node3D
var bones: Skeleton3D
var fore := 0.0
var upper := 0.0

func make(which: int) -> Node3D:
	side = which
	model = scene.instantiate()
	add_child(model)
	if side>0:
		model.scale = Vector3(-1,1,1)   # the model is a left arm
	bones = model.find_children("*","Skeleton3D",true,false)[0]
	fore = _rest("forearm").origin.distance_to(_rest("upper").origin)
	upper = .30
	for part in model.find_children("*","MeshInstance3D",true,false):
		var paint := ShaderMaterial.new()
		paint.shader = SKIN if str(part.name).begins_with("Hand") else WOOL
		paint.set_shader_parameter("turned",-1. if side>0 else 1.)
		if paint.shader==WOOL:
			paint.set_shader_parameter("thin",.0105)
			paint.set_shader_parameter("wide",.003)     # less, and skin comes through the knit when his wrist bends: tests/cuff_look.gd
			paint.set_shader_parameter("from_top",1.)
		part.material_override = paint
		part.extra_cull_margin = .6
	fold(.2,.2)
	return self

func _rest(bone: String) -> Transform3D:
	return bones.get_bone_global_rest(bones.find_bone(bone))

## 0 is a flat hand and 1 is a fist. spread opens the fingers sideways.
func fold(fingers: float, thumb: float, spread := 0.0) -> void:
	articulate(Vector4.ONE*fingers,thumb,spread)

func articulate(curls: Vector4, thumb: float, spread := 0.0) -> void:
	for i in 4:
		for part in 3:
			_turn(FINGERS[i]+str(part),-[1.35,1.6,1.0][part]*curls[i]*[.92,1.0,1.04,1.06][i],spread*(i-1.5)*.12 if part==0 else 0.0)
	for part in 3:
		_turn("thumb"+str(part),-[.55,.75,.95][part]*thumb,0)

## round: about its own length. Only the thumb does that, to face the fingers.
func _turn(bone: String, bend: float, out: float, round_ := 0.) -> void:
	var i := bones.find_bone(bone)
	bones.set_bone_pose_rotation(i,bones.get_bone_rest(i).basis.get_rotation_quaternion()*Quaternion(Vector3.UP,round_)*Quaternion(Vector3.BACK,out)*Quaternion(Vector3.RIGHT,bend))

## Everything here is in the parent's space. The elbow bends towards `pole`.
func reach(at: Transform3D, shoulder: Vector3, pole: Vector3) -> void:
	transform = at
	var into := (at*model.transform*_above(bones)).affine_inverse()
	var wrist := _rest("hand").origin
	var goal := into*shoulder
	var bend := (into.basis*pole).normalized()
	var line := goal-wrist
	var far := clampf(line.length(),absf(fore-upper)+.01,fore+upper-.004)
	line = line.normalized()
	var along := (fore*fore-upper*upper+far*far)/(2*far)
	var out := (bend-line*bend.dot(line)).normalized()
	var elbow := wrist+line*along+out*sqrt(maxf(0,fore*fore-along*along))
	_aim("forearm",wrist,elbow)
	_aim("upper",elbow,goal)

func _above(n: Node3D) -> Transform3D:
	var t := n.transform
	var up := n.get_parent()
	while up != model:
		t = up.transform*t
		up = up.get_parent()
	return t

func _aim(bone: String, from: Vector3, to: Vector3) -> void:
	var rest := _rest(bone).basis
	var y := (to-from).normalized()
	var swing := Quaternion(rest.y.normalized(),y)
	bones.set_bone_global_pose(bones.find_bone(bone),Transform3D(Basis(swing)*rest,from))
