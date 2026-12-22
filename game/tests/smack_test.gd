extends SceneTree
## Losing streak -> a low roll -> Pip glitches and smacks the worst die onto its best face.
func _init() -> void:
	var main = load("res://main.tscn").instantiate()
	main.save_path = "user://test_save.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_save.json"))  # a clean start, every time
	main.skip_menu = true
	root.add_child(main)
	await create_timer(0.6).timeout
	main.tut = -1
	main.hz.answers.erase("smacks")
	# Build a streak the normal way: 10 runs that end on round 2.
	main.hz.answers["lose_streak"] = 0
	for k in 10:
		main.smack.run_ended(2)
	print("streak: ", main.hz.answers["lose_streak"])
	main.smack.run_ended(7)
	print("after a good run: ", main.hz.answers["lose_streak"])
	for k in 10:
		main.smack.run_ended(3)
	var tries := 0
	var fired := false
	while tries < 40 and not fired:
		tries += 1
		main.smack.new_hand()
		main.smack.this_run = 0
		main.rolls = 3
		main.held = [false, false, false, false, false]
		main.cur = [-1, -1, -1, -1, -1]
		main.do_roll()
		await create_timer(0.5).timeout
		fired = main.smack.active
	var before: Array = main._cur_faces().map(func(f): return int(f["v"]))
	print("fired after %d rolls. dice: %s" % [tries, str(before)])
	await create_timer(0.4).timeout
	if DisplayServer.get_name() != "headless": root.get_viewport().get_texture().get_image().save_png("res://tests/shot_smack_glitch.png")
	while main.smack.active and not main.die_rects.any(func(d): return d.scale.y < 0.9):
		await process_frame
	await create_timer(0.03).timeout
	if DisplayServer.get_name() != "headless": root.get_viewport().get_texture().get_image().save_png("res://tests/shot_smack_hit.png")
	while main.smack.active:
		await process_frame
	await create_timer(1.0).timeout
	var after: Array = main._cur_faces().map(func(f): return int(f["v"]))
	print("after: %s   pip says: %s   busy: %s" % [str(after), main.bubble_lbl.text, main.busy])
	if DisplayServer.get_name() != "headless": root.get_viewport().get_texture().get_image().save_png("res://tests/shot_smack_after.png")
	# Second time, a different line.
	main.smack.this_hand = false
	main.smack.smack(0)
	while main.smack.active:
		await process_frame
	await create_timer(0.3).timeout
	print("second line: ", main.bubble_lbl.text)
	quit()
