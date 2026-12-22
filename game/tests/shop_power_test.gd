extends SceneTree
const R := preload("res://scripts/rules.gd")
var main

func _shot(n: String) -> void:
	await create_timer(0.3).timeout
	if DisplayServer.get_name() != "headless": root.get_viewport().get_texture().get_image().save_png("res://tests/shot_sp_%s.png" % n)

func _init() -> void:
	main = load("res://main.tscn").instantiate()
	main.save_path = "user://test_save.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_save.json"))  # a clean start, every time
	main.skip_menu = true
	root.add_child(main)
	await create_timer(0.6).timeout
	main.tut = -1
	main.new_run()
	await create_timer(0.3).timeout
	# New charm and sticker maths
	var f := func(v): return {"v": v, "mod": ""}
	var full := [f.call(2), f.call(2), f.call(3), f.call(3), f.call(3)]
	print("full house plain/cozy: ", R.evaluate(full, [], 0, 0)["total"], " / ", R.evaluate(full, ["cozy"], 0, 0)["total"])
	print("jackpot: ", R.evaluate([f.call(4), f.call(4), f.call(4), f.call(4), f.call(4)], ["jackpot"], 0, 0)["total"], "  allin rolls0: ", R.evaluate(full, ["allin"], 0, 0)["mult"])
	print("mult sticker: ", R.evaluate([{"v": 5, "mod": "mult"}, f.call(5), f.call(1), f.call(2), f.call(6)], [], 0, 0)["mult"])
	print("piggy gold: ", R.evaluate(full, ["piggy"], 0, 0)["gold"])
	# Powers: charge Bo by scoring, then use
	main.hz.fade = [0, 0, 0, 0, 0]
	main.powers.charge = [3, 3, 3, 3, 4]
	main.do_roll()
	await create_timer(1.5).timeout
	main.refresh()
	await _shot("1_charged")
	print("busy ", main.busy, " phase ", main.phase, " block ", main.meta.blocking(), " runs ", main.runs)
	main.busy = false
	var r0: int = main.rolls
	main.powers.use(0)
	print("Bo: rolls ", r0, " -> ", main.rolls)
	main.powers.use(1)
	print("Tilly die value now: ", main.dice[1][main.cur[1]]["v"])
	main.powers.use(2)
	print("Mags double: ", main.powers.double)
	var h0: int = main.hands
	main.powers.use(4)
	print("Nib hands ", h0, " -> ", main.hands, "   use counts: ", main.hz.use)
	main.powers.use(0)
	print("Bo again (uncharged): ", main.bubble_lbl.text)
	# Shop with charms, select & sell
	main.coins = 30
	main.charms = ["streak", "still", "piggy"]
	main.phase = "shop"
	main._gen_shop()
	main.refresh()
	for it in main.shop:
		print("shop: ", it)
	main.busy = false
	main._charm_clicked("streak")
	await _shot("2_selected")
	var c0: int = main.coins
	main.sell_charm("streak")
	print("sold streak: coins ", c0, " -> ", main.coins, " charms ", main.charms)
	main._use_treat("snack")
	main._use_treat("juice")
	main.refresh()
	await _shot("3_shop")
	main.next_round()
	print("next round hands ", main.hands, " rolls ", main.rolls)
	quit()
