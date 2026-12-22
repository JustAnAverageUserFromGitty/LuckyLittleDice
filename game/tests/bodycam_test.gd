extends SceneTree
## Release 003 Phase 1: the dark ocean, the torch and the bodycam, photographed from the running game.
## Run windowed, with APPDATA pointing inside .wipe-check/m008/, and --audio-driver Dummy.
var m
var room
var failed := false
const OUT := "res://../.wipe-check/m008/r3_"

func check(ok: bool, what: String):
	if not ok:
		printerr("FAIL ",what)
		failed = true
	else: print("PASS ",what)

func snap(tag: String):
	for i in 4: await process_frame
	await RenderingServer.frame_post_draw
	var im := root.get_texture().get_image()
	im.save_png(OUT+tag+".png")
	await process_frame

func advance(seconds: float, step := .05):
	for i in roundi(seconds/step):
		# An offscreen test window may lose focus; the room would rightly pause itself.
		if room.unfocused: room._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
		room.resting = false
		room.last_tick = Time.get_ticks_msec()
		room._process(step)
		if i%4==0: await process_frame

func pose(at: Vector3, p: float, y: float):
	room.cam.position = at
	room.pitch = p
	room.yaw = y
	room.velocity = Vector3.ZERO
	room.cam_kit.started = false

func open(entry: String):
	if is_instance_valid(m.dive_room):
		m.dive_room.leave(false)
		for i in 300:
			if not is_instance_valid(m.dive_room): break
			await process_frame
	m.open_dive(entry)
	for i in 6: await process_frame
	room = m.dive_room

## The shark's whole route, body and girth included, must stay out of every wreck structure.
## World boxes of a mesh, or of each instance of a multimesh (one box for a whole multimesh
## would cover the open water between a tilted ship's containers).
func boxes_of(n: Node) -> Array:
	if n is MeshInstance3D and n.mesh:
		var hull: Node3D = room.world.wreck.landmarks.ship
		# The ship's lofted hull: test against its own tilted frame, not its loose world box.
		return [n.global_transform*n.get_aabb()] if not (hull.is_ancestor_of(n) and n.get_aabb().size.x>100.) else hull_slices(n)
	if n is MultiMeshInstance3D and n.multimesh and n.multimesh.mesh:
		var out := []
		var local: AABB = n.multimesh.mesh.get_aabb()
		for i in n.multimesh.instance_count:
			out.append(n.global_transform*n.multimesh.get_instance_transform(i)*local)
		return out
	return []

## The long hull as 20 m slices, each boxed in world space: close to its real shape.
func hull_slices(n: MeshInstance3D) -> Array:
	var out := []
	var b: AABB = n.get_aabb()
	var x := b.position.x
	while x < b.end.x:
		out.append(n.global_transform*AABB(Vector3(x,b.position.y,b.position.z),Vector3(20.,b.size.y,b.size.z)))
		x += 20.
	return out

func shark_clear() -> bool:
	var boxes := []
	for n in room.world.wreck.find_children("*","GeometryInstance3D",true,false):
		for box in boxes_of(n):
			if box.size.length()>1.: boxes.append([box,n.name])
	var ok := true
	var shark = room.world.shark
	var metres := 0.
	while metres<shark.STRAIGHT:
		var at: Array = shark.route(metres)
		var nose: Vector3 = at[1]
		var half: float = shark.LENGTH*.5
		for along in range(-int(half),int(half)+1,5):
			var girth: float = shark.SIZE*.52*sqrt(maxf(0.,1.-pow((along-1.)/half,2)))
			for side in [Vector3.ZERO,Vector3.UP*girth,Vector3.DOWN*girth,nose.cross(Vector3.UP).normalized()*girth,-nose.cross(Vector3.UP).normalized()*girth]:
				var p: Vector3 = at[0]+nose*along+side
				for b in boxes:
					if b[0].has_point(p):
						printerr("shark at %.0f m touches %s at %s %s"%[metres,b[1],p,b[0]])
						return false
		# Fins and tail reach far past the body. Nothing else is in the water during the crossing
		# (acts.gd, checked in dive_test), so what they must never touch is the shot line.
		var flat := nose.cross(Vector3.UP).normalized()
		for tip in shark.reach():
			var q: Vector3 = at[0]+nose*tip.x+flat*tip.z+flat.cross(nose)*tip.y
			for k in range(440,600,3):
				if room.line_at(k).distance_to(q)<6.:
					printerr("shark fin at %.0f m comes within 6 m of the line at %d m"%[metres,k])
					return false
		metres += 2.
	return ok

func whale_clear() -> bool:
	var wreck = room.world.wreck
	var whale: Node3D = wreck.whale
	for k in 60:
		wreck.whale_t = k*TAU/.045/60.
		wreck._process(0.)
		for n in wreck.find_children("*","GeometryInstance3D",true,false):
			if whale.is_ancestor_of(n): continue
			for box in boxes_of(n):
				var body := AABB()
				for part in whale.find_children("*","MeshInstance3D",true,false):
					body = part.global_transform*part.get_aabb()
				if box.size.length()>1. and box.intersects(body):
					printerr("whale at %s touches %s %s %s"%[whale.global_position,n.name,n.get_parent().name,box])
					return false
	return true

