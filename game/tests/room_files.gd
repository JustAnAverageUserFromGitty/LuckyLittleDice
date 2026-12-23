extends SceneTree
## Which files does a room read from the disk while it is made? Writes user://files_<ID>.json; tools/room_files.py puts them together into
## scripts/core/room_files.json, and room_prep.gd has them read in the background first.   -s tests/room_files.gd -- F042     (one room, a renderer)
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	call_deferred("run")
func all(dir: String, into: Array):
	for f in ResourceLoader.list_directory(dir):
		if f.ends_with("/"): all(dir+f, into)
		elif f.get_extension() in ["glb","gltf","png","jpg","webp","exr","hdr","wav","ogg","mp3","res","tres","obj"]: into.append(dir+f)
func run():
	var Room = load("res://scripts/rooms/room.gd")
	Room.leave_mouse = true
	var m = load("res://main.tscn").instantiate()
	m.skip_menu = true
	m.save_path = "user://test_save.json"
	root.add_child(m)
	m.menus.outside_ok = false
	m.mic.allowed = false
	m.tut = -1
	await create_timer(1.).timeout
	var files := []
	all("res://assets/", files)
	all("res://audio/", files)
	var before := {}
	for f in files: if ResourceLoader.has_cached(f): before[f] = true
	var id: String = OS.get_cmdline_user_args()[0]
	var path: String = {"F001": "res://scripts/hall.gd", "M008": "res://scripts/cinema/out_of_reach_intro.gd"}.get(id, m.fears.Registry.room_path(id))
	var res = load(path)
	var room = res.instantiate() if res is PackedScene else res.new()
	m.meta.add_child(room)
	if id != "F001": m.fears.ready_room(room, id)
	room.make_fast = true
	if id == "M008": room.entry = "Shop"
	room.start(m, true)
	var t := Time.get_ticks_msec()
	while not room.made_ready and Time.get_ticks_msec()-t < 40000: await process_frame
	if id == "M008":                 # the boat comes after the build
		room.go_on()
		await create_timer(2.).timeout
	var mine := []
	for f in files: if not before.has(f) and ResourceLoader.has_cached(f): mine.append(f.trim_prefix("res://"))
	var out := FileAccess.open("user://files_%s.json" % id, FileAccess.WRITE)
	out.store_string(JSON.stringify({"room": room.get_script().resource_path.get_file(), "files": mine}))
	out.close()
	print("PASS room_files %s: %d files, ready %s" % [id, mine.size(), room.made_ready])
	quit()
