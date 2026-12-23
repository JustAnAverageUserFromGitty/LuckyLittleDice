extends SceneTree
## M032 clipping probe: plays the real take and reports when the father's body or June's limbs
## pass into the cabin, the deck fittings or the door. Prints time spans and the part touched.
## Run windowed with APPDATA inside .wipe-check/m032/. Exit 1 if anything clips.
var table
var room
var take
var hits := {}      # "who|part" -> [first, last, count]

func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/m032/"):
		quit(2)
		return
	call_deferred("begin")

func begin():
	table = load("res://main.tscn").instantiate()
	table.save_path = "user://test_save.json"
	table.skip_menu = true
	root.add_child(table)
	table.menus.outside_ok = false
	table.mic.allowed = false
	table.tut = -1
	table.phase = "shop"
	table._gen_shop()
	table.refresh()
	await process_frame
	table.dive_armed = true
	table._dive_shop(2.6)
	for i in 600:                              # the room is prepared out of sight first
		if is_instance_valid(table.dive_room) and table.dive_room.room_started:break
		await process_frame
	room = table.dive_room
	room.unfocused = false
	room.sequence.suspended = false
	room.set_process(false)
	take = room.take
	_solidify()
	for i in 3: await physics_frame
	if OS.get_environment("MAP") != "": _map()
	var t := 0.
	while t < 125.1 and room.take != null:
		frame(1./24.)
		t = float(room.sequence.time)
		await physics_frame
		_probe(t)
	var bad := 0
	var keys := hits.keys()
	keys.sort()
	for k in keys:
		var h: Array = hits[k]
		print("CLIP %s from %.2f to %.2f s (%d samples)" % [k, h[0], h[1], h[2]])
		bad += 1
	print("M032 clip spans ", bad)
	room.sequence.finish("leave")
	room.set_process(true)
	for i in 400:
		if not is_instance_valid(room): break
		await process_frame
	quit(1 if bad else 0)

func frame(dt: float):
	if room.unfocused:
		room._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
		room.sequence._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	room.last_tick = Time.get_ticks_msec()
	room._process(dt)

## Real triangles for every set and door mesh; the floor is left out (feet stand on it).
func _solidify():
	for root_node in [take.stage]:
		for m in root_node.find_children("*", "MeshInstance3D", true, false):
			if take.june.is_ancestor_of(m) or take.cam.is_ancestor_of(m) or take.standin.is_ancestor_of(m): continue
			if m == take.surf or take.surf.is_ancestor_of(m) or m.mesh == null: continue   # the sea: flat until its shader shapes it
			var box: AABB = m.global_transform*m.get_aabb()
			if box.size.y < .1 and box.end.y <= .01: continue   # deck and floor planks
			var shape = m.mesh.create_trimesh_shape()
			if shape == null: continue
			var body := StaticBody3D.new()
			body.set_meta("part", str(m.get_parent().name)+"/"+str(m.name))
			m.add_child(body)
			var col := CollisionShape3D.new()
			col.shape = shape
			body.add_child(col)

func _hit(who: String, t: float, shape: Shape3D, at: Transform3D):
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = shape
	q.transform = at
	for h in take.stage.get_world_3d().direct_space_state.intersect_shape(q, 8):
		var mesh: Node3D = h.collider.get_parent()
		if not mesh.is_visible_in_tree(): continue   # hidden stand-ins
		var part: String = h.collider.get_meta("part", "?")
		# The father wears the vest and its pull tab: they are on him, not in his way.
		if who.begins_with("June hand") and part.begins_with("Goggles/"): continue   # she carries his mask
		if who.begins_with("father") and (part.begins_with("Vest/") or part.begins_with("Pull/")): continue
		var k := who+" | "+part
		if OS.get_environment("TRACE") != "": print("HIT %.2f %s at %s eye %s" % [t, k, (h.collider as Node3D).global_position, take.cam.global_position.snapped(Vector3.ONE*.01)])
		if not hits.has(k): hits[k] = [t, t, 0]
		hits[k][1] = t
		hits[k][2] += 1

func _probe(t: float):
	var u: float = t-take.WAKE
	# The father: a body capsule under the eyes once he is out of bed (0.22 m radius).
	var eye: Vector3 = take.cam.global_position
	if OS.get_environment("TRACE") != "" and u > 109.8 and u < 111.:
		print("TRACE u %.2f eye %s" % [u, eye.snapped(Vector3.ONE*.01)])
	if u > 58.3 and u < 111.:
		# Feet 1.55 m under the eyes, never below the floor; 0.18 m body radius.
		var body := CapsuleShape3D.new()
		body.radius = .18
		var feet := maxf(eye.y-1.55, .06)
		body.height = maxf(eye.y-.1-feet, .4)
		_hit("father body", t, body, Transform3D(Basis.IDENTITY, Vector3(eye.x, feet+body.height*.5, eye.z)))
	var head := SphereShape3D.new()
	head.radius = .11
	if u > 57.3: _hit("father head", t, head, Transform3D(Basis.IDENTITY, eye))
	# June: hips, head, hands and feet.
	if take.june.visible:
		var joint := SphereShape3D.new()
		joint.radius = .045
		for part in ["pelvis", "Head", "hand_l", "hand_r", "calf_l", "calf_r", "lowerarm_l", "lowerarm_r"]:
			_hit("June "+part, t, joint, Transform3D(Basis.IDENTITY, take.june.point(part)))

## Floor plan of what is solid at knee and hip height (# solid, . free), 5 cm cells.
func _map():
	var ball := SphereShape3D.new()
	ball.radius = .02
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = ball
	var space: PhysicsDirectSpaceState3D = take.stage.get_world_3d().direct_space_state
	for m in take.surf.find_children("*","MeshInstance3D",true,false): print("SEA ", m.global_transform*m.get_aabb())
	for y in [.25, .45, .9, 1.2]:
		print("MAP y=", y, "  x from -1.2 (left) to 1.6, rows z from 1.4 down to -2.2")
		var z := -2.
		while z > -6.4:
			var row := "%6.2f " % z
			var x := -1.2
			while x < 1.6:
				var solid := false
				for yy in [y-.2, y, y+.2]:
					q.transform = Transform3D(Basis.IDENTITY, Vector3(x, yy, z))
					for h in space.intersect_shape(q, 4):
						if h.collider.get_parent().is_visible_in_tree(): solid = true
				row += "#" if solid else "."
				x += .05
			print(row)
			z -= .05
