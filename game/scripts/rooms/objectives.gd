extends RefCounted
## A list of things to do in a room. add() them, ask near() every frame, finish() on E.

signal finished(id)
signal all_done

var list: Array = []

func add(id: String, label: String, at: Vector3, reach := 1.5) -> void:
	list.append({"id":id,"label":label,"at":at,"reach":reach,"done":false})

## The unfinished thing the player is close to and roughly facing, or {}.
func near(cam: Camera3D) -> Dictionary:
	for item in list:
		var d: Vector3 = (item.at-cam.global_position)*Vector3(1,0,1)
		var look := -cam.global_basis.z*Vector3(1,0,1)
		if not item.done and d.length()<item.reach and look.normalized().dot(d.normalized())>.35:
			return item
	return {}

func finish(id: String) -> void:
	for item in list:
		if item.id == id and not item.done:
			item.done = true
			finished.emit(id)
			if left() == 0:
				all_done.emit()

func left() -> int:
	return list.filter(func(i): return not i.done).size()
