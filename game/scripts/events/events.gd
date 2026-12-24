extends Node
## main.events: plays one major horror sequence at a time and puts the table back exactly as it was.
## It has no timer, writes no save and never decides when. A director asks:
##   if main.events.ready_for("closer"): main.events.play("closer")
##   main.events.finished.connect(func(id, outcome, data): ...)   outcome: "completed", "left" or "cancelled"
signal started(id: String)
signal finished(id: String, outcome: String, data: Dictionary)
const Catalogue := preload("res://scripts/events/catalogue.gd")
const KEEP := ["cur", "held", "score", "hands", "rolls", "round_n", "coins", "target", "phase", "glow", "rr", "sleepy", "last_text", "momentum", "grown", "levels", "charms", "dice"]
var m
var treats := {}       # bought for later, and what the shop's charms were in the middle of
var active := ""
var now            # the running sequence
var board := {}
var words := []
var forced_gentle := false   # F9
var live                     # real eyes in the drawn Pip while you keep playing (pip_live.gd)

func _ready() -> void:
	live = preload("res://scripts/events/pip_live.gd").new()
	live.m = m
	add_child(live)

func list() -> Array:
	return Catalogue.ids()

func info(id: String) -> Dictionary:
	return Catalogue.info(id)

## Could it start this second without cutting into something? Technical only: not whether it should.
func ready_for(id: String) -> bool:
	if not Catalogue.LIST.has(id) or active != "" or m.phase != "play" or m.busy or m.anim_lock or m.staring or m.tut >= 0:
		return false
	return not m.scene() and not m.menus.blocking() and m.pip_home() and not get_tree().paused

## Someone who turned flashes off gets the gentler version: no extreme close-ups, no figure, no sudden change.
func gentle() -> bool:
	return forced_gentle or not m.menus.flashes_ok

func play(id: String, options := {}) -> bool:
	if not ready_for(id):
		return false
	live.stop()
	active = id
	board = {}
	for k in KEEP:
		var v = m.get(k)
		board[k] = v.duplicate(true) if v is Array or v is Dictionary else v
	treats = m.builds.now()
	words = [m.bubble_lbl.text, m.friend_lbl.text, m.pip_expr]
	now = Catalogue.script_of(id).new()
	now.m = m
	now.soft = options.get("gentle", gentle())
	now.done.connect(_over, CONNECT_ONE_SHOT)
	m.add_child(now)
	started.emit(id)
	return true

func cancel() -> void:
	if now:
		now.finish("cancelled")

func _over(outcome: String, data: Dictionary) -> void:
	var id := active
	m.cancel_die_motion()
	for k in board:
		m.set(k, board[k])
	m.builds.back(treats)
	m.refresh()
	m._rebuild_faces()
	if outcome != "completed":
		m.bubble_lbl.text = words[0]
		m.bubble_lbl.visible_characters = -1
		m.friend_lbl.text = words[1]
		m.pip_expr = words[2]
		m.pip_rect.texture = m.pip_tex[m.pip_expr]
	now = null
	active = ""
	if outcome == "completed" and data.has("line"):
		m.say(data.line, data.get("expr", "happy"))
	finished.emit(id, outcome, data)
