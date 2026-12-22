extends SceneTree

var m
var board: SubViewport
var sheet := Image.create_empty(960, 288, false, Image.FORMAT_RGBA8)

func _init() -> void:
	board = SubViewport.new()
	board.size = Vector2i(640, 360)
	board.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(board)
	m = load("res://main.tscn").instantiate()
	m.skip_menu = true
	m.save_path = "user://frames_%d.json" % Time.get_ticks_usec()
	board.add_child(m)
	await process_frame
	m.menus.outside_ok = false
	m.tut = -1
	m.round_n = 3
	m.start_round()
	m.cur = [2, 2, 1, 3, 4]
	m.held[0] = true
	m.say("June drew another chair. Who's it for?", "happy")
	m.bubble_lbl.visible_characters = -1
	m.refresh()
	await snap("seat")
	m.meta.open_chat()
	await snap("chat")
	m.meta.archive.select(0)
	await create_timer(1.1).timeout
	await snap("terminal")
	m.meta._close_console()
	Engine.time_scale = 2.0
	m.morph.any_stage = true
	m.morph.test_hold = 1
	m.morph.tear_next()
	for k in 10:
		await create_timer(0.84).timeout
		await crop(k)
	while m.morph.busy:
		await process_frame
	m.round_n += 1
	for k in 10:
		await create_timer(0.57).timeout
		await crop(k + 10)
	while m.morph.busy:
		await process_frame
	m.round_n += 1
	for k in 10:
		await create_timer(0.66).timeout
		await crop(k + 20)
	sheet.save_png("res://../.godot-check/motion.png")
	while m.morph.busy:
		await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(m.save_path))
	await preload("res://tests/finish_audio.gd").drain(m)
	print("PASS captures")
	quit()

func snap(id: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	board.get_texture().get_image().save_png("res://../.godot-check/" + id + ".png")

func crop(i: int) -> void:
	await RenderingServer.frame_post_draw
	var im := board.get_texture().get_image()
	im.convert(Image.FORMAT_RGBA8)
	sheet.blit_rect(im, Rect2i(0, 0, 96, 96), Vector2i(i % 10 * 96, i / 10 * 96))

