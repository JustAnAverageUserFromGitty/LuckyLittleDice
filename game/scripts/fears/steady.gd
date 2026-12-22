extends RefCounted
## Steady: choose a die before you roll. It can't land in the dark, and you may put its old face back.
## The final design isn't approved, so every part of it is a setting. F9 changes them while you play.

const DEFAULTS := {
	"scope": "fear",    # "fear": only in fear rounds. "always": every round once unlocked.
	"uses": 1,          # per hand
	"pick": "player",   # "player" chooses the die. "first" takes the first die that isn't kept.
	"guard": true,      # the marked die can't land in the dark
	"undo": true,       # its old face can be put back once
}

var m
var fears
var config := DEFAULTS.duplicate()
var mark := -1
var prior := -1
var used := 0
var picking := false
var can_undo := false


func clear() -> void:
	mark = -1
	prior = -1
	picking = false
	can_undo = false


func hand() -> void:
	clear()
	used = 0


func available() -> bool:
	if m.phase != "play" or not fears.owns("steady"):
		return false
	return config.scope == "always" or fears.active != null


func text() -> String:
	if can_undo:
		return "Put back"
	if picking:
		return "Pick one"
	if mark >= 0:
		return "Ready"
	return "Steady" if used < int(config.uses) else "Used"


func usable() -> bool:
	if not available() or m.busy or m.cur.has(-1):
		return false
	return can_undo or (m.rolls > 0 and (used < int(config.uses) or mark >= 0))


func press() -> void:
	if not usable() or m.scene():
		return
	if can_undo:
		m.cur[mark] = prior
		fears.hidden[mark] = false
		m.sfx.play("hold")
		clear()
	elif mark >= 0 or picking:
		clear()  # changed your mind before rolling
	elif config.pick == "first":
		for i in 5:
			if _free(i):
				mark = i
				break
	else:
		picking = true
	m.refresh()


func click(i: int) -> bool:
	if not picking:
		return false
	if not _free(i):
		return true
	mark = i
	picking = false
	m.sfx.play("hold")
	m.refresh()
	return true


func _free(i: int) -> bool:
	return not m.held[i] and not m.sleepy[i]


func before_roll(targets: Array) -> void:
	picking = false
	if can_undo or not targets.has(mark):
		clear()  # the chance to put it back ends with the next roll
		return
	prior = m.cur[mark]
	used += 1


func rolled() -> void:
	if mark < 0:
		return
	can_undo = bool(config.undo)
	if not can_undo and not config.guard:
		clear()


func guards(i: int) -> bool:
	return i == mark and bool(config.guard)
