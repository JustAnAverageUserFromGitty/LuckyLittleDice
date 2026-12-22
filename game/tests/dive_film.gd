extends SceneTree
## Films a scripted swim for review: the shark's crossing, the giant, the eye, then the face on the
## way up. APPDATA inside .wipe-check/m008/. Godot films at the project window size (720p): for 1080p put
## window_width_override/window_height_override in a temporary game/override.cfg. Run with --fixed-fps 30 --write-movie FILE.avi.
const DT := 1./30.
const GIANT := Vector3(-6,-127,-735)
const EYE := Vector3(17.5,-172,-563)
var room
var shots := 0
var shown := 0.

func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/m008/"):
		quit(2)
		return
	call_deferred("begin")

func begin():
	var table = load("res://main.tscn").instantiate()
	table.save_path = "user://test_save.json"
	table.skip_menu = true
	root.add_child(table)
	table.menus.outside_ok = false
	table.mic.allowed = false
	table.tut = -1
	await process_frame
	table.open_dive("Dive")
	for i in 6: await process_frame
	room = table.dive_room
	room.set_process(false)
	room.guide = false
	var s := 471.
	var first := true
	while s < 613.:
		var pace := 1.0 if s < 522. else (1.6 if s < 596. else .7)
		s += pace*DT
		var here: Vector3 = room.line_at(s)+Vector3(.9,.5,0)
		var look: Vector3 = room.line_at(s+14.)
		match room.acts.now:
			"shark": if room.crossing > 20.: look = room.world.shark.global_position
			"giant": look = GIANT
			"eye": look = EYE
		await frame(here, look, first)
		first = false
	# Cut to the way up, the mitten in his hand and the winch pulling.
	room.collected = true
	room.reel = 566.
	room.acts.settle("")
	first = true
	for i in int(34./DT):
		var here: Vector3 = room.line_at(room.reel)+Vector3(.9,.5,0)
		var look := here+Vector3(-40,0,-10)
		if room.staring >= 0.: look = room.world.shark.global_position+room.world.shark.global_basis.x*room.world.shark.LENGTH*.4
		await frame(here, look, first)
		first = false
	room.leave(false)
	room.set_process(true)
	for i in 120:
		if not is_instance_valid(room): break
		await process_frame
	await preload("res://tests/finish_audio.gd").drain(table)
	quit(0)

func frame(here: Vector3, look: Vector3, jump: bool):
	if room.unfocused: room._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	room.last_tick = Time.get_ticks_msec()
	room.title_in = 1e6
	room.resting = false
	room.cam.position = here
	room.velocity = Vector3.ZERO
	var aim := (look-here).normalized()
	var k := 1. if jump else 1.-exp(-DT*1.1)
	room.yaw = lerp_angle(room.yaw, atan2(-aim.x,-aim.z), k)
	room.pitch = lerpf(room.pitch, asin(clampf(aim.y,-.95,.95)), k)
	room._process(DT)
	await process_frame
	shown += DT
	if int(shown/7.) > shots:
		shots = int(shown/7.)
		root.get_texture().get_image().save_png("res://../.wipe-check/m008/film_%02d.png"%shots)
		print("FILM %.0f s act '%s' collected %s staring %.1f crossing %.1f"%[shown,room.acts.now,room.collected,room.staring,room.crossing])
