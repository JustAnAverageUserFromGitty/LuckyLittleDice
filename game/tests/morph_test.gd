extends SceneTree
var main
func _init() -> void:
	main = load("res://main.tscn").instantiate()
	main.save_path = "user://test_save.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_save.json"))  # a clean start, every time
	main.skip_menu = true
	root.add_child(main)
	await create_timer(0.8).timeout
	main.hz.answers["morph"] = 0
	main.sfx.set_morph(0.0)
	for n in [1, 5, 10, 20, 30, 50]:
		main.hz.answers["morph"] = n - 1
		main._weird_at = -100.0
		main.weird()
		await create_timer(0.3).timeout
		var b := AudioServer.get_bus_index("Music")
		print("weird #%d  morph %.2f  pitch %.3f  muffle %d Hz  echo %.2f" % [n, main.sfx.morph, main.sfx.music.pitch_scale, int(main.sfx._lowpass.cutoff_hz), main.sfx._reverb.wet])
	main.weird()
	print("second call right away counted: ", main.hz.answers["morph"] != 50)
	quit()
