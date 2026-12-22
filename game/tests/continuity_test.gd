extends SceneTree

func _init() -> void:
	var m = load("res://main.tscn").instantiate()
	var path := "user://continuity_%d.json" % Time.get_ticks_usec()
	m.save_path = path
	m.skip_menu = true
	root.add_child(m)
	await process_frame
	Engine.time_scale = 8.0
	m.hz.answers["wounds"] = 1
	m.hz.answers["sewn"] = 1
	m.hz.answers["blood"] = 0.45
	m.hz.answers["flood"] = 0.12
	m.hz.answers["ended"] = "retained"
	m.hz.meta.append("admitted")
	m.hz.answers["group_photo"] = true
	m.left_midrun = true
	m.hz.answers["friend_skin"] = {"1": [0]}
	m.runs = 17
	m._save()
	var data = JSON.parse_string(FileAccess.get_file_as_string(path))
	assert(data.runs == 1 and data.timeline == 17)
	m.friend_icons[3].modulate.a = 0
	m.start_file(path)
	assert(m.friend_icons[3].modulate.a == 1)
	assert(m.morph.sewn() == 1 and is_equal_approx(m.morph.blood(), 0.45))
	assert(m.hz.answers.friend_skin["1"][0] == 0)
	assert(m.played_runs() == 1 and m.runs == 17 and m.arc.false_normal == 0)
	assert(m.morph.flood() > 0)
	var sheet := Image.create_empty(680, 136, false, Image.FORMAT_RGBA8)
	sheet.fill(Color("fff0df"))
	var faces := [m.pip_tex.normal, m.pip_tex.blink, m.morph._laugh_face(1.0), m.morph.soul_stare_tex(true), m.morph.soul_stare_tex(false)]
	for j in faces.size():
		var img: Image = faces[j].get_image()
		img.convert(Image.FORMAT_RGBA8)
		img.resize(136, 136, Image.INTERPOLATE_NEAREST)
		sheet.blend_rect(img, Rect2i(0, 0, 136, 136), Vector2i(136 * j, 0))
	if "--preview" in OS.get_cmdline_user_args():
		sheet.save_png("res://../pip-preview.png")
	for expr in ["happy", "normal", "blink"]:
		var im: Image = m.pip_tex[expr].get_image()
		assert(im.get_pixel(0, 0).a == 0 and im.get_pixel(68, 68).a == 1)
		assert(im.get_pixel(46, 57).v < 0.6)
	for cold in [true, false]:
		var stare: Image = m.morph.soul_stare_tex(cold).get_image()
		assert(stare.get_pixel(0, 0).a == 0 and stare.get_pixel(48, 48).a == 1)
	m.hz.answers.lose_streak = 4
	assert(m.smack.help_chance() == 0)
	m.smack.run_ended(2)
	var first: float = m.smack.help_chance()
	m.smack.run_ended(1)
	assert(first > 0 and m.smack.help_chance() > first)
	m.hz.answers.quiet_stares = 5
	await m.meta.stare_out()
	assert(m.hz.answers.quiet_stares == 4 and not m.staring)
	m.meta.breaking = true
	m.staring = true
	await m.meta._signal_loss()
	m.staring = false
	m.meta.breaking = false
	assert(m.meta.broke.has("update"))
	m.props._door_tick(0.0)
	assert(m.props.door != null and not m.scene())
	m.props.visit()
	assert(m.props.visiting)
	while m.props.visiting:
		await process_frame
	assert(not m.props.visiting)
	for icon in m.friend_icons:
		assert(icon.modulate.a > 0)
	m.morph.any_stage = true
	m.morph.test_hold = 1
	var pitch: float = m.sfx.pitch_mul
	m.morph.tear_next()
	assert(m.morph.watching)
	var heard := false
	var moved := false
	var spoke_over := false
	while m.morph.busy:
		if m.morph.doing == "struggle":
			var recipient: int = m.morph.resisting
			assert(recipient >= 0 and recipient != 1)
			heard = heard or m.friend_lbl.text.to_lower().contains("stop")
			moved = moved or absf(m.friend_icons[recipient].position.x - 2.0) > 2.0
			spoke_over = spoke_over or (m.bubble_lbl.text.contains("excited") and not m.friend_lbl.text.is_empty())
		await process_frame
	assert(heard and moved and spoke_over)
	assert(not m.morph.watching and m.morph.witnesses.is_empty())
	assert(m.hz.answers.friend_skin.size() == 2)
	assert(m.morph.wounds() == 2 and m.sfx.pitch_mul == pitch)
	m.round_n += 1
	await process_frame
	await process_frame
	while m.morph.busy:
		await process_frame
	assert(m.morph.wrapped())
	m.round_n += 1
	await process_frame
	await process_frame
	while m.morph.busy:
		await process_frame
	assert(m.morph.sewn() == 2 and not m.morph.wrapped())
	m.text_speed = 9999
	m.endings.play("retained")
	var saw_report := false
	while m.endings.active:
		m.endings._go = true
		if m.endings.big.text.contains("SESSION REPORT"):
			assert(m.endings.big.text.contains("runs: 1\n"))
			saw_report = true
		await process_frame
	await process_frame
	assert(saw_report and m.menus.title.visible)
	assert(m.menus.title_lbl.text == "Lucky You Should DIE")
	data = JSON.parse_string(FileAccess.get_file_as_string(path))
	assert(data.runs == 1 and data.horror.answers.ended == "retained")
	m.menus._weather(m.menus.file_btns[0], 0.9)
	assert(m.menus.file_btns[0].rotation < 0)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	await preload("res://tests/finish_audio.gd").drain(m)
	print("PASS continuity")
	quit()