## The shot line must not pass through anything solid (sampled every metre). 1.3 m of room:
## the drawn rope is a smooth curve with slack and sways up to 0.6 m in the current.
func line_clear() -> bool:
	var space: PhysicsDirectSpaceState3D = room.cam.get_world_3d().direct_space_state
	var q := PhysicsShapeQueryParameters3D.new()
	var ball := SphereShape3D.new()
	ball.radius = 1.3
	q.shape = ball
	var total: float = room.line_len[-1]
	var s := 0.
	while s < total-4.:
		q.transform = Transform3D(Basis.IDENTITY, room.line_at(s))
		var hit := space.intersect_shape(q, 1)
		if not hit.is_empty():
			printerr("line at %.0f m %s touches %s"%[s, room.line_at(s), hit[0].collider.get_parent().name])
			return false
		s += 1.
	return true

## Swim straight at the hull for four seconds: the diver must stop at its plating.
func diver_stops_at_hull() -> bool:
	pose(Vector3(1,-62,-150), 0., -PI*.5)
	room.autopilot = Vector3(0,0,-1)
	await advance(8.)
	room.autopilot = Vector3.ZERO
	var space: PhysicsDirectSpaceState3D = room.cam.get_world_3d().direct_space_state
	var q := PhysicsShapeQueryParameters3D.new()
	var ball := SphereShape3D.new()
	# The body is 0.45 m; allow 10 cm of contact skin, but never the lens inside the plating.
	ball.radius = .35
	q.shape = ball
	q.transform = Transform3D(Basis.IDENTITY, room.cam.position)
	print("diver after swimming at the hull: ", room.cam.position, " contact ", space.get_rest_info(q))
	return room.cam.position.x > 2. and space.intersect_shape(q, 1).is_empty()

## Keeps one flare burning at a steady point of its life, so shots compare fairly.
func flare_on(on := true):
	if not on:
		if room.flare: room.flare.burn = 999.
		return
	if not (room.flare and room.flare.lit()):
		room.flares_left = 12
		room.light_flare()
	room.flare.burn = 12.

## Auto exposure in motion: look into open water, swing the torch onto the hull, hold, swing
## back. Prints the frame's mean brightness every quarter second.
func exposure_pan():
	var line := "exposure pan (mean sRGB 0-255):"
	var at := Vector3(1,-58,-83)
	for step in 44:
		var t := step*.25
		# 0-3 s open water, 3-4 s turn to the hull, 4-7 s hold, 7-8 s turn back, 8-11 s water.
		var k := smoothstep(3.,4.,t)*(1.-smoothstep(7.,8.,t))
		pose(at, 0., lerp_angle(PI*.5, -PI*.5, k))
		room.cam_kit.started = true
		room.cam_kit.look = Vector3(0., lerp_angle(PI*.5, -PI*.5, k), 0.)
		await advance(.25)
		await RenderingServer.frame_post_draw
		var im := root.get_texture().get_image()
		im.resize(64,36)
		var sum := 0.
		for y in 36:
			for x in 64:
				var c := im.get_pixel(x,y)
				sum += (c.r+c.g+c.b)/3.
		line += " %d" % roundi(sum/(64*36)*255.)
	print(line)

func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/m008/"):
		quit(2)
		return
	call_deferred("exercise")

