extends SceneTree
## The first start as a player has it: the content warning is up while the card learns the rooms. He presses at once. Whatever stands still
## has to do so before the next page, and nothing after it.   godot --path game -s tests/first_start.gd     (needs a renderer)
var m
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	call_deferred("run")

func run():
	m = load("res://main.tscn").instantiate()
	m.save_path = "user://test_save.json"
	root.add_child(m)
	for i in 3: await process_frame
	var Light = load("res://scripts/core/first_light.gd")
	var b: Button = m.menus.warning.get_children().filter(func(n): return n is Button)[0]
	var before := []
	var after := []
	var last := Time.get_ticks_usec()
	var from := Time.get_ticks_msec()
	b.pressed.emit()
	var waited := -1
	while Time.get_ticks_msec()-from < 40000 and (waited < 0 or Time.get_ticks_msec()-from-waited < 12000):
		await process_frame
		var now := Time.get_ticks_usec()
		if now-last > 34000: (before if waited < 0 else after).append(int((now-last)/1000.))
		last = now
		if waited < 0 and not is_instance_valid(b):
			waited = Time.get_ticks_msec()-from
			print("  busy ", Light.busy)
	print("TIME button waited %d ms, long pictures before %s after %s" % [waited, before, after])
	print("PASS first_start" if waited >= 0 and not Light.busy and after.all(func(t): return t < 150) else "FAIL first_start")
	quit()
