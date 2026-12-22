extends SceneTree
## Every menu panel fits on screen when it opens; and the bitcrushed hand cursor, drawn big.
func _init() -> void:
	var main = load("res://main.tscn").instantiate()
	main.save_path = "user://test_panels_fit.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_panels_fit.json"))
	main.skip_menu = true
	root.add_child(main)
	await create_timer(0.5).timeout
	var mn = main.menus
	for name in ["pause_panel", "settings_panel", "ledger_panel", "tapes_panel"]:
		var p: Control = mn.get(name)
		p.visible = true
		if name == "pause_panel": mn._fit_pause()
		await process_frame
		await process_frame
		var r := p.get_global_rect()
		print("%s: %s" % [name, r])
		assert(r.position.y >= 0.0 and r.end.y <= 360.0 and r.position.x >= 0.0 and r.end.x <= 640.0, name + " fits")
		p.visible = false
	var RA = load("res://scripts/real_art.gd")
	var hi: Image = RA.hand(true, 34, 38)
	hi.convert(Image.FORMAT_RGBA8)
	hi.resize(12, 13, Image.INTERPOLATE_LANCZOS)
	for y in 13:
		for x in 12:
			var c := hi.get_pixel(x, y)
			hi.set_pixel(x, y, Color.from_hsv(c.h, snappedf(c.s, 0.25), snappedf(c.v, 0.2), 1.0 if c.a > 0.45 else 0.0))
	var big := Image.create_empty(120, 130, false, Image.FORMAT_RGBA8)
	big.fill(Color("a89aa0"))
	hi.resize(120, 130, Image.INTERPOLATE_NEAREST)
	big.blend_rect(hi, Rect2i(0, 0, 120, 130), Vector2i.ZERO)
	big.save_png("res://tests/show_hand_cursor.png")
	print("PANELS_OK")
	quit()
