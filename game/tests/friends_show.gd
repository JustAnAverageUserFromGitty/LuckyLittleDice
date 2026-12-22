extends SceneTree
## Part 2o: the Five loved, then killed; Pip takes your hand (inside mode only: tests never move
## the real cursor); you are the product. Saves tests/show_*.png.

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
	main.do_roll()
	await w(0.8)


func wait_done() -> void:
	for k in 200:
		if not main.friends.busy and not main.puppet.active:
			return
		await w(0.1)


func _init() -> void:
	main = load("res://main.tscn").instantiate()
	main.save_path = "user://test_friends.json"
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
	var f = main.friends
	# Loved: their little stories.
	await at_run(3)
	main.hz.sixes_kept = 37
	f.talk(0)
	await w(3.0)
	await shot("friends_bo_story")
	f.talk(1)
	await w(3.0)
	await shot("friends_tilly_scrapbook")
	main.hz.answers["story_4"] = 2
	f.talk(4)
	await w(1.5)
	await shot("friends_nib_hi_friend")
	f.pet()
	await w(1.5)
	await shot("friends_pet_biscuit")
	assert(int(main.hz.answers.get("story_0", 0)) == 1)
	# Pip takes your hand: you sign Tilly away.
	await at_run(16)
	assert(main.arc_stage() == 8)
	main.hz.use = [5, 30, 10, 8, 0]
	main.puppet.start(true)
	await w(3.3)
	assert(main.puppet.active and not main.puppet.real, "inside mode in tests")
	await shot("puppet_pip_signs_with_your_hand")
	# The contract is long. Pip drags your hand down through all of it.
	var pp = main.puppet
	var shots := [[1, "puppet_contract_initialed_section_2"], [3, "puppet_contract_i_am_the_product_ticked"], [999, ""]]
	var start := Time.get_ticks_msec()
	while pp.active and Time.get_ticks_msec() - start < 100000:
		var strokes := -1  # (Pip's witness signature is there from the start)
		for c in pp.sheet.get_children() if pp.sheet else []:
			if c is Line2D and c != pp.sig and c.get_point_count() > 0:
				strokes += 1
		if strokes >= shots[0][0] and pp.path.size() > 0 and pp.path[0]["pen"] == null:  # the pen just lifted
			await shot(shots[0][1])
			shots.pop_front()
		if pp.path.size() > 0 and pp.path[0]["pen"] == pp.sig and pp.sig.get_point_count() > 30 and shots[0][1] != "sig":
			await shot("puppet_contract_your_signature")
			shots.push_front([99999.0, "sig"])
		await w(0.05)
	assert(not pp.active, "it got signed")
	print("  contract: %.0f px long, signed in %.1f s" % [pp.doc_h, (Time.get_ticks_msec() - start) / 1000.0])
	await shot("puppet_signed")
	await w(5.0)
	await shot("puppet_tilly_frozen_after_the_sale")
	await wait_done()
	assert(main.hz.gone(1) and main.hz.meta.has("died_1"))
	assert(main.hz.ledger[-1]["t"].contains("sold by you"))
	main.menus.open_ledger()
	await w(0.3)
	main.menus.ledger_text.scroll_to_line(main.menus.ledger_text.get_line_count() - 1)
	await w(0.2)
	await shot("puppet_ledger_sold_by_you")
	main.menus.ledger_panel.visible = false
	# The others, one by one.
	main.hz.fade[0] = 3
	f.die(0)
	await w(5.9)
	await shot("death_bo_pips_close")
	await wait_done()
	await shot("death_bo_just_napping")
	main.hz.fade[2] = 3
	f.die(2)
	await w(7.2)
	await shot("death_mags_counting")
	await wait_done()
	await shot("death_mags_is_number_3")
	main.hz.fade[3] = 3
	f.die(3)
	await w(6.0)
	await shot("death_biscuit_out_the_door")
	await wait_done()
	main.hz.fade[4] = 3
	f.die(4)
	await w(3.4)
	await shot("death_nib_pip_sits_on_her")
	await wait_done()
	await shot("death_nib_pip_is_lavender_now")
	assert(f.died(4) and main.pip_rect.self_modulate != Color.WHITE)
	# You are the product.
	main.hz.answers["play_s"] = 4.0 * 3600.0 + 14 * 60.0
	main.product.show_dash()
	await w(0.3)
	assert(main.product.dash_lbl.text.contains("4h 14m"))
	await shot("product_dashboard")
	await w(3.0)
	main.hz.fade = [0, 0, 1, 0, 0]
	main._rebuild_faces()
	main.product.help_button()
	await w(1.0)
	await shot("useless_help_me")
	main.product._helping(0)
	await w(5.0)
	await shot("useless_help_99_percent")
	print("FRIENDS_OK")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_friends.json"))
	quit()
