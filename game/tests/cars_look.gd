extends SceneTree
## The parked cars as one walks past them, and the women in dresses from behind, in the real street.   -s tests/cars_look.gd      user://cars_NN.jpg
const Town := preload("res://scripts/rooms/scopo_town.gd")
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	call_deferred("run")
func run():
	root.size = Vector2i(1280,720)
	var cam := Camera3D.new()
	root.add_child(cam)
	cam.fov = 62.
	cam.near = .03
	var town = Town.new(root)
	town.build(cam)
	town.populate()
	var n := 0
	var cars := root.find_children("*","MeshInstance3D",true,false).filter(func(m): return m.mesh and m.mesh.resource_name.get_file() in ["saloon","estate","hatch"] or str(m.name) in ["saloon","estate","hatch"])
	print("CARS ", cars.size())
	for c in ([] if "folk" in OS.get_cmdline_user_args() else cars):
		var a: Vector3 = c.global_position
		var out: Vector3 = c.global_basis.z*(3.9 if n%2 == 0 else -3.9)+c.global_basis.x*(2.7 if n%4 < 2 else -2.7)
		cam.look_at_from_position(a+out+Vector3(0,1.6,0),a+Vector3(0,.62,0))
		await shoot(town,cam,8)
		root.get_texture().get_image().save_jpg("user://cars_%02d.jpg"%n,.92)
		n += 1
	var seen := 0
	for f in town.folk:
		var glb: String = f.p.get_child(0).scene_file_path.get_file().get_basename() if f.p.get_child_count() else ""
		if not glb in ["woman_dress","girl","woman_blouse"]: continue
		var p: Node3D = f.p
		await shoot(town,cam,20,p)
		root.get_texture().get_image().save_jpg("user://cars_%02d.jpg"%n,.92)
		n += 1
		seen += 1
		if seen > 5: break
	print("PASS cars_look ", n, " pictures")
	quit()
func shoot(town,cam: Camera3D,frames: int,behind: Node3D = null):
	for k in frames:
		for f in town.folk:
			f.owed = 0.
			f.turn = 5
			f.frame(1/30.,cam.global_position)
		if behind: cam.look_at_from_position(behind.global_position-behind.global_basis.z*2.6+Vector3(.5,1.55,0),behind.global_position+Vector3(0,.95,0))
		await process_frame
	await RenderingServer.frame_post_draw
