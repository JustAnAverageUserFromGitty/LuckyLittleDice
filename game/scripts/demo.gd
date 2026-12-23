extends Node
## THE DEMO (asked for by the user on 2026-12-22): a few charms, two fears, fifteen rounds, and then Pip holds the door shut.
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

func seen() -> Array:
	if not m.hz.answers.has("demo_rooms"): m.hz.answers["demo_rooms"] = []
	return m.hz.answers["demo_rooms"]

## Pip says it, and nobody can roll while Pip talks. Then the fear starts on the table itself, in plain light (rooms/ui_in.gd): no fade before it.
func lead_in(id: String, line: String) -> void:
	leading = true
	m.busy = true
	m.say(line, "normal")
	await get_tree().create_timer(minf(3.6, 1.2+line.length()*.045)).timeout
	while get_tree().paused: await get_tree().process_frame
	m.busy = false
	if not m.menus.title.visible and m.phase == "play" and not get_tree().paused and m.fears.open_room(id, true):
		seen().append(id)
		m._save()
	await get_tree().process_frame
	leading = false

# ---------- the door ----------

func at_the_end() -> bool: return m.round_n >= LAST

## The last shop: a hand is already lying on Next.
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
