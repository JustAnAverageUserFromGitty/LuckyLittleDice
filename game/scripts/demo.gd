extends Node
## THE DEMO (asked for by the user on 2026-12-22): a few charms, two fears, fifteen rounds, and then it ends with Pip (demo_door.gd).
## Opening a finished file again: "You're a bad friend.", and that file starts from nothing (comes_back).
## Switched on by the export feature "demo" (tools/demo_build.ps1), or by "-- demo" while developing. The full game never makes this node, so nothing in it changes.
const Door := preload("res://scripts/demo_door.gd")
const LAST := 15
const CHARMS := ["pairs", "sixes", "grow", "patience", "streak", "cozy", "piggy"]
const FACES := ["plus", "gold", "wild"]
const ITEMS := ["snack", "juice", "penny"]
const ROOMS := {5: ["SCOPO", "Everybody looks at you when you win. Have you noticed?"], 10: ["TRYPANO", "You're doing so well. Hold still for me."]}   # lines: Proposed
const GROWTH := 1.28
var m
var door
var guide := preload("res://scripts/demo_guide.gd").new()   # a hand that shows what to press
var leading := false

static func on() -> bool: return OS.has_feature("demo") or (OS.is_debug_build() and "demo" in OS.get_cmdline_user_args())

## Fifteen rounds with seven charms: the full game's climb is made for forty.
static func goal(r: int, growth := GROWTH) -> int: return int(round(100.*pow(growth, r-1)/10.))*10

static func only(all: Array, few: Array) -> Array: return all.filter(func(x): return (x.id if x is Dictionary else x) in few)

func start(main) -> void:
	m = main
	m.mic.allowed = false
	m.mic.asked = true
	var l := Label.new()
	l.text = "demo"
	l.add_theme_font_size_override("font_size", 16)
	l.add_theme_color_override("font_color", m.INK)
	l.position = Vector2(452, 104)
	m.menus.title.add_child(l)
	preload("res://scripts/core/first_light.gd").strike(self)
	add_child(guide)
	guide.start(m)

## A round has begun: is one of the two fears due? Once per file, and never one the player has switched off.
func round_begins() -> void:
	shut_door()
	if not ROOMS.has(m.round_n): return
	var id: String = ROOMS[m.round_n][0]
	if seen().has(id) or not m.fears.allows(id): return
	var now: int = m.runs*100+m.round_n
	# It begins with his own dice, so they have to be lying there: after a throw, once the table is quiet.
	var calm := 0.
	while calm < .9:
		await get_tree().process_frame
		if m.runs*100+m.round_n != now or m.menus.title.visible or seen().has(id): return
		var still: bool = m.touch.at_table() and m.cur[0] >= 0 and not m.busy and not m.anim_lock and m.pending == "" and not m.menus.blocking_menu() and not get_tree().paused
		calm = calm+get_process_delta_time() if still else 0.
	await lead_in(id, ROOMS[m.round_n][1])

## The next 3D room is made while he plays, a little at a time (rooms/room.gd start(m, true)), so that going in takes no time at all.
var made: Node = null
var made_id := ""
var asked_for := ""

func _process(_dt: float) -> void:
	if m == null or m.phase != "play" and m.phase != "shop" or m.menus.title.visible or DisplayServer.get_name() == "headless": return
	if is_instance_valid(made):
		if made_id in seen() or not m.fears.allows(made_id) or ROOMS.keys().any(func(r): return ROOMS[r][0] == made_id and r < m.round_n):       # used, switched off since, or its round is over
			if not is_instance_valid(m.meta.hall): made.queue_free()
		return
	if is_instance_valid(m.meta.hall) or leading: return
	var id := ""
	for r in ROOMS:
		if r >= m.round_n and not seen().has(ROOMS[r][0]) and m.fears.allows(ROOMS[r][0]):
			id = ROOMS[r][0]
			break
	if id == "": return
	var path: String = preload("res://scripts/fears/registry.gd").room_path(id)
	if asked_for != id:                                # its files come in on another thread
		asked_for = id
		if ResourceLoader.load_threaded_request(path) != OK: made_id = ""
		return
	if ResourceLoader.load_threaded_get_status(path) != ResourceLoader.THREAD_LOAD_LOADED or m.busy or m.anim_lock: return
	var res = ResourceLoader.load_threaded_get(path)
	asked_for = ""
	if res == null: return
	made = res.instantiate() if res is PackedScene else res.new()
	made_id = id
	m.meta.add_child(made)
	m.fears.ready_room(made, id)
	if "preview" in made: made.preview = true
	made.start(m, true)

func seen() -> Array:
	if not m.hz.answers.has("demo_rooms"): m.hz.answers["demo_rooms"] = []
	return m.hz.answers["demo_rooms"]

## Pip says it, and nobody can roll while Pip talks. Then the fear starts on the table itself, in plain light (rooms/ui_in.gd): no fade before it.
func lead_in(id: String, line: String) -> void:
	leading = true
	if is_instance_valid(made) and made_id == id: made.make_fast = true
	m.busy = true
	m.say(line, "normal")
	await get_tree().create_timer(minf(3.6, 1.2+line.length()*.045)).timeout
	while get_tree().paused: await get_tree().process_frame
	m.busy = false
	if not m.menus.title.visible and m.phase == "play" and not get_tree().paused and m.fears.open_room(id, true, made if is_instance_valid(made) and made_id == id else null):
		made = null
		seen().append(id)
		m._save()
	await get_tree().process_frame
	leading = false

# ---------- coming back to a file that is finished ----------

func finished() -> bool: return m.hz.answers.has("demo_over")

const BACK := [                                                 # Proposed, except the last: that is the game's own (meta.gd quit_speech)
	["Oh.", "normal", 0],
	["I said it finishes here. I said it so nicely.", "normal", 0],
	["And you left. And now you want to do it all again. With me.", "worried", 1],
	["You only came back to see what I would do. Friends don't do that.", "worried", 2],
	["You're a bad friend.", "happy", 0, true, "innocent"],
	["You're a bad friend. ", "happy", 3, true, "spam"]]

## The bit from the full game, and then this file is as if nobody had ever opened it. The other files and the settings are left alone.
func comes_back() -> void:
	var path: String = m.save_path
	var played := int(m.runs)
	await get_tree().process_frame
	m.say("...", "normal")
	await m.meta._speak(BACK)
	if not m.hz.answers.has("after_cut") or m.save_path != path: return        # he left before it was over: it waits for him
	m.save_path = ""
	if m.SaveFile.erase(path) != OK: return
	var others := 0
	for k in 3: others += int(m.menus.file_path(k+1) != path and not m.SaveFile.read(m.menus.file_path(k+1)).is_empty())
	if others == 0: m.meta.forget()                                            # what Pip remembers about earlier files
	else:
		m.meta.G["total_runs"] = maxi(0, int(m.meta.G["total_runs"])-played)
		m.meta.save_mem()
	m.hz = preload("res://scripts/horror.gd").new()
	m.menus.show_title()

# ---------- the end ----------

func at_the_end() -> bool: return m.round_n >= LAST

## The last shop looks like any other. The music knows.
func shop_opens() -> void:
	if not at_the_end() or m.phase != "shop" or m.menus.title.visible or is_instance_valid(door): return
	door = Door.new()
	m.add_child(door)
	door.hold(m, m.next_button)

func shut_door() -> void:
	if is_instance_valid(door): door.go_away()
	door = null

func pushed() -> void:
	shop_opens()
	if is_instance_valid(door): door.press_next()
