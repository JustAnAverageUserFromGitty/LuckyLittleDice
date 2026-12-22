extends SceneTree
var main
func _init() -> void:
	main = load("res://main.tscn").instantiate()
	main.save_path = "user://test_save.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_save.json"))  # a clean start, every time
	main.skip_menu = true
	root.add_child(main)
	await create_timer(0.8).timeout
	main.tut = -1
	main.runs = 3
	main.phase = "play"
	var h = main.hiccup
	h.slip("Don't leave me h", "Don't forget to keep your sixes!")
	await create_timer(0.5).timeout
	print("mid-slip: '", main.bubble_lbl.text, "'")
	await create_timer(0.6).timeout
	print("deleting: '", main.bubble_lbl.text, "'")
	await create_timer(0.8).timeout
	print("after: '", main.bubble_lbl.text, "'  slipping ", h.slipping)
	for k in 5:
		h.glitch(k)
		await create_timer(0.3).timeout
	print("glitches ok, goal: ", main.goal_lbl.text, "  names: ", main.name_lbls.map(func(l): return l.text))
	var n := 0
	for k in 300:
		h.cool = 0
		if h.after_score():
			n += 1
			h.slipping = false
	print("slips in 300 scored hands at act ", h.act(), ": ", n, "   srun: ", main.srun())
	quit()
