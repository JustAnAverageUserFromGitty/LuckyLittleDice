extends RefCounted
## The horror engine (docs/blueprint.md sections 4, 4b, 4d). Saved inside each save file.
##  - Distortion: 0..4, fast, reversible. "Wrong" habits raise it, gentle ones lower it.
##  - Erosion: slow, permanent. Friends fade one step at a time: voice, then face, then name.
##    The friend you lean on most fades first. Nib is always last.
##  - The Ledger: a list of everything that was lost, plus the Maker's notes you found.

const L := preload("res://scripts/lore.gd")
const NIB := 4
const STAGES := ["", "%s's voice", "%s's face", "%s"]

## The Maker's notes, found in the shop as "Old Note". min = earliest phase it can appear.
const NOTES := [
	{"min": 2, "t": "Session length up. Keep the mascot cheerful early."},
	{"min": 2, "t": "Friends = retention anchors. Players hate losing named things."},
	{"min": 2, "t": "Pip's voice: J's voice memos, pitched up."},
	{"min": 3, "t": "If they stop: Pip asks. If they still stop: Pip begs."},
	{"min": 3, "t": "J played 4,812 times. Then J didn't."},
	{"min": 4, "t": "Restoration mechanic = guilt loop. Kind players are the most loyal."},
	{"min": 2, "t": "Dentist J (cancel). Call Ray back 555-0142 (tomorrow)."},  # works in Messages (texts.gd). Proposed
]

var dist := 0.0
var fade: Array = [0, 0, 0, 0, 0]  # per friend: 0 fine, 1 quiet, 2 blank face, 3 gone
var use: Array = [0, 0, 0, 0, 0]  # how much you leaned on each friend (re-rolls, neglect)
## THE REPLACED: a friend who was brought back (or swapped while you were away) is not quite them.
var replaced: Array = [false, false, false, false, false]
var last_back_f := -1
var ledger: Array = []  # {"t": text, "run": n, "back": bool}
var notes: Array = []  # indices into NOTES
var steps := 0  # erosion steps applied
var extra := 0  # extra steps earned by high distortion
var returns := 0
var scare := 0  # the one loud scare: 0 not yet, 1 waiting for the title screen, 2 done
var last_unix := 0
var sixes_kept := 0
var pname := ""  # what you told Pip to call you
var fav := -1  # the friend you said was your favourite
var answers: Dictionary = {}
var meta: Array = []  # meta events already done (see meta.gd)
var session_runs := 0  # not saved


func to_dict() -> Dictionary:
	return {"dist": dist, "fade": fade, "use": use, "ledger": ledger, "notes": notes, "steps": steps,
		"extra": extra, "returns": returns, "scare": scare, "last_unix": last_unix, "sixes_kept": sixes_kept,
		"pname": pname, "fav": fav, "answers": answers, "meta": meta, "replaced": replaced}


func from_dict(d: Dictionary) -> void:
	dist = float(d.get("dist", 0.0))
	fade = (d.get("fade", [0, 0, 0, 0, 0]) as Array).map(func(x): return int(x))
	use = (d.get("use", [0, 0, 0, 0, 0]) as Array).map(func(x): return int(x))
	ledger = d.get("ledger", [])
	notes = (d.get("notes", []) as Array).map(func(x): return int(x))
	steps = int(d.get("steps", 0))
	extra = int(d.get("extra", 0))
	returns = int(d.get("returns", 0))
	scare = int(d.get("scare", 0))
	last_unix = int(d.get("last_unix", 0))
	sixes_kept = int(d.get("sixes_kept", 0))
	pname = str(d.get("pname", ""))
	fav = int(d.get("fav", -1))
	answers = d.get("answers", {})
	meta = d.get("meta", [])
	replaced = (d.get("replaced", [false, false, false, false, false]) as Array).map(func(x): return bool(x))


# ---------- Distortion ----------

## The art level shown most of the time (0..3). Level 4 only flashes, near the top.
func level() -> int:
	return clampi(int(floor(dist)), 0, 3)


## Returns true when the visible level changed (so the art needs redrawing).
func add(x: float) -> bool:
	var before := level()
	dist = clampf(dist + x, 0.0, 4.0)
	return level() != before


# ---------- Erosion ----------

func gone(i: int) -> bool:
	return fade[i] >= 3


