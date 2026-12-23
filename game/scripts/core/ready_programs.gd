extends RefCounted
## The rooms make most of their materials in code, and Godot's own shader baker only finds the ones that are files. So every player's computer had
## to make them itself, at the way into a room: one to two seconds of nothing, once for each. (the user, 2026-12-23: "insane lag spike")
## They are made once, while testing (tools/ready_programs.py), and come with the exported game. This lays them where Godot looks for its own.
## A card that needs other ones makes them as before. Nothing is ever overwritten.
const FROM := ["res://ready/programs.zip","res://ready/demo.zip"]
const TO := "user://shader_cache/"
const Tidy := preload("res://scripts/core/tidy.gd")

static func lay_out() -> void:
	Tidy.closing = false
	if DisplayServer.get_name()=="headless": return
	for path in FROM:
		if FileAccess.file_exists(path): Tidy.job(_unpack.bind(path),"ready programs")

static func _unpack(path: String) -> void:
	var zip := ZIPReader.new()
	if zip.open(path)!=OK: return
	var made := {}
	for f in zip.get_files():
		if Tidy.closing: break          # the rest is laid out next time
		if not f.ends_with(".cache") or f.contains("..") or FileAccess.file_exists(TO+f): continue
		var dir := (TO+f).get_base_dir()
		if not made.has(dir):
			DirAccess.make_dir_recursive_absolute(dir)
			made[dir] = true
		# Under another name until it is whole: Godot may look for it at any moment.
		var w := FileAccess.open(TO+f+".new",FileAccess.WRITE)
		if w==null: break
		w.store_buffer(zip.read_file(f))
		w.close()
		DirAccess.rename_absolute(TO+f+".new",TO+f)
	zip.close()
