extends RefCounted
## Turns sound into words and short phrases, offline. Uses bin/vosk/VoskListener.exe (Vosk), and if
## that is missing or fails, bin/WordListener.exe (the recogniser built into Windows).
## Words are lower case, without punctuation: start(["marco","hello pip"]).

# What the recogniser often writes instead of the word.
const ALSO := {"marco": ["margo"], "hello pip": ["hello pit","hello tip","hello pick","hello hip","hello chip"]}
# Similar or common words. Without them every sound would become the nearest wanted word.
const NOT := ["mark", "macro", "taco", "market", "narco", "mario", "arco", "polo", "park", "marker",
	"marble", "hello", "where", "what", "no", "oh", "the",
	"hello there", "tarot", "there", "mice", "guess", "butter", "bread", "trout", "people", "paper", "keep"]
const SURE := {"vosk": .5, "windows": .8}
const PROGRAMS := {"vosk": "bin/vosk/VoskListener.exe", "windows": "bin/WordListener.exe"}

var state := "off"      # off, starting, ready, missing
var engine := ""        # vosk or windows
var list := []
var pipe: Dictionary = {}
var text := ""
var same := {}

static func program(which := "") -> String:
	if OS.get_name() != "Windows":
		return ""
	for name in ([which] if which != "" else PROGRAMS.keys()):
		for path in [ProjectSettings.globalize_path("res://"+PROGRAMS[name]),OS.get_executable_path().get_base_dir().path_join(PROGRAMS[name])]:
			if path.is_absolute_path() and FileAccess.file_exists(path):
				return path
	return ""

func start(words: Array, with := "") -> bool:
	stop()
	list = words
	for name in ([with] if with != "" else PROGRAMS.keys()):
		if _run(name):
			return true
	state = "missing"
	return false

func _run(name: String) -> bool:
	var path := program(name)
	if path == "":
		return false
	same = {}
	var args := []
	for word in list:
		for form in [word]+ALSO.get(word,[]):
			same[form] = word
			args.append(form)
	args.append("--not")
	args.append_array(NOT.filter(func(w): return not same.has(w)))
	pipe = OS.execute_with_pipe(path,args,false)
	engine = name
	state = "starting" if not pipe.is_empty() else "missing"
	return state == "starting"

## Vosk didn't work on this computer: try the Windows one.
func _failed() -> void:
	var was := engine
	var words := list
	stop()
	list = words
	if was != "vosk" or not _run("windows"):
		state = "missing"

func send(pcm: PackedByteArray) -> void:
	if state == "ready" and pipe.has("stdio"):
		pipe.stdio.store_buffer(pcm)

## Words heard since the last call: [[word, how sure], ...]
func poll() -> Array:
	var out := []
	if not pipe.has("stdio"):
		return out
	text += pipe.stdio.get_buffer(512).get_string_from_ascii()
	while text.contains("\n"):
		var line := text.get_slice("\n",0).strip_edges()
		text = text.substr(text.find("\n")+1)
		var part := line.split(" ")
		match part[0]:
			"ready": state = "ready"
			"error":
				_failed()
				return out
			"word":
				var at := line.rfind(" ")
				var said := line.substr(5,at-5)
				if same.has(said) and line.substr(at+1).to_float() >= SURE[engine]:
					out.append([same[said],line.substr(at+1).to_float()])
	if state != "missing" and not OS.is_process_running(pipe.pid):
		_failed()
	return out

func stop() -> void:
	if pipe.has("stdio"):
		pipe.stdio.close()      # the helper stops by itself when the pipe closes,
		pipe.stderr.close()
		# but the Windows one can stay stuck on old sound. It keeps nothing, so ending it is safe.
		if OS.is_process_running(pipe.pid):
			OS.kill(pipe.pid)
	pipe = {}
	text = ""
	state = "off"
	engine = ""
