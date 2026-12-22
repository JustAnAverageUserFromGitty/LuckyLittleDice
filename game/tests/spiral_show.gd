extends SceneTree
## Loss spiral (with the grime on the wall), the phase glitch, and that losses move the story.
## Test save + test memory only.
func w(t: float) -> void:
	await create_timer(t).timeout

func shot(name: String) -> void:
	if DisplayServer.get_name() != "headless": root.get_viewport().get_texture().get_image().save_png("res://tests/show_%s.png" % name)

func _init() -> void:
	var main = load("res://main.tscn").instantiate()
	main.save_path = "user://test_spiral.json"
	main.skip_menu = true
	root.add_child(main)
	root.gui_disable_input = true
	await w(1.0)
	var before: float = float(main.hz.answers.get("story", 0.0))
	main.hz.answers["losses"] = 5
	main.hands = 0
	main._end_run("Aww! So close!", "Round %d. Best %d.", "hands")
	assert(float(main.hz.answers["story"]) >= before + 0.75, "a loss moves the story")
	await w(2.8)
	assert(main.spiral.active, "the spiral starts after the 'aww'")
	assert(main.scene(), "the spiral counts as a scene")
	await w(3.0)
	shot("spiral_mid")
	var seen := []
	while main.spiral.active:
		if not seen.has(main.bubble_lbl.text):
			seen.append(main.bubble_lbl.text)
		await w(0.2)
	print("SPIRAL_LINES ", seen)
	assert(seen.any(func(s): return s.contains("not you")), "it's not you")
	await w(1.5)
	shot("spiral_after")
	assert(main.spiral.grime_a < 0.9, "the wall cleans up after")
	# the phase glitch
	main.spiral.glitch(1.2)
	await w(0.1)
	shot("phase_glitch")
	await w(1.4)
	assert(not main.spiral.glitch_rect.visible)
	print("SPIRAL_OK")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_spiral.json"))
	quit()
