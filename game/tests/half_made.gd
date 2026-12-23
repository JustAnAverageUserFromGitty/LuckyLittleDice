extends SceneTree
## Every 3D room, made ahead as in the story and thrown away half finished, as when the game is closed right then. Nothing may be left over:
## a light nobody frees damages the memory of the exported game while it closes (core/tidy.gd).
## godot --path game --fixed-fps 30 -s tests/half_made.gd -- all | F002 F031 ... [names]     (needs a renderer)
const Registry := preload("res://scripts/fears/registry.gd")
const Tidy := preload("res://scripts/core/tidy.gd")
var bad := 0
var longest := 0
func _init(): call_deferred("run")
func left() -> int: return int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
func run():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"): quit(2); return
	preload("res://scripts/rooms/room.gd").leave_mouse = true
	var m = load("res://main.tscn").instantiate()
	m.save_path = "user://test_save.json"
	m.skip_menu = true
	root.add_child(m)
	for i in 90: await process_frame
	var args := OS.get_cmdline_user_args()
	for entry in preload("res://scripts/core/memories.gd").ORDER:
		var id: String = entry[0]
		if not "all" in args and not id in args: continue
		var path: String = m.dive_path() if id == "M008" else Registry.room_path(id)
		if path == "": print("SKIP ", id); continue
		var res = load(path)
		for wait in (range(14, 44, 2) if "often" in args else [0, 1, 6, 30, 75]):
			var was := left()
			var room = res.instantiate() if res is PackedScene else res.new()
			if wait > 0:
				m.meta.add_child(room)
				m.fears.ready_room(room, id)
				if "preview" in room: room.preview = true
				room.start(m, true)
				for i in wait: await process_frame
			room.free()
			var from := Time.get_ticks_msec()          # as at closing: the jobs finish, and no other picture is drawn
			Tidy.settle()
			longest = maxi(longest, Time.get_ticks_msec()-from)
			if Tidy._running > 0: bad += 1; print("FAIL %s after %d: a job does not finish %s" % [id, wait, Tidy.names])
			Tidy.closing = false
			var more := left()-was
			if more > 0:
				bad += 1
				print("FAIL %s thrown away after %d pictures leaves %d" % [id, wait, more])
				if "names" in args: Node.print_orphan_nodes()
			for i in 6: await process_frame
		print("ROOM ", id)
	print("FAILED half made %d" % bad if bad else "PASS half made, closing waited %d ms at most" % longest)
	quit(bad)
