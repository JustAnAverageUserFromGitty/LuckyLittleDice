extends SceneTree
## Automated check: plays a bit of the game and prints what happened.
## Run: godot --headless --path . --script res://tests/smoke_test.gd

const R := preload("res://scripts/rules.gd")


func _f(vals: Array) -> Array:
	var out := []
	for v in vals:
		out.append({"v": v, "mod": ""})
	return out


func _check(name: String, vals: Array, want: String) -> void:
	var r := R.evaluate(_f(vals), [], 0, 0)
	print("%s %s -> %s (%d)" % ["OK  " if r["t"] == want else "FAIL", name, r["t"], r["total"]])


func _init() -> void:
	_check("pair", [2, 2, 5, 1, 6], "pair")
	_check("two pair", [2, 2, 5, 5, 6], "two")
	_check("three", [4, 4, 4, 1, 6], "three")
	_check("full", [3, 3, 6, 6, 3], "full")
	_check("small", [1, 2, 3, 4, 6], "small")
	_check("large", [6, 5, 4, 3, 2], "large")
	_check("four", [1, 1, 1, 1, 6], "four")
	_check("five", [5, 5, 5, 5, 5], "five")
	var w := _f([6, 6, 6, 6, 1])
	w[4] = {"v": 0, "mod": "wild"}
	print("wild makes five: ", R.evaluate(w, [], 0, 0)["t"])
	print("targets: ", [R.target(1), R.target(2), R.target(3), R.target(5), R.target(8)])

	var main = load("res://main.tscn").instantiate()
	main.save_path = "user://test_save.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_save.json"))  # a clean start, every time
	main.skip_menu = true
	root.add_child(main)
	await process_frame
	var hands_scored := 0
	while main.phase == "play" and hands_scored < 4:
		main.do_roll()
		while main.busy:
			await process_frame
		main.hold(0)
		main.do_roll()
		while main.busy:
			await process_frame
		main.do_score()
		hands_scored += 1
		print("scored: ", main.last_text, " | total ", main.score, "/", main.target, " | phase ", main.phase)
	if main.phase == "shop":
		main.coins = 50
		print("shop items: ", main.shop)
		for j in range(main.shop.size() - 1, -1, -1):
			main.buy(j)
			if main.pending != "":
				main.hold(2)
				while main.anim_lock:
					await process_frame
		print("charms: ", main.charms, " | Mags faces: ", main.dice[2])
		main.next_round()
		print("next round: ", main.round_n, " target ", main.target, " phase ", main.phase)
	print("bubble: ", main.bubble_lbl.text)
	await create_timer(0.8).timeout
	await preload("res://tests/finish_audio.gd").drain(main)
	print("DONE")
	quit()
