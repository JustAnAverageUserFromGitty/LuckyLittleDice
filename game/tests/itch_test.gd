extends SceneTree

func _init() -> void:
	var m = load("res://main.tscn").instantiate()
	m.skip_menu = true
	m.save_path = "user://itch_%d.json" % Time.get_ticks_usec()
	root.add_child(m)
	await process_frame
	var mo = m.morph
	mo.set_process(false)
	m.tut = -1
	var line: String = mo.ITCH_LINE
	var early: float = mo._itch_gap()
	assert(early > 90)
	mo._itch_tick(4.0)
	assert(mo.itch_elapsed < 0)
	m.round_n = 4
	assert(mo._itch_gap() < early and mo._itch_gap() > early * 0.7)
	var middle: float = mo._itch_gap()
	mo.itch_clock += 65
	assert(mo._itch_gap() < middle)
	m.hz.answers.wounds = 1
	mo.itch_progress = 2.0
	var sounds: int = m.sfx.scratch_count
	mo._itch_tick(0.32)
	assert(m.sfx.scratch_count == sounds and not mo.itch_grip)
	assert(mo.itch_paw.visible and mo.itch_strokes >= 2)
	assert(m.bubble_lbl.text == line)
	m.say("Keep rolling.")
	mo._itch_tick(1.15)
	assert(m.sfx.scratch_count == sounds + 2 and not mo.itch_grip)      # fingertips. A fist only takes hold of gauze
	assert(m.bubble_lbl.text == "Keep rolling.")
	assert(mo.itch_paw.visible and mo.itch_paw.modulate.a == 1.0)
	m.busy = true
	mo._itch_tick(0.05)
	assert(not mo.itch_paw.visible)
	m.busy = false
	m.hz.answers.wrapped = true
	mo._itch_tick(0.01)
	mo.itch_progress = 2.0
	mo._itch_tick(0.78)
	assert(mo.itch_wrapped and mo.itch_paw.visible)
	var first: Vector2 = mo.itch_paw.position
	mo._itch_tick(0.58)
	assert(first.distance_to(mo.itch_paw.position) > 4.0)
	mo._itch_tick(0.84)
	assert(m.sfx.scratch_count == sounds + 4)
	assert(first.distance_to(mo.itch_paw.position) < 1.0)
	mo._itch_tick(1.4)
	assert(not mo.itch_paw.visible and m.bubble_lbl.text.contains("reach"))
	assert(not mo._built_up())
	m.hz.answers.wrapped = false
	mo._itch_tick(0.01)
	assert(not mo.itch_wrapped)
	mo.itch_clock = 7200
	assert(mo._itch_gap() >= 34.0)
	mo._itch_tick(15.0)
	assert(mo._built_up() and not mo.itch_paw.visible)
	var last := 0.0
	var spells := 0
	mo.itch_progress = 0.0
	mo.itch_rng.seed = 891
	for frame in 3600:
		var before: int = mo.itch_count
		mo._itch_tick(0.25)
		if mo.itch_count > before:
			var now := (frame + 1) * 0.25
			assert(now - last >= 30.0)
			last = now
			spells += 1
	assert(spells >= 20 and spells <= 26)
	print("15 minutes late play: ", spells, " spells")
	mo._stop_itch()
	mo.itch_count = 0
	m.hz.answers.wounds = 0
	m.hz.answers.story = 0.0
	m.hz.meta.append("admitted")
	# The story only goes this far once these have happened (core/story_clock.gd, unlocked_stage).
	m.hz.answers.merge({"group_photo":true,"fake_end":true},true)
	m.hz.meta.append("devlog")
	for pair in [[18,4],[13,3],[11,2],[5,1],[1,0],[11,2],[1,0]]:
		m.runs = pair[0]
		m.hz.answers.erase("m013")      # the story clock keeps its own count: start it again from this run
		m._rebuild_faces()
		assert(mo._hand_phase() == pair[1])
		assert(mo.itch_paw.texture == mo._paw(pair[1],mo.itch_grip))
		assert(m.cursor_key.ends_with("true" if pair[1] >= 3 else "false"))
	m.hz.answers.wounds = 5
	assert(mo._hand_phase() == 0)
	if DisplayServer.get_name() != "headless":
		m.menus.outside_ok = false
		var sheet := Image.create_empty(700, 280, false, Image.FORMAT_RGBA8)
		sheet.fill(Color("f7e7d5"))
		for level in 5:
			for pose in 2:
				var hand: Image = mo._paw(level, pose == 1).get_image()
				assert(hand.get_pixel(0, 0).a == 0.0)
				hand.resize(126, 126, Image.INTERPOLATE_NEAREST if level == 0 else Image.INTERPOLATE_LANCZOS)
				sheet.blend_rect(hand, Rect2i(Vector2i.ZERO,hand.get_size()), Vector2i(level * 140 + 7, pose * 140 + 7))
		sheet.save_png("res://../docs/pip-hands.png")
		for id in ["brush0","gauze0"]:
			m.sfx.streams[id].save_to_wav("user://" + id + ".wav")
		m.hz.answers.wounds = 0
		m.round_n = 1
		mo.itch_rng.seed = 73
		mo.itch_clock = 0.0
		mo.itch_progress = 2.0
		for i in 62:
			mo._itch_tick(1.0 / 24.0)
			await RenderingServer.frame_post_draw
			var tf := root.get_final_transform()
			var crop := root.get_texture().get_image().get_region(Rect2i(Vector2i(tf.origin), Vector2i(tf.get_scale() * Vector2(85, 93))))
			crop.save_png("user://itch%03d.png" % i)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(m.save_path))
	await preload("res://tests/finish_audio.gd").drain(m)
	print("PASS rare early itch, escalation, after scene, gauze retry, roll interruption")
	quit()
