extends SceneTree
## Screens: content warning, privacy page, fake message. Never writes the real settings file.
var failed := false
func inside(main, page: String) -> void:
	var seen := []
	for q in main.menus.warning.find_children("*", "Control", true, false):
		if q.is_queued_for_deletion() or not (q is Label or q is Button): continue
		var box := Rect2(q.global_position, q.size)
		var need: Vector2 = q.get_combined_minimum_size()
		var words := str(q.text).left(30).replace("\n", " ")
		if box.position.x < 4 or box.position.y < 4 or box.end.x > 636 or box.end.y > 356 or need.x > box.size.x+.5 or need.y > box.size.y+.5:
			print("FAIL ", page, ": off the screen or out of its box: '", words, "' ", box, " needs ", need)
			failed = true
		if q is Label:
			for b in seen:
				if b[0].grow(-2).intersects(box.grow(-2)):
					print("FAIL ", page, ": '", words, "' lies over '", b[1], "'")
					failed = true
			var f: Font = q.get_theme_font("font")
			for line in str(q.text).split("\n"):
				for w in line.split(" "):
					if f.get_string_size(w, 0, -1, q.get_theme_font_size("font_size")).x > box.size.x:
						print("FAIL a word that can't fit: ", w)
						failed = true
			print(page, " size ", q.get_theme_font_size("font_size"), " lines ", q.get_line_count(), " '", words, "'")
		seen.append([box, words])

func _init() -> void:
	var main = load("res://main.tscn").instantiate()
	main.save_path = "user://test_save.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_save.json"))  # a clean start, every time
	main.skip_menu = true
	root.add_child(main)
	await create_timer(0.5).timeout
	main.menus.show_warning()
	await create_timer(0.3).timeout
	inside(main, "warning")
	if DisplayServer.get_name() != "headless": root.get_viewport().get_texture().get_image().save_png("user://shot_warn_1.png")
	main.menus.asked_privacy = false
	main.menus._privacy_page()
	await create_timer(0.3).timeout
	inside(main, "privacy")
	# Far too many words: they still may not leave.
	var l: Label = main.menus._warn_label("Many words here. ".repeat(60), 16, Color.WHITE)
	main.menus._warn_box(l, Rect2(24, 54, 592, 200))
	if l.get_minimum_size().y > 200.5 or l.size.x > 592.5:
		print("FAIL too many words leave their box")
		failed = true
	if failed:
		quit(1)
		return
	print("PASS warning")
	if DisplayServer.get_name() != "headless": root.get_viewport().get_texture().get_image().save_png("user://shot_warn_2.png")
	main.menus.warning.visible = false
	main.menus.apps_ok = true
	print("chat app open: ", await main.meta.messenger_open())
	main.meta.fake_message()
	await create_timer(1.0).timeout
	if DisplayServer.get_name() != "headless" and main.meta.toast != null: main.meta.toast.get_texture().get_image().save_png("user://shot_toast.png")
	await create_timer(2.2).timeout
	print("pip: ", main.bubble_lbl.text)
	if DisplayServer.get_name() != "headless": root.get_viewport().get_texture().get_image().save_png("user://shot_toast_pip.png")
	await create_timer(5.5).timeout
	print("toast gone: ", main.meta.toast == null or not main.meta.toast.visible)
	quit()
