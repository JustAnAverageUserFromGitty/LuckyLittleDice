extends SceneTree
## The table and the side panel are alive; too real later; the door; Pip rips the credits.
## Saves tests/show_*.png. (The OS cursor can't be screenshotted: the real-hand cursor is pasted
## into its shot where the mouse would be.)

const RA := preload("res://scripts/real_art.gd")
var main


func clear_popups() -> void:
	main.meta.asking = false
	main.meta.blocker.visible = false
	main.meta.ask_box.visible = false


func shot(name: String) -> void:
	clear_popups()
	await process_frame
	await process_frame
	if DisplayServer.get_name() != "headless": root.get_viewport().get_texture().get_image().save_png("res://tests/show_%s.png" % name)
	print("  saved show_", name)


func w(t: float) -> void:
	await create_timer(t).timeout


func at_run(n: int) -> void:
	main.runs = n - 1
	main.new_run()
	await w(0.5)
	clear_popups()
	main.hz.fade = [0, 0, 0, 0, 0]
	main.friends.queue.clear()
	main._rebuild_faces()
	main.flashes.calm = false
	main.flashes.quiet_until = 0.0


func _init() -> void:
	main = load("res://main.tscn").instantiate()
	main.save_path = "user://test_alive.json"
	main.skip_menu = true
	root.add_child(main)
	root.gui_disable_input = true  # (the real mouse over the window would pop tooltips into the shots)
	await w(0.6)
	main.hz = main.Horror.new()
	main.hz.pname = "max"
	main.hz.meta.append("name")
	main.hz.meta.append("admitted")
	main.hz.answers["group_photo"] = true
	for e in main.meta.EVENTS:
		main.hz.meta.append(e["id"])
	var p = main.props
	var sb = main.sidebar
	# Early: steam, a glint on the photo, hearts beating in a little wave, a roll tumbling.
	await at_run(3)
	main.do_roll()
	await w(0.5)
	main.do_roll()
	p.glint = 0.35
	await w(0.12)
	assert(not sb.real)
	await shot("alive_steam_glint_roll_tumbles")
	main.coins += 3
	main.refresh()
	await w(0.09)
	await shot("alive_coin_flips")
	# Late: a tipped cup that drips, the door that stays, half open.
	await at_run(16)
	var s: Dictionary = p.state()
	s["cup"][3] = 1.0
	p.puddle = 0.7
	p.apply()
	main.hz.meta.append("died_3")
	main.hz.fade[3] = 3
	main._rebuild_faces()
	await w(1.0)
	p.ajar()
	await w(1.7)  # (it fades in first: there's no door, then there is)
	assert(p.door != null and p.door.scale.x < 0.9, "the door swings open")
	await shot("alive_cup_drips_door_ajar")
	await w(4.0)
	# Biscuit's door, in his scene: it opens by itself, he walks in, it slams.
	main.hz.meta.erase("died_3")
	main.hz.fade[3] = 0
	main._rebuild_faces()
	main.hz.fade[3] = 3
	main.friends.die(3)
	await w(5.6)
	await shot("death_biscuit_door_opens_by_itself")
	await w(2.0)
	await shot("death_biscuit_walks_into_the_dark")
	await w(0.8)
	await shot("death_biscuit_inside_the_doorway")
	for k in 120:
		if not main.friends.busy:
			break
		await w(0.1)
	# Too real (stage 9+): a beating heart, an ivory die, a worn coin. The cursor is a hand.
	main.hz.meta.erase("died_3")
	await at_run(17)
	assert(main.arc_stage() >= 9)
	await w(0.3)
	assert(sb.real, "stage 9: the side panel is real")
	main.do_roll()
	await w(0.8)
	main.hands -= 1
	main.refresh()
	await w(0.1)
	var cur := TextureRect.new()
	var ph: Image = RA.photo_file("hand_point")
	cur.texture = ImageTexture.create_from_image(ph if ph else RA.hand(true, 17, 19))
	cur.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	cur.position = Vector2(300, 250)
	cur.size = Vector2(20, 20.0 * ph.get_height() / ph.get_width()) if ph else Vector2(17, 19)
	main.add_child(cur)
	await shot("real_heart_die_coin_and_hand")
	cur.queue_free()
	# Stage 10: Pip is a photograph.
	await at_run(18)
	assert(main.arc_stage() == 10)
	main.hz.fade = [1, 1, 0, 0, 0]
	main._rebuild_faces()
	main.say("Look at me. ...Look at me.", "happy")
	await w(1.5)
	await shot("real_pip_photograph")
	# The fake ending: Pip rips the credits.
	main.endings.play("fake")
	var e = main.endings
	var start := Time.get_ticks_msec()
	var saw_rip := false
	var saw_after := false
	while e.active and Time.get_ticks_msec() - start < 90000:
		if not e.typing:
			e._go = true
		if not saw_rip and e.torn.size() == 2 and e.torn[0].position.x < -10.0:
			saw_rip = true
			await shot("fake_ending_pip_rips_the_credits")
		if saw_rip and not saw_after and e.text.text.begins_with("I can't stop"):
			saw_after = true
			await w(1.2)
			await shot("fake_ending_pip_cannot_stop")
		await w(0.05)
		if not e.typing and Time.get_ticks_msec() - start > 4000 and e.text.text == "" and e.credits.get_child_count() > 0 and not saw_rip and e.torn.is_empty():
			pass
	assert(saw_rip and saw_after, "the credits got ripped")
	print("ALIVE_OK")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_alive.json"))
	quit()
