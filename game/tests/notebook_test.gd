extends SceneTree
var board: SubViewport
var m

func snap(id: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	await process_frame
	await RenderingServer.frame_post_draw
	board.get_texture().get_image().save_png("res://../docs/" + id + ".png")

func _init() -> void:
	board = SubViewport.new()
	board.size = Vector2i(640, 360)
	board.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(board)
	m = load("res://main.tscn").instantiate()
	m.skip_menu = true
	m.save_path = "user://notebook_%d.json" % Time.get_ticks_usec()
	board.add_child(m)
	await process_frame
	m.tut = -1
	m.menus.outside_ok = false
	assert(m.notebook.pair.is_empty())
	m.round_n = 2
	m.start_round()
	m.refresh()
	m.do_roll()
	await create_timer(0.16).timeout
	assert(m.busy and absf(m.die_rects[0].rotation) > 0.01)
	await snap("throw")
	while m.busy:
		await process_frame
	m.cur = [0,1,2,3,4]
	m.held = [true,false,false,false,false]
	m.notebook.previous = [5,4,3,2,1]
	m.rolls = 0
	m.refresh()
	m.say("June made two moves. Use each once this round, even after the last roll.")
	m.bubble_lbl.visible_characters = -1
	await snap("moves")
	var expected := [[5,1,2,3,4],[0,2,3,4,5],[0,4,3,2,1],[0,0,1,2,3],[0,1,2,3,2],[5,1,2,3,4]]
	for k in 6:
		assert(m.notebook.plan(k) == expected[k])
	await m.notebook.use(0)
	assert(m.cur == expected[0] and m.rolls == 0)
	m.notebook.use(0)
	assert(not m.busy and m.cur == expected[0])
	await m.notebook.use(1)
	m.hold(0)
	assert(not m.held[0])
	m.round_n = 3
	m.start_round()
	m.cur = [1,2,3,4,5]
	await m.notebook.use(1)
	assert(m.tapes.found().has("014"))
	m.phase = "shop"
	m._gen_shop()
	m.refresh()
	await process_frame
	await process_frame
	await snap("shop")
	assert(m.album.link.global_position.y + m.album.link.size.y <= 360)
	m.album.open()
	assert(m.album.visible)
	var deck: Array = m.album.deck.duplicate()
	await m.album.pick(0)
	m.album.pick(deck.find((int(deck[0]) + 1) % 4))
	await create_timer(0.2).timeout
	m.album.close()
	m.album.open()
	await create_timer(0.82).timeout
	assert(m.album.first == -1 and not m.album.locked)
	deck = m.album.deck.duplicate()
	for who in 4:
		await m.album.pick(deck.find(who))
		await m.album.pick(deck.rfind(who))
		if who == 1:
			await create_timer(0.25).timeout
			await snap("album")
	await create_timer(0.3).timeout
	await snap("page")
	assert(m.treat.rolls == 1 and m.hz.answers.album_page == 1)
	m.album.close()
	m.album.open()
	assert(not m.album.visible)
	m.next_round()
	assert(m.round_rolls == 4)
	m.do_roll()
	m.start_round()
	await create_timer(1.0).timeout
	assert(not m.busy and m.cur == [-1,-1,-1,-1,-1])
	DirAccess.remove_absolute(ProjectSettings.globalize_path(m.save_path))
	await preload("res://tests/finish_audio.gd").drain(m)
	print("PASS moves, interrupted roll and album")
	quit()

