extends RefCounted
## Reads and writes the player's JSON files so that a crash, a power cut or a damaged file doesn't cost them their progress.
## FILE is current, FILE.bak is the save before it, FILE.tmp exists only while writing, FILE.damaged is what couldn't be read.
const EXTRA := [".bak", ".tmp", ".damaged"]


static func _parse(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var j := JSON.new()
	return j.data if j.parse(FileAccess.get_file_as_string(path)) == OK and j.data is Dictionary else {}


## The newest copy that can be read. Empty: there is none (see damaged).
static func read(path: String) -> Dictionary:
	if path.is_empty():
		return {}
	var d := _parse(path)
	if not d.is_empty():
		return d
	if FileAccess.file_exists(path):
		return _parse(path + ".bak")
	# The file is gone. A leftover .tmp means the last write was cut off. Without one, somebody deleted it: respect that.
	if FileAccess.file_exists(path + ".tmp"):
		d = _parse(path + ".tmp")
		return d if not d.is_empty() else _parse(path + ".bak")
	return {}


## There is a file, but neither it nor its backup can be read.
static func damaged(path: String) -> bool:
	return (FileAccess.file_exists(path) or FileAccess.file_exists(path + ".tmp")) and read(path).is_empty()


## Writes beside the old file, reads it back, and only then swaps them. On any failure the old file stays.
static func write(path: String, data: Dictionary) -> bool:
	if path.is_empty():
		return false
	var text := JSON.stringify(data)
	var tmp := path + ".tmp"
	if not FileAccess.file_exists(path) and FileAccess.file_exists(tmp):
		# The last write stopped halfway through the swap. Finish it before the .tmp is used again.
		if not _parse(tmp).is_empty():
			DirAccess.rename_absolute(tmp, path)
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if not f:
		push_warning("Could not save " + path)
		return false
	f.store_string(text)
	f.close()
	if FileAccess.get_file_as_string(tmp) != text:   # a full disk, for example
		push_warning("Could not save " + path)
		DirAccess.remove_absolute(tmp)
		return false
	if FileAccess.file_exists(path):
		# A file that can't be read never replaces a good backup.
		if DirAccess.rename_absolute(path, path + (".damaged" if _parse(path).is_empty() else ".bak")) != OK:
			push_warning("Could not back up " + path)
			DirAccess.remove_absolute(tmp)
			return false
	return DirAccess.rename_absolute(tmp, path) == OK


## Deletes the file and every copy of it. The copies go first, so nothing can bring an erased file back.
static func erase(path: String) -> Error:
	for e in EXTRA:
		if FileAccess.file_exists(path + e):
			var err := DirAccess.remove_absolute(path + e)
			if err != OK:
				return err
	return DirAccess.remove_absolute(path) if FileAccess.file_exists(path) else OK
