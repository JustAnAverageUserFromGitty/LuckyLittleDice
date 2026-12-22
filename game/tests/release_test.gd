extends SceneTree
## Part 2j: the Good Day, resting, the safe tune (and its one break), runs you didn't play, the copy's wrong memory.


func _init() -> void:
	var main = load("res://main.tscn").instantiate()
	main.save_path = "user://test_release.json"
	main.skip_menu = true
	root.add_child(main)
	await create_timer(0.6).timeout
	main.meta.asking = false
	main.meta.blocker.visible = false
	main.hz = main.Horror.new()
	main.runs = 12
	main.hz.fade[1] = 3
	main.hz.steps = 3
	main.hz.ledger.append({"t": "Tilly's voice", "run": 9, "back": false, "f": 1})
	assert(main.sfx.streams.has("safe"), "safe tune exists")
	# 1. The Good Day: Tilly is back, just for this run, and the stripes are whole.
	main.flashes.dev_next = "good_day"
	main.new_run()
	await create_timer(0.4).timeout
	assert(main.flashes.calm and main.flashes.good_day, "good day is a calm run")
	assert(main.hz.fade[1] == 0, "the lost friend is back for today")
	assert(main.hz.answers.has("good_day"))
	main.meta.asking = false
	main.meta.blocker.visible = false
	if DisplayServer.get_name() != "headless": root.get_viewport().get_texture().get_image().save_png("res://tests/shot_good_day.png")
	print("good day line: ", main.bubble_lbl.text)
	main.runs += 1
	main.new_run()
	await create_timer(0.3).timeout
	assert(main.hz.fade[1] >= 3, "...and gone again the next run")
	assert(not main.flashes.good_day)
	# 2. Rest: costs a roll, drains dread, once per hand.
	main.flashes.calm = false
	main.phase = "play"
	main.busy = false
	main.flashes.dread = 50.0
	var r0: int = main.rolls
	main.flashes.rest()
	assert(main.rolls == r0 - 1 and main.flashes.dread <= 25.0, "rest costs a roll and drains dread")
	main.flashes.rest()
	assert(main.rolls == r0 - 1, "only once per hand")
	await create_timer(0.5).timeout
	if DisplayServer.get_name() != "headless": root.get_viewport().get_texture().get_image().save_png("res://tests/shot_rest.png")
	# 3. The safe tune breaks once, ever.
	main.flashes.quiet_until = 0.0
	main.hz.answers.erase("big_at")
	main.flashes.motif_break()
	await create_timer(4.2).timeout
	assert(main.hz.meta.has("motif_broken"))
	main.runs = 70
	for k in 30:
		main.flashes.calm = true
		main.flashes.prepare_run()
		assert(not main.flashes.motif_break_due, "the safe tune never breaks twice")
	await create_timer(6.0).timeout
	# 4. A run you didn't play.
	main.best = 7
	main.hz.sixes_kept = 30
	main.hz.use[3] = 50
	var runs_before: int = main.runs
	main.flashes.ghost_run()
	assert(main.runs == runs_before + 1 and main.hz.ledger[-1].get("ghost", false))
	print("ghost ledger: ", main.hz.ledger[-1]["t"])
	assert(main.hz.ledger_bbcode().contains("Biscuit"))
	# 5. The copy remembers wrong.
	var mem: String = main.flashes.copy_memory()
	print("copy says: ", mem)
	assert(mem != "" and not mem.contains("run 9?"), "the copy's memory disagrees with the Ledger")
	print("RELEASE_OK")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_release.json"))
	quit()
