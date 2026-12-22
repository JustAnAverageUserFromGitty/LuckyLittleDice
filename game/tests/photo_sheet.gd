extends SceneTree
## Contact sheet of the Blender photos: the six faces, then both stares.
func _init() -> void:
	var dir := ProjectSettings.globalize_path("res://assets/photo/")
	var out := Image.create_empty(272 * 4, 272 * 2 + 288, false, Image.FORMAT_RGBA8)
	out.fill(Color("1a1014"))
	var names := ["normal", "blink", "happy", "worried", "blank", "sad"]
	for i in names.size():
		var im := Image.load_from_file(dir + "pip_%s.png" % names[i])
		im.convert(Image.FORMAT_RGBA8)
		out.blend_rect(im, Rect2i(0, 0, 272, 272), Vector2i((i % 4) * 272, (i / 4) * 272))
	for k in 2:
		var im := Image.load_from_file(dir + ["stare_cold.png", "stare_haunted.png"][k])
		im.convert(Image.FORMAT_RGBA8)
		im.resize(288, 288, Image.INTERPOLATE_LANCZOS)
		out.blend_rect(im, Rect2i(0, 0, 288, 288), Vector2i(544 + k * 290 - 290 + 272, 544) if false else Vector2i(544 + k * 288 - 0, 272 * 2) - Vector2i(0, 0))
	out.save_png("res://tests/show_photo_sheet.png")
	print("SHEET_OK")
	quit()