## Pip did it, on screen. That is for good: no Return, no coin, nothing brings this one back.
func killed(i: int) -> bool:
	return gone(i) and meta.has("died_%d" % i)


func nib_gone() -> bool:
	return fade[NIB] >= 3


func glow_max() -> float:
	return maxf(40.0, 100.0 - 4.0 * steps)


## How many erosion steps should have happened by this run. Return pushes it back.
func due(runs: int) -> int:
	if runs < 8:
		return 0
	if runs < 16:
		return clampi(1 + extra - returns, 0, 1)  # the bug stages: one voice cuts out. That's all. (THE ARC)
	return clampi(1 + (runs - 16) / 2 + extra - returns, 0, 15)


## Applies any erosion that is due. Returns the names of what was lost (for Pip to react to).
func erode(runs: int, friends: Array) -> Array:
	var lost := []
	if dist >= 3.0 and runs % 3 == 0:
		extra += 1  # too much distortion speeds erosion up
	while steps < due(runs):
		var t := _target()
		if t < 0:
			break
		fade[t] += 1
		steps += 1
		var what: String = STAGES[fade[t]] % friends[t]["n"]
		ledger.append({"t": what, "run": runs, "back": false, "f": t})
		lost.append(what)
		if t == NIB and fade[t] >= 3 and scare == 0:
			scare = 1
	return lost


## Keep fading the friend who already started fading; else the one leaned on most. Nib last.
func _target() -> int:
	for i in 4:
		if fade[i] > 0 and fade[i] < 3:
			return i
	var best := -1
	for i in 4:
		if fade[i] == 0 and (best < 0 or use[i] > use[best]):
			best = i
	if best >= 0:
		return best
	return NIB if fade[NIB] < 3 else -1


## Return: bring back the most recent lost thing. Returns its name, or "".
func return_one() -> String:
	for k in range(ledger.size() - 1, -1, -1):
		var e: Dictionary = ledger[k]
		if not e.get("back", false) and e.has("f") and not killed(int(e["f"])):
			e["back"] = true
			last_back_f = int(e["f"])
			replaced[last_back_f] = true  # it comes back. It isn't the same one.
			fade[int(e["f"])] -= 1
			steps -= 1
			returns += 1
			if scare == 1 and not nib_gone():
				scare = 0
			return e["t"]
	return ""


func latest_lost() -> String:
	for k in range(ledger.size() - 1, -1, -1):
		if not ledger[k].get("back", false) and ledger[k].has("f") and not killed(int(ledger[k]["f"])):
			return ledger[k]["t"]
	return ""


# ---------- Notes ----------

## A note not found yet that fits this phase, or -1.
func next_note(runs: int) -> int:
	var ph := L.phase_of(runs)
	if nib_gone():
		ph = 4
	for k in NOTES.size():
		if not notes.has(k) and NOTES[k]["min"] <= ph:
			return k
	return -1


func ledger_bbcode(late := false, runs := 0, causes := false) -> String:
	var out := "[color=#e05a87]What used to be here[/color]\n"
	if ledger.is_empty():
		out += "[color=#7a6478](nothing yet)[/color]\n"
	for e in ledger:
		if e.get("ghost", false):
			out += "%s   [color=#7a6478]run %d[/color]\n" % [e["t"], int(e["run"])]  # not crossed out. It happened.
			continue
		if e.get("back", false):
			var q := "?" if e.has("f") and replaced[int(e["f"])] and steps >= 6 else ""
			out += "%s   [color=#5fb79b](brought back%s)[/color]\n" % [e["t"], q]
		else:
			out += "[s]%s[/s]   [color=#7a6478]run %d[/color]\n" % [e["t"], int(e["run"])]
			# "Is this my fault?" (stage 7+): the Ledger starts writing down why.
			if causes and e.has("f") and int(use[int(e["f"])]) > 0:
				out += "    [color=#a83a3a]you leaned on them %d times[/color]\n" % int(use[int(e["f"])])
	# Late, one more line under the Five. No name. Just the word, and how many runs. (Part 2k: the seventh.)
	if late and runs >= 40:
		out += "[color=#7a6478]......[/color]   avaritia   [color=#7a6478]run %d[/color]\n" % runs
	if not notes.is_empty():
		out += "\n[color=#e05a87]Notes[/color]\n"
		for k in notes:
			out += "\"%s\"\n" % NOTES[k]["t"]
	return out
