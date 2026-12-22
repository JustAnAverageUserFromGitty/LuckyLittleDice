extends SceneTree
## Part 2l: animation gone wrong. Forces each one, checks nothing errors, saves screenshots.

var main


func shot(name: String) -> void:
	main.meta.asking = false
	main.meta.blocker.visible = false
	main.meta.ask_box.visible = false
	await process_frame
	if DisplayServer.get_name() != "headless": root.get_viewport().get_texture().get_image().save_png("res://tests/shot_anim_%s.png" % name)


## Let any story scene that started on its own finish first (the game blocks play during one).
func quiet() -> void:
	var t := 0.0
	while main.scene() and t < 60.0:
		await create_timer(0.5).timeout
		t += 0.5
	if t > 0.0:
		print("  (waited %.1f s for a scene: still on %s)" % [t, main.scene()])
		print("    meta %s(asking %s speaking %s room %s) morph %s spiral %s friends %s endings %s memory %s puppet %s smack %s tour %s arc %s menus %s" % [main.meta.blocking(), main.meta.asking, main.meta.speaking, main.meta.in_room, main.morph.busy, main.spiral.active, main.friends.busy, main.endings.active, main.memory.active, main.puppet.active, main.smack.active, main.tour.active, main.arc.busy or main.arc.admitting, main.menus.blocking()])
	main.flashes.calm = false  # (a scene leaves a calm stretch after it: skip it, for the test)
	main.flashes.relaxing = false
	main.flashes.quiet_until = 0.0


func _init() -> void:
	main = load("res://main.tscn").instantiate()
	main.save_path = "user://test_anim.json"
	main.skip_menu = true
	root.add_child(main)
	await create_timer(0.6).timeout
	main.meta.asking = false
	main.meta.blocker.visible = false
	main.hz = main.Horror.new()
	for e in main.meta.EVENTS:  # (the one-time story events: already seen, so none starts mid-test)
		main.hz.meta.append(e["id"])
	main.runs = 20  # late phase, but not "everyone gone" (that ending would cover the screenshots)
	main.hz.fade[0] = 1
	main.hz.fade[1] = 1
	main.hz.fade[2] = 1
	main.hz.session_runs = 15
	main.hz.meta.append("name")
	main.hz.meta.append("admitted")  # (the arc's one-time beats already happened)
	main.hz.answers["group_photo"] = true
	main.new_run()
	await create_timer(0.4).timeout
	main.meta.asking = false
	main.meta.blocker.visible = false
	main.hz.dist = 0.0
	main.hz.fade = [1, 1, 1, 0, 0]  # (the run's erosion took everyone; give them back for the pictures)
	main._rebuild_faces()
	var fl = main.flashes
	var a = main.anim
	fl.calm = false
	fl.relaxing = false
	fl.quiet_until = 0.0
	main.do_roll()
	await create_timer(0.8).timeout
	# Eyes follow the cursor (fake cursor far bottom-right).
	a.fake_mouse = Vector2(600, 340)
	await create_timer(1.2).timeout
	await shot("eyes")
	# Tilly posing, grin widening.
	a.dev_force = "pose"
	await create_timer(3.0).timeout
	await shot("tilly")
	# Biscuit chews, a pip goes missing.
	await quiet()
	fl.quiet_until = 0.0
	fl.dread = 0.0  # (the ones before filled the dread meter: clear it, or it rightly relaxes)
	fl.relaxing = false
	a.dev_force = "chew"
	await create_timer(1.2).timeout
	print("  chew: left %.2f force '%s' ph %d live %s staring %s smack %s calm %s relaxing %s phase %s title %s eaten %s" % [a.chew_left, a.dev_force, a.ph(), a.live(), main.staring, main.smack.active, main.flashes.calm, main.flashes.relaxing, main.phase, main.menus.title.visible, main.hz.meta.has("pip_eaten")])
	await shot("chew")
	await create_timer(2.0).timeout
	assert(main.hz.meta.has("pip_eaten") and a.pip_hole != null, "a pip should be eaten")
	await shot("pip_eaten")
	# Mags watches the friend you hold.
	main.hold(4)
	a.dev_force = "watch"
	await create_timer(1.5).timeout
	await shot("mags")
	# The rest, just to make sure nothing errors.
	for e in ["sync", "turn", "blink", "smear", "stuck", "gasp"]:
		fl.quiet_until = 0.0
		a.dev_force = e
		await create_timer(1.0).timeout
	await create_timer(4.0).timeout
	# Die tips over onto another face. (All that just filled the dread meter: clear it, or it rightly relaxes.)
	fl.quiet_until = 0.0
	fl.dread = 0.0
	fl.relaxing = false
	await quiet()
	var before: Array = main.cur.duplicate()
	print("before the tip roll: scene %s busy %s phase %s rolls %d" % [main.scene(), main.busy, main.phase, main.rolls])
	print("  meta %s(asking %s speaking %s room %s) morph %s spiral %s friends %s endings %s memory %s puppet %s smack %s tour %s arc %s menus %s" % [main.meta.blocking(), main.meta.asking, main.meta.speaking, main.meta.in_room, main.morph.busy, main.spiral.active, main.friends.busy, main.endings.active, main.memory.active, main.puppet.active, main.smack.active, main.tour.active, main.arc.busy or main.arc.admitting, main.menus.blocking()])
	a.dev_force = "tip"
	main.held = [false, false, false, false, false]
	main.do_roll()
	before = []
	await create_timer(0.6).timeout
	before = main.cur.duplicate()
	await create_timer(4.5).timeout
	assert(main.cur != before, "a die should have tipped to a new face")
	# Pip leans in when you reach for Quit; greed ticks the coins.
	main.hz.answers["lean"] = 8
	a._quit_enter()
	var coins: int = main.coins
	await create_timer(1.6).timeout
	assert(main.coin_lbl.text != str(coins), "coins tick up while you hover Quit")
	await shot("lean_greed")
	a._quit_exit()
	assert(main.coin_lbl.text == str(main.coins), "and go back when you don't")
	# The grasping trail.
	a.greed_trail()
	for k in 20:
		a.fake_mouse = Vector2(200 + k * 12, 200 + sin(k * 0.6) * 30)
		await process_frame
		await process_frame
	await shot("trail")
	# Calm run: nothing moves wrong.
	fl.calm = true
	await create_timer(0.3).timeout
	for i in 5:
		assert(main.friend_icons[i].scale == Vector2.ONE, "calm runs stay normal")
	print("ANIM_OK")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_anim.json"))
	quit()
