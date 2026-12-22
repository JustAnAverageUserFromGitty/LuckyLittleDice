extends SceneTree
## The game's own table tune, one instrument at a time. Runs in a throwaway project that holds only music_gen.gd, cat_voice.gd
## and voice.json, so it can't touch a save:  godot --headless --path <project> -s stems.gd
class Band extends "res://scripts/music_gen.gd":
	var part := {}
	var played := []
	var beat := 60. / 132.
	func to(name: String) -> void:
		if not part.has(name):
			var b := PackedFloat32Array()
			b.resize(buf.size())
			part[name] = b
	func note(start: float, dur: float, midi: float, vol: float, inst: String) -> void:
		if inst == "cat": return super(start, dur, midi, vol, inst)
		played.append([inst, start / beat, dur / beat, midi])
		to(inst)
		var all := buf
		buf = part[inst]
		super(start, dur, midi, vol, inst)
		part[inst] = buf
		buf = all
	func drum(start: float, kind: String, vol: float) -> void:
		played.append([kind, start / beat, .2, 0])
		to("drums")
		var all := buf
		buf = part["drums"]
		super(start, kind, vol)
		part["drums"] = buf
		buf = all
	func meow(notes: Array, vol: float, how := {}) -> void:
		for n in notes: played.append(["cat", n[0] / beat, n[1] / beat, n[2]])
		to("cat")
		var all := buf
		buf = part["cat"]
		super(notes, vol, how)
		part["cat"] = buf
		buf = all

func save(name: String, b: PackedFloat32Array) -> void:
	var f := FileAccess.open("res://out/" + name + ".f32", FileAccess.WRITE)
	f.store_buffer(b.to_byte_array())

func _init() -> void:
	var m := Band.new()
	m.rng.seed = hash("jazz")
	m.cats = 3
	m._jazz()
	for k in m.part: save(k, m.part[k])
	var f := FileAccess.open("res://out/notes.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(m.played))
	f.close()
	for one in [["one", [[.06, 1.0, 72.]], 1.6, {}], ["wrong", [[.1, 1.1, 50.], [1.2, 1.9, 43.]], 4., {"fall": 1.2, "glide": .7, "vibrato": 45., "vibrato_rate": 2.6, "breath": .5, "yawn": 1.6, "release": .3}]]:
		var g := Band.new()
		g._start(one[2])
		g.meow(one[1], .5, one[3])
		save(one[0], g.part["cat"])
	quit()
