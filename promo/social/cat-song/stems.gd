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
	var b := Band.new()                       # the same tune with the 8-bit cat
	b.rng.seed = hash("jazz")
	b.voice = b.CatVoice.BITS
	b.cats = 3
	b._jazz()
	save("cat8", b.part["cat"])
	var g := Band.new()                       # one 8-bit meow, then the melody's eight notes, one a slot of .22 s
	g.voice = g.CatVoice.BITS
	g._start(1.6)
	g.meow([[.06, 1.0, 72.]], .5)
	save("one", g.part["cat"])
	var k := Band.new()
	k.voice = k.CatVoice.BITS
	k._start(2.4)
	var i := 0
	for n in [72., 69., 72., 76., 74., 72., 69., 65.]:
		k.meow([[.05 + i * .22, .15, n]], .5)
		i += 1
	save("steps", k.part["cat"])
	quit()
