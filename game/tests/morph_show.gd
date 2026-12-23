extends SceneTree
## Pip hurts itself, one part of its face at a time: raw muscle, then bandages; blood drips and
## pools below and never dries. "I can't stop." All nine. And the knock loads.

var main


func shot(name: String) -> void:
	main.meta.asking = false
	main.meta.blocker.visible = false
	main.meta.ask_box.visible = false
	await process_frame
	await process_frame
	if DisplayServer.get_name() != "headless": root.get_viewport().get_texture().get_image().save_png("res://tests/show_%s.png" % name)
	print("  saved show_", name)


func w(t: float) -> void:
	await create_timer(t).timeout


## A phase going by: she sews the next piece in, wraps her head for a round, the round ends,
## it comes off.
func heal_cycle(n: int) -> void:
	var mo = main.morph
	if mo.m.hz.answers.get("wrap_due", []).is_empty():
		return
	assert(not mo.wrapped(), "not straight after: she plays out the round first")
	main.round_n += 1  # that round's over: now she wraps it
	await w(0.3)
	var waited := 0
	while mo.busy or not mo.wrapped():
		await w(0.1)
		waited += 1
		if waited % 50 == 0:
			print("  waiting for the wrap: busy %s shown %s phase %s scene %s round %d wrap_due %s" % [mo.busy, mo._shown(), main.phase, main.scene(), main.round_n, mo.m.hz.answers.get("wrap_due", [])])
			if main.scene():
				print("    scene: meta %s spiral %s friends %s arc %s menus %s smack %s" % [main.meta.blocking(), main.spiral.active, main.friends.busy, main.arc.busy or main.arc.admitting, main.menus.blocking(), main.smack.active])
	# Wrapped for the round. (Play a bit; she stays wrapped.)
	if n == 2:
		await shot("pip_wraps_her_whole_head")
	await w(1.0)
	assert(mo.wrapped(), "still wrapped, the whole round")
	main.round_n += 1  # the round ends
	await w(0.3)
	if n == 2:
		await w(6.2)
		await shot("pip_the_reveal_show")
	while mo.busy or mo.wrapped():
		await w(0.1)
	assert(mo.sewn() == mo.wounds(), "the new piece went in under the bandage")
	if n == 4:
		await w(0.8)
		await shot("pip_unwrapped_how_do_i_look")