func exercise():
	m = load("res://main.tscn").instantiate()
	m.skip_menu = true
	m.save_path = "user://test_save.json"
	root.add_child(m)
	await process_frame
	m.menus.outside_ok = false
	var tag := "clean"
	for filter in [0,2]:
		m.menus.camera_filter = filter
		tag = "clean" if filter==0 else "tape"
		await open("Dive")
		check(is_instance_valid(room) and room.scene=="Dive","dive opens")
		check(room.cam_kit.name_in_use=="underwater" and room.cam.environment.volumetric_fog_enabled,"underwater profile")
		room.guide = false
		await advance(1.)
		if filter==0:
			check(not room.world.wreck.stages.ship.visible and not room.world.wreck.stages.statue.visible,"nothing shown before the diver reaches it")
			pose(Vector3(0,-6,-4), -.1, 0.)
			await advance(1.6)
			await snap(tag+"_d1_jump_in_dark")
			flare_on()
			room.flare.burn = .5
			await advance(.6)
			await snap(tag+"_d2_flare_struck")
		room.reached = 1e4
		await advance(1.)
		if filter==0: check(shark_clear(),"shark route clears every structure")
		if filter==0: check(whale_clear(),"whale route clears every structure")
		if filter==0: check(line_clear(),"shot line clears every structure")
		if filter==0: check(await diver_stops_at_hull(),"diver stops at the hull")
		var marks: Dictionary = room.world.wreck.landmarks
		var head: Vector3 = marks.statue.global_position+Vector3.UP*1.62*marks.statue.scale.y
		var shots := [
			# Gate 1 places, moved with the ship (-12,-21,-38); the rest follow their landmark.
			["1_near_surface_buoy", Vector3(4,-6,-8), Vector3(9,-2.5,-14)],
			["2_near_hull_side", Vector3(1,-58,-83), Vector3(13,-58,-83)],
			["3_near_stern_name", Vector3(21,-58,-36), Vector3(24,-58,-50)],
			["4_near_containers", Vector3(9,-42,-100), Vector3(21,-47,-104)],
			["5_near_sailing_wreck", marks.sailing.global_position+Vector3(-16,6,14), marks.sailing.global_position],
			["6_mid_platform_machinery", marks.machinery.global_position+Vector3(24,4,18), marks.machinery.global_position],
			["7_mid_beacon_mitten", room.DROP+Vector3(1.2,1.4,3.2), room.DROP],
			["8_far_statue", room.line_at(room.line_len[7]+20.), head],
			["9_far_columns_ship", marks.perched.global_position+Vector3(-70,-12,45), marks.perched.global_position],
			# The directive's compositions.
			["c1_wreck_beneath", Vector3(16,-31,-124), Vector3(24,-55,-134)],
			["c2_hull_rising", Vector3(-8,-95,-148), Vector3(14,-35,-150)],
			["c3_industry_distance", room.line_at(room.line_len[5]), marks.machinery.global_position],
			["c4_statue_reveal", head+Vector3(34,-22,38), head+Vector3(0,-10,0)],
			["c6_rope_and_giant", room.DROP+Vector3(4,-2,10), head+Vector3(0,-30,0)],
			["c7_ladder_on_leg", Vector3(-25,-74,-397), Vector3(-32,-80,-406)],
			["c8_jacket_bracing", Vector3(-18,-132,-402), Vector3(-62,-74,-430)],
		]
		for shot in shots:
			if filter==2 and not shot[0] in ["2_near_hull_side","3_near_stern_name","7_mid_beacon_mitten","c2_hull_rising"]: continue
			var d: Vector3 = (shot[2]-shot[1]).normalized()
			pose(shot[1],asin(d.y),atan2(-d.x,-d.z))
			flare_on()
			await advance(1.6)
			await snap(tag+"_"+shot[0])
		if filter==0:
			var whale: Node3D = room.world.wreck.whale
			var at: Vector3 = whale.global_position
			var eye := at+Vector3(-42,-32,10)
			var d := (at-eye).normalized()
			pose(eye,asin(d.y),atan2(-d.x,-d.z))
			await advance(.3)
			await snap(tag+"_c5_unknown_shape")
			for view in [["s1_shark_beside", Vector3(-12,-15,43)], ["s2_shark_overhead", Vector3(6,-40,15)]]:
				room.crossing = 4.
				await advance(.1)
				var sp: Vector3 = room.world.shark.global_position+room.world.shark.global_basis.x*room.world.shark.SPEED*.7
				var d2: Vector3 = (sp-(sp+view[1])).normalized()
				pose(sp+view[1],asin(d2.y),atan2(-d2.x,-d2.z))
				await advance(.6)
				await snap(tag+"_"+view[0])
			# Shape review only (not what the player sees): the hull lit by the old bench torch
			# from a distance, so its form can be judged.
			flare_on(false)
			room.torch.visible = true
			room.torch_power = 120.
			room.torch.spot_range = 90.
			for view in [["r1_stern_shape", Vector3(-6,-70,-22), Vector3(26,-62,-56)],
					["r2_bow_shape", Vector3(-4,-62,-372), Vector3(26,-64,-336)],
					["r3_house_funnel", Vector3(-20,-30,-40), Vector3(14,-34,-66)]]:
				var dv: Vector3 = (view[2]-view[1]).normalized()
				pose(view[1],asin(dv.y),atan2(-dv.x,-dv.z))
				await advance(1.)
				await snap(tag+"_"+view[0])
			room.torch.visible = false
			room.torch_power = 15.
			room.torch.spot_range = 34.
						# What the diver on the line actually sees: the shark overhead, against the last light.
			room.crossing = (220.-16.)/room.world.shark.SPEED
			await advance(.1)
			var from: Vector3 = room.line_at(room.line_len[8])
			var d3: Vector3 = (room.world.shark.global_position-from).normalized()
			pose(from,asin(d3.y),atan2(-d3.x,-d3.z))
			await advance(.6)
			await snap(tag+"_s3_shark_from_line")
			await exposure_pan()
	room.leave(false)
	for i in 300:
		if not is_instance_valid(m.dive_room): break
		await process_frame
	check(not is_instance_valid(m.dive_room),"room closes")
	await preload("res://tests/finish_audio.gd").drain(m)
	quit(1 if failed else 0)
