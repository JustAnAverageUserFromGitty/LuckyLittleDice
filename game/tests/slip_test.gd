extends SceneTree
## Pip's writing as friends fade, the voice pitch, and the repetition photos.
func _init() -> void:
	var main = load("res://main.tscn").instantiate()
	main.save_path = "user://test_save.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_save.json"))  # a clean start, every time
	main.skip_menu = true
	root.add_child(main)
	await create_timer(0.5).timeout
	var line := "You're doing so great! Let's roll the dice with all five friends! Hehe!"
	for fades in [[0,0,0,0,0], [1,1,0,0,0], [3,2,2,1,0], [3,3,3,2,1], [3,3,3,3,3]]:
		main.hz.fade = fades
		main._rebuild_faces()
		seed(42)
		main.say(line, "happy")
		print("loss %.2f  pitch %.2f | %s" % [main.meta.loss(), main.sfx.blip_pitch, main.bubble_lbl.text])
	await create_timer(0.3).timeout
	if DisplayServer.get_name() != "headless": root.get_viewport().get_texture().get_image().save_png("res://tests/shot_slip_face.png")
	main.runs = 20
	var acts := {"reroll": "reroll", "score": "score:pair", "hold": "hold:2", "pip": "pip"}
	var n := 0
	for k in acts:
		main.meta.rep_next = 0.0
		for i in 12:
			main.meta.repeat(acts[k])
		await create_timer(0.6).timeout
		if DisplayServer.get_name() != "headless": root.get_viewport().get_texture().get_image().save_png("res://tests/shot_photo_%d.png" % n)
		print(k, " -> ", main.bubble_lbl.text)
		n += 1
		await create_timer(3.0).timeout
	main.meta.rep_fired = 3
	main.meta.rep_next = 0.0
	for i in 12:
		main.meta.repeat("reroll")
	await create_timer(0.6).timeout
	if DisplayServer.get_name() != "headless": root.get_viewport().get_texture().get_image().save_png("res://tests/shot_photo_you.png")
	print("you -> ", main.bubble_lbl.text)
	await create_timer(3.0).timeout
	quit()
