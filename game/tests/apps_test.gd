extends SceneTree
var main
func _init() -> void:
	main = load("res://main.tscn").instantiate()
	main.save_path = "user://test_save.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_save.json"))  # a clean start, every time
	main.skip_menu = true
	root.add_child(main)
	await create_timer(0.8).timeout
	var a = main.meta.apps
	var t0 := Time.get_ticks_msec()
	print("groups open right now: ", a._scan().keys(), "  (", Time.get_ticks_msec() - t0, " ms)")
	main.tut = -1
	main.phase = "play"
	main.hz.fade = [0, 0, 0, 0, 0]
	main.hz.answers["story"] = 0.0
	for runs in [3, 20]:
		main.runs = runs
		for g in ["taskmgr", "stream", "music", "games", "web", "notepad", "maker"]:
			a.reacted.erase(g)
			a._react(g)
			await create_timer(0.1).timeout
			print("run ", runs, " ", g, ": ", main.bubble_lbl.text)
	main.menus.streamer = false
	a._update({"taskmgr": true})
	a._update({})
	print("queue after closing taskmgr: ", a.queue)
	quit()
