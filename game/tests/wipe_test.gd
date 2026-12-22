extends SceneTree
var m
var board: SubViewport

func snap(name: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	board.get_texture().get_image().save_png("res://../docs/" + name + ".png")

func _init() -> void:
	if not OS.get_user_data_dir().replace("\\", "/").contains("/.wipe-check/"):
		quit(1)
		return
	board = SubViewport.new()
	board.size = Vector2i(640,360)
	board.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(board)
	m = load("res://main.tscn").instantiate()
	m.skip_menu = true
	m.save_path = "user://slot2.json"
	board.add_child(m)
	await process_frame
	m.menus.outside_ok = false
	m.tut = -1
	m.do_score()
	assert(m.bubble_lbl.text == "...")
	await create_timer(1.55).timeout
	assert(m.bubble_lbl.text.contains("Roll first"))
	m.hz.answers.blood = 0.54
	m.hz.answers.flood = 0.33
	m.hz.answers.wounds = 1
	m.hz.answers.sewn = 1
	m.phase = "shop"
	var mute := AudioServer.is_bus_mute(0)
	m.next_round()
	assert(m.round_n == 2 and not m.morph.busy and m.morph.blood() > 0)
	m._end_run("Oops", "Round %d Best %d")
	assert(m.phase == "over" and not m.morph.busy)
	m.retry_after_loss()
	assert(m.round_n == 1 and m.phase == "play")
	assert(m.morph.busy and AudioServer.is_bus_mute(AudioServer.get_bus_index("Music")))
	await create_timer(0.6).timeout
	m.morph.cancel_wipe()
	assert(AudioServer.is_bus_mute(0) == mute and not m.morph.busy)
	assert(m.morph.begin_wipe())
	m.morph.wipe.route = "plain"
	await create_timer(3.2).timeout
	await snap("wiping")
	await create_timer(7.5).timeout
	await snap("wiping-late")
	await create_timer(5.1).timeout
	assert(not m.morph.busy and m.morph.blood() == 0 and m.morph.flood() == 0 and m.morph.pool.is_empty())
	assert(AudioServer.is_bus_mute(0) == mute)
	await snap("wiped")
	for route in ["spray","smash"]:
		m.hz.answers.blood = .4
		assert(m.morph.begin_wipe())
		var w = m.morph.wipe
		w.route = route
		w.elapsed = 17.93 if route == "spray" else 19.45
		await create_timer(.73).timeout
		await snap("stain-"+route)
		if route == "smash":
			assert(m.meta.G.lcd_count == m.endings.real_count())
			await create_timer(2.15).timeout
			await snap("lcd-black")
			await create_timer(2).timeout
			await snap("signout")
		await create_timer(3.1).timeout
		assert(not m.morph.busy and m.morph.blood() == 0)
	print("PASS spray and smash returned to play")
	m.menus.toggle_dev()
	await snap("dev-reset")
	m.menus._confirm_wipe()
	await snap("confirm-reset")
	m.menus._cancel_wipe()
	assert(FileAccess.file_exists(m.save_path))
	m.menus._confirm_wipe()
	for item in m.menus.RESET_FILES + ["untouched.txt"]:
		var path := "user://" + str(item)
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path.get_base_dir()))
		var f := FileAccess.open(path, FileAccess.WRITE)
		f.store_string("{}")
		f.close()
	m.menus._erase_progress()
	for item in m.menus.RESET_FILES:
		assert(not FileAccess.file_exists("user://" + item))
	assert(FileAccess.file_exists("user://untouched.txt"))
	print("PASS delayed response, cleanup, mute restoration, reset and unrelated file")