func _init() -> void:
	main = load("res://main.tscn").instantiate()
	main.save_path = "user://test_morph.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_morph.json"))  # a clean start, every time
	main.skip_menu = true
	root.add_child(main)
	root.gui_disable_input = true
	await w(0.6)
	main.hz = main.Horror.new()
	main.hz.pname = "max"
	for e in main.meta.EVENTS:
		main.hz.meta.append(e["id"])
	main.runs = 9
	main.new_run()
	await w(0.5)
	main.friends.queue.clear()
	main._rebuild_faces()
	var mo = main.morph
	main.hz.answers["blood"] = 0.6  # (left over from somewhere)
	main.new_run()
	await w(0.3)
	assert(mo.blood() == 0.0 and mo.pool.is_empty(), "no blood before she's done anything")
	mo.force = true
	mo.any_stage = true
	mo.next_at = 9999.0
	var shots := {1: "pip_hurts_itself_1_left_eye", 3: "pip_hurts_itself_3_sewn_and_bandaged", 6: "pip_hurts_itself_6_not_pip_anymore"}
	var laughed := false
	var stared := false
	for n in 6:
		print("tear %d: wounds %d sewn %d wrap_due %s wrapped %s busy %s" % [n, mo.wounds(), mo.sewn(), mo.m.hz.answers.get("wrap_due", []), mo.wrapped(), mo.busy])
		await heal_cycle(n)
		mo.test_hold = 1 if n % 2 == 0 else 0  # some you help with; some you don't
		main.hz.answers["wrap_due"] = []  # (as if the wrap and the next phase already happened)
		if n == 3:
			# Ticked off: poke her five times, fast.
			mo.last_t = -999999
			var ev := InputEventMouseButton.new()
			ev.pressed = true
			ev.button_index = MOUSE_BUTTON_LEFT
			for k in 5:
				main._poke_pip(ev)
			assert(mo.busy, "poked too much: she tears at her face")
		else:
			mo.tear_next("", n == 1)
		if n == 1:
			await w(2.6 + 1.2)
			await shot("pip_hurts_itself_twisting_my_face")
		await w(1.45)
		if n == 0:
			await shot("pip_hurts_itself_tearing_the_eye")
		if n == 1:
			while mo.doing != "deciding":
				await w(0.05)
			await w(0.3)
			await shot("pip_deciding_which_friend")
		if n == 3:
			while mo.doing != "struggle":
				await w(0.05)
			await w(0.6)
			await shot("friend_fights_the_needle")
		while mo.busy:
			if mo.staring and not stared:
				stared = true
				await w(4.0)
				await shot("pip_death_stare_bad_friend")
			if mo.laugh_t > 0.0 and mo.laugh_t < 0.3 and not laughed and mo.squash > 0.5:
				await shot("pip_laughing_face")
			if mo.laugh_t > 2.0 and not laughed:
				laughed = true
				await shot("pip_laughs_the_whole_screen_shakes")
			await w(0.05)
		await w(0.4)
		if shots.has(n + 1):
			await w(2.5)  # (the drip, the pool)
			await shot(shots[n + 1])
		assert(mo.wounds() == n + 1, "after tear %d: wounds %d sewn %d wrap_due %s" % [n, mo.wounds(), mo.sewn(), mo.m.hz.answers.get("wrap_due", [])])
	assert(mo.blood() > 0.3, "the pool only grows: %.2f" % mo.blood())
	assert(laughed, "she laughed (from the 3rd)")
	assert(stared, "you didn't help: the stare")
	assert(main.hz.answers.get("friend_skin", {}).size() >= 3, "her pieces are sewn onto her friends")
	assert(main.hz.answers.get("friend_full", []).size() >= 4, "at the end, everyone has all of her face")
	var f1: float = mo._floor()
	await w(0.37)
	assert(absf(mo._floor() - f1) < 0.01, "the pool stays on the table while Pip bobs")
	assert(mo.runs.size() > 0, "it spilled over and ran down")
	# Coming back later: the whole layout, as bloody as she's been.
	mo.pool.clear()
	mo.runs.clear()
	await w(1.5)
	for r in mo.runs:
		assert(r[0][0].y > 60.0, "nothing from the top")
	var marks := 0
	for k in mo.dice_marks:
		marks += mo.dice_marks[k].size()
	assert(marks > 3, "blood on the dice where it ran over them")
	# The flood comes up the board; the dice are in it up to where it reaches, no further.
	main.hz.answers["flood"] = 1.0  # (at its worst: up to the middle of the dice)
	mo._kick(200.0, 8.0)
	await w(1.2)
	var subs := 0
	for k in mo.dice_sub:
		if mo.dice_sub[k] > 0.05 and mo.dice_sub[k] < 0.95:
			subs += 1
	assert(subs > 0, "a die half in the flood: only that half")
	await shot("pip_blood_everywhere")
	assert(main.bubble_lbl.text.length() > 0)
	mo.tear_next()
	assert(not mo.busy, "six parts; there's nothing left to do")
	# One per phase: in a real run, once she's done this phase's, nothing sets her off again.
	mo.any_stage = false
	main.hz.answers["wounds"] = 2
	main.hz.answers["rip_stage"] = main.arc_stage()
	mo.ticked_off("x")
	assert(not mo.busy, "one per phase")
	main.hz.answers["wounds"] = 6
	# The false normal: Pip, the way Pip was. No blood.
	main.arc.false_normal = 1.0
	main._rebuild_faces()
	await w(0.3)
	assert(not mo.fx.visible, "no blood in the false normal")
	main.arc.false_normal = 0.0
	for r: AudioStreamWAV in main.knocker.OWN:
		assert(r.stereo and r.get_length() > 3.0, "the user's own knocking loads, in both ears")
	print("MORPH_OK blood=%.2f" % mo.blood())
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_morph.json"))
	quit()
