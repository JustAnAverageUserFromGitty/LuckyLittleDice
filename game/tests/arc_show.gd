extends SceneTree
## THE ARC + lore (Parts 2m, 2n): walks the stages and saves real gameplay screens as tests/show_*.png.
## Also asserts the stage curve and that each piece really happens.

const L := preload("res://scripts/lore.gd")
var main


func clear_popups() -> void:
	main.meta.asking = false
	main.meta.blocker.visible = false
	main.meta.ask_box.visible = false


func shot(name: String, keep_popups := false) -> void:
	if not keep_popups:
		clear_popups()
	await process_frame
	await process_frame
	if DisplayServer.get_name() != "headless": root.get_viewport().get_texture().get_image().save_png("res://tests/show_%s.png" % name)
	print("  saved show_", name)


func at_run(n: int) -> void:
	main.runs = n - 1
	main.new_run()
	await create_timer(0.5).timeout
	clear_popups()
	main.flashes.calm = false
	main.flashes.quiet_until = 0.0


func _init() -> void:
	# The curve: short opening, then steady progression. Stages in order.
	var last := 0
	for r in range(1, 30):
		var st := L.stage_of(L.story_of(r), true)
		assert(st >= last, "stages never go backwards")
		last = st
	assert(L.stage_of(L.story_of(2), true) == 2 and L.stage_of(L.story_of(3), true) == 3)
	assert(L.stage_of(L.story_of(11), false) == 4, "no stage 6 before the admission")
	assert(L.stage_of(L.story_of(18), true) == 10)
	main = load("res://main.tscn").instantiate()
	main.save_path = "user://test_arc.json"
	main.skip_menu = true
	root.add_child(main)
	root.gui_disable_input = true  # (the real mouse over the window would pop tooltips into the shots)
	await create_timer(0.6).timeout
	main.hz = main.Horror.new()
	main.hz.meta.append("name")
	main.hz.pname = "max"
	for e in main.meta.EVENTS:  # the story's own run events would cover these screenshots
		main.hz.meta.append(e["id"])
	# 1. omg so cute
	await at_run(1)
	main.do_roll()
	await create_timer(0.8).timeout
	assert(main.arc_stage() == 1)
	await shot("stage1_cute")
	# 2. I love them: Tilly's moment, then the group photo.
	await at_run(6)
	assert(main.arc_stage() == 2, "run 6 is stage 2, got %d" % main.arc_stage())
	main.arc._love(1, "Tilly", "SIXES! You're the best! The BEST!", "Tilly says you're her favourite. Don't tell the others! Hehe.")
	await create_timer(2.5).timeout
	await shot("stage2_love_tilly")
	main.hz.answers.erase("group_photo")
	main.arc.group_photo()
	await create_timer(2.05).timeout
	await shot("stage2_group_photo_flash")
	var tt := 0.0
	while not main.props.nodes["group"].visible and tt < 20.0:
		await create_timer(0.25).timeout
		tt += 0.25
	await create_timer(1.5).timeout
	assert(main.props.nodes["group"].visible, "the photo is on the table now")
	await shot("stage2_group_photo_on_table")
	# 3. is that a bug?
	await at_run(8)
	assert(main.arc_stage() == 3)
	main.do_roll()
	await create_timer(0.8).timeout
	var ch: TextureRect = main.arc._checker(2, 0.0)
	await shot("stage3_bug_missing_texture")
	ch.queue_free()
	main.arc._bug("behind")
	await create_timer(0.1).timeout
	await shot("stage3_bug_pip_behind_panel")
	# 4. huh... again? (on your favourite's die)
	await at_run(10)
	assert(main.arc_stage() == 4)
	main.do_roll()
	await create_timer(0.8).timeout
	main.hz.use[3] = 30
	main.arc.again()
	await create_timer(0.1).timeout
	await shot("stage4_again_on_favourite")
	# 5. ok, it's not a bug
	main.hz.meta.erase("admitted")
	main.arc.admit()
	await create_timer(1.5).timeout
	await shot("stage5_pip_looks_at_it")
	await create_timer(2.0).timeout
	await shot("stage5_you_saw_that")
	await create_timer(3.5).timeout
	assert(main.hz.meta.has("admitted"))
	# 6. what is going on? Pip rehearses (typed, then deleted).
	await at_run(12)
	assert(main.arc_stage() == 6, "run 12 after the admission is stage 6, got %d" % main.arc_stage())
	assert(not main.tapes.found().is_empty(), "the first tape arrives in stage 6")
	main.do_roll()
	await create_timer(0.8).timeout
	main.arc.rehearse()
	var line_len: int = main.bubble_lbl.text.length()
	await create_timer(line_len / maxf(1.0, main.text_speed) + 0.6).timeout
	await shot("stage6_rehearse_typed")
	await create_timer(0.9).timeout
	await shot("stage6_rehearse_deleting")
	await create_timer(3.0).timeout
	# 7. is this my fault? The Ledger writes down why. Pip thanks you.
	await at_run(14)
	assert(main.arc_stage() == 7)
	main.hz.ledger.append({"t": "Bo's voice", "run": 9, "back": false, "f": 0})
	main.hz.use[0] = 41
	main.arc.thanked = false
	main.arc.thank()
	await create_timer(3.0).timeout
	await shot("stage7_thanks")
	main.menus.open_ledger()
	await create_timer(0.3).timeout
	assert(main.menus.ledger_text.text.contains("leaned on them 41 times"))
	await shot("stage7_ledger_causes")
	main.menus.ledger_panel.visible = false
	# 8. uncomfortable: the answer is already chosen.
	await at_run(16)
	assert(main.arc_stage() == 8)
	main.meta.ask("You'll stay, right?", ["Yes", "No"], func(_i): pass)
	await create_timer(0.3).timeout
	var no: Button = main.meta.ask_row.get_child(main.meta.ask_row.get_child_count() - 1)
	no.mouse_entered.emit()
	await create_timer(0.4).timeout
	await shot("stage8_answer_already_chosen", true)
	clear_popups()
	assert(main.arc.blip_name() in ["blip", "breath", "mouth"])
	# 10. scared: the follower, fully seen, once ever.
	await at_run(18)
	assert(main.arc_stage() == 10)
	main.follower.caught(true)
	await create_timer(0.1).timeout
	await shot("stage10_follower_seen_once")
	await create_timer(0.5).timeout
	# 11. did that really happen? The false normal on launch, then the truth.
	main.hz.fade = [3, 2, 1, 0, 0]
	main.hz.steps = 6
	main._rebuild_faces()
	main.arc.on_open_file()
	await create_timer(2.5).timeout
	await shot("stage11_false_normal")
	main.arc.false_normal = 0.01
	await create_timer(0.3).timeout
	await shot("stage11_and_then_the_truth")
	# Tapes, with their documents.
	for id in main.tapes.TAPES:
		main.tapes.unlock(id, true)
	for spec in [["031", "tape031_last_memo_thumb_photo"], ["023", "tape023_desk_3am"], ["m02", "tape_m02_printout"], ["029", "tape029_leash"]]:
		main.menus.open_tapes()
		main.menus.play_tape(spec[0])
		await create_timer(7.5).timeout
		await shot("lore_" + spec[1])
	main.menus.tapes_panel.visible = false
	main.menus._tape_play += 1
	# June's version (109 points). Then three rolls.
	main.june_version.open()
	await create_timer(0.3).timeout
	await shot("lore_june_version")
	for k in 3:
		main.june_version._roll()
	await create_timer(0.3).timeout
	assert(main.tapes.found().has("019"))
	await shot("lore_june_version_you_win")
	main.june_version.close()
	# The title: JUN still climbs; and the title she drew.
	main.meta.G["born"] = Time.get_unix_time_from_system() - 95.0 * 86400.0
	main.meta.G["total_runs"] = 40
	# (Never show_title() in a test: it lists the player's real save files.)
	for k in 3:
		main.menus.file_btns[k].text = "File %d       - new -" % (k + 1)
	main.menus.title.visible = true
	main.menus.title_extras()
	await create_timer(0.3).timeout
	assert(main.menus.jun_btn.text.contains("4,815"), main.menus.jun_btn.text)
	await shot("lore_title_jun_still_climbing")
	main.meta.G["dev_secret"] = true
	main.menus.title_extras()
	await create_timer(0.3).timeout
	await shot("lore_title_by_june")
	print("ARC_OK")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_arc.json"))
	quit()
