extends Node
## PIP NOTICES YOUR APPS. Only when the player said yes to "React to open apps".
## Every ~25 seconds while you play, it asks Windows for the list of running programs (on a thread),
## checks it against the short lists below, keeps ONLY which of these groups are open, and throws the
## rest away. Nothing is saved or sent anywhere. Each group gets one reaction per session (Task Manager
## also reacts when you close it).

const L := preload("res://scripts/lore.gd")

const GROUPS := {
	"taskmgr": ["taskmgr.exe", "procexp.exe", "procexp64.exe", "systeminformer.exe", "processhacker.exe"],
	"stream": ["obs64.exe", "obs32.exe", "obs.exe", "streamlabs obs.exe", "streamlabs desktop.exe", "xsplit.core.exe", "twitchstudio.exe"],
	"music": ["spotify.exe", "applemusic.exe", "itunes.exe", "vlc.exe", "foobar2000.exe", "musicbee.exe", "aimp.exe", "tidal.exe", "deezer.exe"],
	"games": ["steam.exe", "epicgameslauncher.exe", "battle.net.exe", "riotclientservices.exe", "eadesktop.exe", "galaxyclient.exe", "ubisoftconnect.exe"],
	"web": ["chrome.exe", "firefox.exe", "msedge.exe", "opera.exe", "brave.exe", "vivaldi.exe", "librewolf.exe"],
	"notepad": ["notepad.exe", "notepad++.exe"],
	"chat": ["discord.exe", "telegram.exe", "whatsapp.exe", "signal.exe", "slack.exe", "ms-teams.exe", "teams.exe", "messenger.exe", "skype.exe"],
	"maker": ["godot", "unity.exe", "code.exe"],  # "godot" matches any Godot editor exe
}

## [cozy line, creepy line (act 3+)]
const LINES := {
	"taskmgr": ["Ooh, what's that window? Lots of numbers! Is one of them me? Hehe!",
		"You opened Task Manager. ...I can see you looking at me in there. Lucky Little Dice. That's me. Please don't press End task."],
	"taskmgr_closed": ["", "You closed it. You didn't end me. ...Thank you. I'll remember that."],
	"stream": ["Wait, are other people watching?! Hi everyone!! I'm Pip! These are my friends!",
		"Are people watching us right now? ...Hi, chat. Can you see me? Can you tell them to stay?"],
	"music": ["Ooh, are you listening to music? Is it better than my song? Hehe, it's okay!",
		"You're listening to something else. Turn it off. ...Listen to me instead. Please."],
	"games": ["You have other games! Do they have friends like mine?",
		"Your other games are open. ...They don't know you like I do. They won't miss you like I do."],
	"web": ["", "You have the internet open. Are you looking up how to beat me? ...Or what happened on Route 9?"],
	"notepad": ["You opened Notepad! Are you writing something? Write about me! Hehe.",
		"Notepad's open. Are you reading what I left you? ...Read it slowly. I wrote it slowly."],
	"chat": ["", "Who are you talking to? ...Is it about me? Tell them I'm nice."],
	"maker": ["Ooh! You have the tools open! The ones the Maker used! Are you making something too?",
		"You have the Maker's tools open. ...Are you going to take me apart, like h- ...like a puzzle! Hehe. Like a puzzle!"],
}

var m  # main.gd
var seen := {}  # group -> true while it's open
var reacted := {}  # group -> already reacted this session
var check_t := 12.0
var busy := false
var queue: Array = []


func _process(delta: float) -> void:
	if m == null or not m.menus.apps_ok or OS.get_name() != "Windows" or DisplayServer.get_name() == "headless" or m.skip_menu:
		return
	if m.menus.title.visible or m.phase == "over":
		return
	check_t -= delta
	if check_t <= 0.0 and not busy:
		check_t = 25.0
		_check()
	if not queue.is_empty() and not m.scene() and m.phase in ["play", "shop"] and not m.busy:
		var g: String = queue.pop_front()
		_react(g)


func _check() -> void:
	busy = true
	var th := Thread.new()
	th.start(_scan)
	while th.is_alive():
		await get_tree().process_frame
	var now: Dictionary = th.wait_to_finish()
	busy = false
	_update(now)


## Runs on a thread: returns only which GROUPS are open. The process list itself is thrown away.
func _scan() -> Dictionary:
	var out := []
	OS.execute("tasklist", ["/FO", "CSV", "/NH"], out)
	var txt := (str(out[0]) if not out.is_empty() else "").to_lower()
	var found := {}
	for g in GROUPS:
		for n: String in GROUPS[g]:
			if (n.ends_with(".exe") and txt.contains("\"" + n + "\"")) or (not n.ends_with(".exe") and txt.contains("\"" + n)):
				found[g] = true
				break
	return found


func _update(now: Dictionary) -> void:
	for g in now:
		if not seen.has(g) and not reacted.has(g):
			queue.append(g)
	if seen.has("taskmgr") and not now.has("taskmgr") and reacted.has("taskmgr") and not reacted.has("taskmgr_closed"):
		queue.append("taskmgr_closed")
	seen = now


func act() -> int:
	if m.hz.nib_gone():
		return 4
	return L.phase_of(m.srun())


func _react(g: String) -> void:
	m.weird()
	reacted[g] = true
	var a := act()
	var line: String = LINES[g][1 if a >= 3 else 0]
	if line == "":
		return
	var expr := "happy" if a < 3 else ("worried" if g in ["taskmgr", "music", "games"] else "normal")
	m.say(line, expr)
	match g:
		"taskmgr":
			if a >= 3:
				m.meta._set_title("don't")
				get_tree().create_timer(6.0).timeout.connect(func(): m.meta._set_title(m.meta.base_title()))
				m.meta._shake_window()
		"stream":
			# Safety first: someone's watching, so hide the real computer name.
			if not m.menus.streamer:
				m.menus.streamer = true
				m.menus.save_settings()
				m.meta._later(5.0, func(): m.say("(Streamer mode turned on, so your computer's name stays private.)", "normal"))
		"music":
			if a >= 3:
				var before: int = m.sfx.music_distort
				m.sfx.set_music_distort(2)  # the song sulks for a bit
				get_tree().create_timer(8.0).timeout.connect(func(): m.sfx.set_music_distort(before))
		"chat":
			if a >= 3 and not m.hz.meta.has("message"):
				m.meta._later(4.0, m.meta.fake_message)


## Tests / dev panel: pretend a group just opened.
func dev(g: String) -> void:
	reacted.erase(g)
	queue.append(g)
