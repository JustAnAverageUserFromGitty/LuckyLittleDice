extends SceneTree
## Records one whole tear, start to finish, as a movie (run with --write-movie): Pip tears a piece
## off, decides which friend, the friend fights the needle, you don't help, the stare, the cut.
## Then the next one, where you do help.

var main


func w(t: float) -> void:
	await create_timer(t).timeout


func _init() -> void:
	main = load("res://main.tscn").instantiate()
	main.save_path = "user://test_record.json"
	main.skip_menu = true
	root.add_child(main)
	root.gui_disable_input = true
	await w(0.6)
	main.hz = main.Horror.new()
	main.hz.pname = "max"
	for e in main.meta.EVENTS:
		main.hz.meta.append(e["id"])
	main.runs = 9
	main.new_run()
	await w(0.5)
	main.friends.queue.clear()
	var mo = main.morph
	mo.force = true
	mo.any_stage = true
	mo.next_at = 9999.0
	# She's already done one: this is the second (so it goes to a friend, and she sews first).
	main.hz.answers["wounds"] = 1
	main.hz.answers["sewn"] = 1
	main._rebuild_faces()
	await w(1.0)
	mo.test_hold = 0  # you don't help
	mo.tear_next()
	while mo.busy:
		await w(0.1)
	await w(2.0)
	main.hz.answers["sewn"] = 2
	main._rebuild_faces()
	await w(1.0)
	mo.test_hold = 1  # this time you do
	mo.tear_next()
	while mo.busy:
		await w(0.1)
	await w(3.0)
	print("RECORD_OK")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_record.json"))
	quit()
