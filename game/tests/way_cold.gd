extends SceneTree
## One 3D room opened the way the F9 list opens it, in real time, alone (no --fixed-fps): how long the table stands still, and every picture over 25 ms.
##   -s tests/way_cold.gd -- F002 [secs inside, 6]
var m
var was := 0
var rows := {}
var order := []
var t0 := 0
var had := []
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	call_deferred("run")
func _process(_dt):
	var now := Time.get_ticks_usec()
	if t0:
		var h = here()
		var k := "table"
		if is_instance_valid(h): k = "still" if not h.visible else ("way in" if crossing(h) else "room")
		if not rows.has(k):
			rows[k] = []
			order.append(k)
		rows[k].append((now-was)/1000.)
		# What the card made in that picture: programs for meshes, surfaces, what is drawn (these are waited for), and better ones for later
		var made := []
		for i in 5: made.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_CANVAS+i))
		if now-was > 30000 and "why" in OS.get_cmdline_user_args():
			var d := []
			for i in 5: d.append(made[i]-(had[i] if had else 0))
			print("SLOW %s at %d: %d ms, canvas mesh surface draw better %s, things %d" % [k, Time.get_ticks_msec()-t0, (now-was)/1000, d, h.view.get_child_count() if is_instance_valid(h) and "view" in h else 0])
		had = made
	was = now
	return false
func here():
	return m.dive_room if is_instance_valid(m.dive_room) else (m.meta.hall if m.meta else null)
func crossing(h) -> bool:
	return "from_table" in h and is_instance_valid(h.from_table) and not h.from_table.over or "way_over" in h and h.way_over.visible
func run():
	preload("res://scripts/rooms/room.gd").leave_mouse = true
	var a := OS.get_cmdline_user_args()
	m = load("res://main.tscn").instantiate()
	m.skip_menu = true
	m.save_path = "user://test_save.json"
	root.add_child(m)
	load("res://scripts/core/first_light.gd").strike(m)
	m.menus.outside_ok = false
	m.mic.allowed = false
	m.tut = -1
	await create_timer(3.).timeout
	t0 = Time.get_ticks_msec()
	if a[0] == "F001": m.meta._start_hall(true, true)
	elif a[0] == "M008": m.open_dive("Shop")
	else: m.fears.open_room(a[0], true)
	while not is_instance_valid(here()) or not here().visible:
		if Time.get_ticks_msec()-t0 > 40000 or not is_instance_valid(here()) and Time.get_ticks_msec()-t0 > 3000:
			print("FAIL ", a[0], " does not open")
			quit(1)
			return
		await process_frame
	var r = here()
	while is_instance_valid(r) and crossing(r): await process_frame
	await create_timer(float(a[1]) if a.size() > 1 else 6., true, false, true).timeout
	t0 = 0
	var out := ""
	for k in order:
		var v: Array = rows[k]
		var sum := 0.
		var slow := []
		for x in v:
			sum += x
			if x > 25.: slow.append(int(x))
		var s := v.duplicate()
		s.sort()
		var n := slow.size()
		slow.sort()
		slow.reverse()
		out += " | %s %.1fs mid %.1f, %d over 25: %s" % [k, sum/1000., s[s.size()/2], n, ",".join(slow.slice(0,6).map(func(x): return str(x)))]
	print("WAY ", a[0], out)
	print("PASS way_cold")
	quit()
