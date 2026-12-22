extends Node
## YOU ARE THE PRODUCT / YOU'RE USELESS (horror-notes Part 2o).
## - Counts play time (this file, and overall). Only the game's own numbers.
## - Stage 6+: the side panel flips for a moment to the Maker's dashboard. You're a row in it.
## - Stage 7+: Pip says what you are.
## - Stage 7, once: a friend begs for help. The Help button fills to 99% and stops.

const LINES := [
	"Dad said if something's free, you're what's for sale. ...You're free to play, right? Hehe.",
	"You're my favourite number.",
	"The friends were never for you. They were bait. You're the fish! Hehe. Fish.",
	"You're not the player. You're the thing being played.",
	"Every hour you give me, somebody somewhere writes it down. That's you. You're the hours.",
	"Do you know what you're worth? I do. It's on the dashboard. ...It's not very much.",
]

var m  # main
var dash: Panel = null
var dash_lbl: Label
var dash_t := 0.0
var dash_at := -1.0
var said_run := false
var spoke_now := false
var help_box: Control = null
var _save_t := 0.0


func _process(delta: float) -> void:
	if m == null or m.hz == null:
		return
	# Play time: only while the game is actually being played.
	if m.menus and not m.menus.title.visible and DisplayServer.window_is_focused():
		m.hz.answers["play_s"] = float(m.hz.answers.get("play_s", 0.0)) + delta
		m.meta.G["play_s"] = float(m.meta.G.get("play_s", 0.0)) + delta
	if dash_at > 0.0 and m.phase == "play":
		dash_at -= delta
		if dash_at <= 0.0 and m.flashes.can_beat():
			show_dash()
	if dash and dash.visible:
		dash_t -= delta
		if dash_t <= 0.0:
			dash.visible = false
			m.chat("Did you see something? Don't worry about it.", "happy")


func on_new_run() -> void:
	said_run = false
	dash_at = -1.0
	var st: int = m.arc_stage()
	if st >= 6 and not m.flashes.calm and randf() < 0.35:
		dash_at = randf_range(20.0, 70.0)
	if st == 7 and not m.hz.meta.has("help_btn"):
		get_tree().create_timer(randf_range(25.0, 50.0)).timeout.connect(func():
			if m.phase == "play" and m.flashes.can_beat():
				help_button())


func on_scored() -> void:
	spoke_now = false
	if said_run or m.arc_stage() < 7 or m.phase != "play" or m.scene() or randf() > 0.3:
		return
	for k in LINES.size():
		if not m.hz.meta.has("product_%d" % k):
			m.hz.meta.append("product_%d" % k)
			said_run = true
			spoke_now = true
			m.chat(LINES[k], "happy")
			m.flashes.beat(30.0, 12.0)
			return


static func hms(s: float) -> String:
	var mins := int(s / 60.0)
	return "%dh %02dm" % [mins / 60, mins % 60]


func dash_text() -> String:
	var spent := 0
	for i in 5:
		if m.hz.gone(i):
			spent += 1
	var s := float(m.hz.answers.get("play_s", 0.0))
	var value := s / 60.0 * 0.0004  # what an hour of you is worth to him
	var who: String = m.hz.pname.to_upper() if m.hz.pname != "" else "UNNAMED"
	return "USER #0001\n%s\n\nsession  %s\nruns     %d\nretention %d%%\nfriends spent  %d\nest. value  $%.4f\n\n%s" % [
		who, hms(s), m.played_runs(), clampi(80 + m.played_runs(), 80, 99), spent, value, audit_line()]


func audit_line() -> String:
	var i := int(m.hz.answers.get("last_seat", -1))
	if i < 0:
		return "STATUS: STILL HERE"
	return "SAMPLE  01 / 06\nrecall cue  %s\nreturns  %d" % [m.FRIENDS[i]["n"], int(m.hz.answers.get("seat_count", 0))]


func show_dash() -> void:
	if dash == null:
		dash = Panel.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color("101418")
		sb.border_color = Color("3a4450")
		sb.set_border_width_all(2)
		dash.add_theme_stylebox_override("panel", sb)
		dash.position = Vector2(442, 6)
		dash.size = Vector2(190, 348)
		m.charms_panel.get_parent().add_child(dash)
		dash_lbl = Label.new()
		dash_lbl.add_theme_font_size_override("font_size", 16)
		dash_lbl.add_theme_color_override("font_color", Color("7fd29a"))
		dash_lbl.position = Vector2(10, 8)
		dash.add_child(dash_lbl)
	dash_lbl.text = dash_text()
	dash.visible = true
	dash_t = 2.5
	if not m.hz.answers.has("saw_inventory") and not m.meta.archive_visible():
		m.hz.answers["saw_inventory"] = true
		m.meta.show_shell()
	m.sfx.play("blip", -16.0)
	m.flashes.beat(40.0, 15.0)


## A friend begs. You press Help. It fills to 99% and stops. It was never connected to anything.
func help_button() -> void:
	var alive := []
	for i in 5:
		if not m.hz.gone(i):
			alive.append(i)
	if alive.is_empty() or help_box:
		return
	m.hz.meta.append("help_btn")
	var i: int = alive.pick_random()
	m._hop(i)
	m.chat("...", "normal", "%s: \"help me. please. it's getting dark in here.\"" % m.FRIENDS[i]["n"])
	help_box = Control.new()
	help_box.position = Vector2(306, 98)
	m.charms_panel.get_parent().add_child(help_box)
	var b: Button = m._mk_btn("Help", func(): _helping(i))
	b.size = Vector2(120, 26)
	help_box.add_child(b)
	get_tree().create_timer(14.0).timeout.connect(func():
		if help_box and help_box.get_child_count() == 1:
			help_box.queue_free()
			help_box = null)


func _helping(i: int) -> void:
	for c in help_box.get_children():
		c.queue_free()
	var bar := ProgressBar.new()
	bar.size = Vector2(120, 20)
	bar.show_percentage = true
	help_box.add_child(bar)
	var tw := bar.create_tween()
	tw.tween_property(bar, "value", 99.0, 4.0).set_ease(Tween.EASE_OUT)
	for k in 8:  # it ticks along, slower and slower
		m.sfx.kit("voting_countdown_tick", -10.0, false)
		await get_tree().create_timer(0.25 + k * 0.08).timeout
	await tw.finished
	await get_tree().create_timer(1.2).timeout
	m.sfx.kit("error", -6.0, false)  # nothing is connected to it
	await get_tree().create_timer(1.3).timeout
	m.chat("That button isn't connected to anything. Most of them aren't.", "happy", "%s: \"...\"" % m.FRIENDS[i]["n"])
	await get_tree().create_timer(3.0).timeout
	if help_box:
		help_box.queue_free()
		help_box = null
