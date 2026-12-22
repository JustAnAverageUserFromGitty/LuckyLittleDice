extends SceneTree
## Records the heal cycle as a movie (run with --write-movie): a tear, she bandages her whole head
## and stays wrapped for the round, the round ends, the spotlight reveal of the new face.

var main


func w(t: float) -> void:
	await create_timer(t).timeout


func _init() -> void:
	main = load("res://main.tscn").instantiate()
	main.save_path = "user://test_record_wrap.json"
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
	mo.test_hold = 1  # you help
	mo.tear_next()
	while mo.busy:
		await w(0.1)
	# The rest of this round, like that (raw, dripping).
	await w(4.0)
	main.round_n += 1  # the round is over: she wraps it
	await w(0.5)
	while mo.busy or not mo.wrapped():
		await w(0.1)
	await w(6.0)  # a whole round, wrapped
	main.round_n += 1  # that one's over: the reveal
	await w(0.5)
	while mo.busy or mo.wrapped():
		await w(0.1)
	await w(4.0)
	print("RECORD_OK")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_record_wrap.json"))
	quit()
