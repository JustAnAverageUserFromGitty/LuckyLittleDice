extends SceneTree
func _init() -> void:
	var J = load("res://scripts/june.gd")
	var t := Time.get_ticks_msec()
	J.drawing(true).save_png("res://tests/shot_kid_1.png")
	print("drawing 1: %d ms" % (Time.get_ticks_msec() - t))
	t = Time.get_ticks_msec()
	J.dad_drawing().save_png("res://tests/shot_kid_2.png")
	print("drawing 2: %d ms" % (Time.get_ticks_msec() - t))
	quit()
