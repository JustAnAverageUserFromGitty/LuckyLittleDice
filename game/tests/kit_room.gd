extends "res://scripts/rooms/room.gd"
## The smallest possible room, for kit_test.gd only. Not a fear.

var lever := false
var figure: MeshInstance3D

func _title() -> Array:
	return ["Testophobia","Fear of tests"]

func _build() -> void:
	bounds = Rect2(-2,-6,4,6)
	cam.environment.ambient_light_color = Color("30343c")
	for part in [[Vector3(6,.1,10),Vector3(0,-.05,-4)],[Vector3(6,3,.1),Vector3(0,1.5,-7)]]:
		var mesh := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = part[0]
		mesh.mesh = box
		mesh.position = part[1]
		view.add_child(mesh)
	_lamp(Vector3(0,2.4,-4),"ffd09a",8,1.5)
	figure = MeshInstance3D.new()
	figure.mesh = CapsuleMesh.new()
	figure.position = Vector3(1.2,1,-6)
	shadow_only(figure)
	view.add_child(figure)
	_give_torch()

func _frame(dt: float) -> void:
	_expose(1.0,dt)
	if t<controls_at or exiting>=0:
		return
	walk(dt)
	lurker.update(self,dt)
	if not lever and cam.position.z<-4:
		offer("Pull the lever")

func _press(key: int) -> void:
	if key == KEY_E and not lever and cam.position.z<-4:
		lever = true
		say("It moved.")
