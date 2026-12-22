extends SceneTree
## Pacing (horror-notes Part 2i): calm runs exist and never come twice in a row, late phases are thinner
## than before, worn-out effects get retired, quiet gaps hold effects off, and the late autoplay works.

const L := preload("res://scripts/lore.gd")


func _init() -> void:
	# 1. Calm runs: never two in a row (real runs = story clock steps of 2), roughly 20-33%.
	var calm_n := {2: 0, 3: 0, 4: 0}
	var tot := {2: 0, 3: 0, 4: 0}
	var fx_n := {2: 0, 3: 0, 4: 0}
	for r in range(1, 400):
		var sr := r * 2
		var ph := L.phase_of(sr)
		if ph < 2:
			assert(not L.calm(sr), "phase 1 has no calm runs (it's all calm)")
			continue
		var k := mini(ph, 4)
		tot[k] += 1
		if L.calm(sr):
			calm_n[k] += 1
			assert(not L.calm(sr - 2), "two calm runs in a row at %d" % r)
			assert(L.pick(sr).is_empty(), "a calm run has no effects")
		fx_n[k] += L.pick(sr).size()
	for k in [2, 3, 4]:
		print("phase %d: calm %d%%, effects per run %.2f" % [k, 100 * calm_n[k] / maxi(1, tot[k]), float(fx_n[k]) / maxi(1, tot[k])])
		assert(calm_n[k] > 0)
	assert(float(fx_n[4]) / tot[4] < 2.0, "late game should be thinner than the old 2-3 effects per run")
	# 2. Worn-out effects are mostly retired.
	var worn := {}
	for id in L.GENTLE + L.LATE + L.LAST:
		worn[id] = 50
	worn.erase("order")  # the only fresh one
	var got_order := 0
	var runs_checked := 0
	for r in range(40, 140):
		var p: Array = L.pick(r * 2, worn)
		if not p.is_empty():
			runs_checked += 1
			if p.has("order"):
				got_order += 1
	print("fresh effect chosen in %d of %d runs" % [got_order, runs_checked])
	assert(got_order > runs_checked / 4, "a fresh effect should be strongly favoured")
	# 3. In the game: quiet gaps, calm runs, autoplay.
	var main = load("res://main.tscn").instantiate()
	main.save_path = "user://test_pacing.json"
	main.skip_menu = true
	root.add_child(main)
	await create_timer(0.6).timeout
	main.hz = main.Horror.new()
	main.runs = 30
	main.new_run()
	await create_timer(0.3).timeout
	main.flashes.calm = false
	main.flashes.quiet_until = 0.0
	assert(main.flashes.can_beat())
	main.flashes.beat(30.0)
	assert(not main.flashes.can_beat(), "a quiet gap holds everything off")
	main.flashes.quiet_until = 0.0
	main.flashes.calm = true
	assert(not main.flashes.can_beat() and not main.flashes.big_ok(), "nothing strange on a calm run")
	main.flashes.calm = false
	main.hz.answers.erase("big_at")
	assert(main.flashes.big_ok())
	main.flashes.big_mark()
	assert(not main.flashes.big_ok(), "only one big moment per 45 minutes")
	# The dread meter: enough strange things in a row hit the ceiling and force a relax window.
	main.flashes.quiet_until = 0.0
	main.flashes.dread = 0.0
	main.flashes.relaxing = false
	for k in 6:
		main.flashes.beat(0.0, 18.0)
	assert(main.flashes.relaxing and not main.flashes.can_beat(), "a peak should force a relax window")
	assert(main.follower.timer > 100.0, "the follower backs off after a peak")
	print("dread peaked at ", int(main.flashes.dread), ", relax for ", int(main.flashes.quiet_until - Time.get_ticks_msec() / 1000.0), " s")
	main.flashes.quiet_until = 0.0
	main.flashes.dread = 0.0
	main.flashes.relaxing = false
	# The shop is safe. Always.
	main.phase = "shop"
	assert(not main.flashes.can_beat(), "nothing strange in the shop")
	main.phase = "play"
	# Autoplay: it rolls and keeps dice for you.
	main.meta.asking = false
	main.meta.blocker.visible = false
	main.hz.answers.erase("big_at")
	main.hz.meta.erase("autoplay")
	main.flashes.autoplay()
	await create_timer(5.5).timeout
	var kept := 0
	for i in 5:
		if main.held[i]:
			kept += 1
	print("autoplay kept ", kept, " dice, rolls left ", main.rolls)
	assert(main.cur[0] >= 0 and kept >= 1, "autoplay should roll and keep at least one die")
	if DisplayServer.get_name() != "headless": root.get_viewport().get_texture().get_image().save_png("res://tests/shot_autoplay.png")
	print("PACING_OK")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_pacing.json"))
	quit()
