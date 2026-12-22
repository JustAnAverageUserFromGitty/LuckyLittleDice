extends SceneTree
const G := preload("res://scripts/music_gen.gd")
func _init() -> void:
	DirAccess.remove_absolute("user://music/theme_v1.pcm")
	for t in ["theme", "jazz", "shop", "intense"]:
		DirAccess.remove_absolute("user://music/%s_v1.pcm" % t)
		var g := G.new()
		var t0 := Time.get_ticks_msec()
		var b := g.render(t)
		print(t, ": ", b.size() / 2.0 / G.RATE, " s of music in ", Time.get_ticks_msec() - t0, " ms")
		# Also write a .wav so it can be listened to
		var f := FileAccess.open("res://tests/music_%s.wav" % t, FileAccess.WRITE)
		var hdr := PackedByteArray()
		f.store_string("RIFF"); f.store_32(36 + b.size()); f.store_string("WAVEfmt ")
		f.store_32(16); f.store_16(1); f.store_16(1); f.store_32(G.RATE); f.store_32(G.RATE * 2); f.store_16(2); f.store_16(16)
		f.store_string("data"); f.store_32(b.size()); f.store_buffer(b)
	quit()
