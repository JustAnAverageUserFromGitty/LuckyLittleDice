extends SceneTree
## The fight art: each friend's scream face, the dead friend, and Pip's face at each phase.
func _init() -> void:
	var main = load("res://main.tscn").instantiate()
	main.save_path = "user://test_fight_art.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_fight_art.json"))
	main.skip_menu = true
	root.add_child(main)
	await create_timer(0.3).timeout
	var mo = main.morph
	var out := Image.create_empty(36 * 5, 36 * 2 + 34, false, Image.FORMAT_RGBA8)
	out.fill(Color("1a1014"))
	for fi in 5:
		var sc: Image = mo._scream_icon(fi).get_image()
		sc.resize(36, 36, Image.INTERPOLATE_NEAREST)
		out.blend_rect(sc, Rect2i(0, 0, 36, 36), Vector2i(fi * 36, 0))
		var dead: Image = mo._dead_friend(fi)
		out.blend_rect(dead, Rect2i(0, 0, 36, 36), Vector2i(fi * 36, 36))
	for k in 5:
		var pf: Image = mo.phase_face(k).duplicate()
		out.blend_rect(pf, Rect2i(0, 0, 34, 34), Vector2i(k * 36 + 1, 72))
	out.resize(out.get_width() * 3, out.get_height() * 3, Image.INTERPOLATE_NEAREST)
	out.save_png("res://tests/show_fight_art.png")
	print("FIGHT_ART_OK")
	quit()
