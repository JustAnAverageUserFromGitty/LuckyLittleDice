extends CanvasLayer
## The demo shows you how to play (asked for by the user on 2026-12-22): a hand points at the thing to press, a ring glows round it, and a few words say
## what it does. Each step goes away for good once you have done it. After that the hand only comes back when nothing has happened for a while.
## It is over with the first round (asked for by the user on 2026-12-23): from round 2 on, and in a file that has been played, it shows nothing.
## Made by demo.gd, so the full game does not have it. It never presses anything itself and never catches the mouse.
const TIP := Vector2(10, 13)         # where the fingertip is in the picture, shown at twice its size
const LATER := 9.                    # seconds of nothing before it helps again
const ROOM_WORDS := 9.
var m
var box := Control.new()             # everything it draws
var hand := TextureRect.new()
var note := PanelContainer.new()
var words := Label.new()
var step := ""                       # what it is showing now
var aim := Rect2()
var spots := []                       # every ring: the dice that belong together
var under := true                    # the hand comes from below, or from above when the thing is at the bottom of the screen
var shown := 0.                      # 0 hidden, 1 there
var at := Vector2(660, 380)          # the fingertip
var from := Vector2.ZERO
var way := 1.                        # 0..1 along the way to the next thing
var t := 0.
var still := 0.                      # seconds since the player last did anything
var last := []                       # what the table looked like
var bar_for := 0.
var note_at := Vector2(-1, -1)
var room_for := 0.
var room_seen := {}

func start(main) -> void:
	m = main
	process_mode = Node.PROCESS_MODE_ALWAYS      # a fear stops the table while it is open
	layer = 58                         # over the table, under Pip's own hands and every room
	box.size = Vector2(640, 360)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.draw.connect(_ring)
	box.theme = m.theme
	add_child(box)
	var look := StyleBoxFlat.new()
	look.bg_color = Color("fffaf2")
	look.border_color = Color("5a3a5e")
	look.set_border_width_all(2)
	look.set_corner_radius_all(5)
	look.content_margin_left = 8
	look.content_margin_right = 8
	look.content_margin_top = 1
	look.content_margin_bottom = 3
	note.add_theme_stylebox_override("panel", look)
	note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	words.add_theme_font_size_override("font_size", 16)
	words.add_theme_color_override("font_color", Color("3d2a40"))
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	note.add_child(words)
	box.add_child(note)
	hand.texture = preload("res://assets/demo_hand.png")
	hand.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hand.size = Vector2(64, 64)
	hand.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(hand)
	box.modulate.a = 0.

# ---------- what has been learnt ----------

func learnt() -> Array:
	if not m.hz.answers.has("demo_guide"): m.hz.answers["demo_guide"] = []
	return m.hz.answers["demo_guide"]

func _learn(id: String) -> void:
	if not learnt().has(id): learnt().append(id)

func _rolled() -> bool: return m.cur[0] >= 0

## What the player did since the last frame teaches the step, whether the hand was there or not.
func _watch(dt: float) -> void:
	var now := [m.phase, _rolled(), m.rolls, m.held.duplicate(), m.hands, m.coins, m.pending, m.round_n, m.charms.size(), m.menus.title.visible]
	still += dt
	if now == last: return
	if last.size() == now.size() and not now[9] and not last[9]:
		if now[1] and not last[1]: _learn("roll")
		if now[1] and last[1] and now[2] < last[2]:
			_learn("keep")
			_learn("again")
		if now[4] < last[4] or last[0] == "play" and now[0] == "shop": _learn("score")
		if now[8] > last[8]: _learn("buy")
		if last[6] != "" and now[6] == "": _learn("stick")
		if last[0] == "shop" and now[0] == "play": _learn("next")
	last = now
	still = 0.

func _input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed or e is InputEventKey and e.pressed: still = 0.

# ---------- what comes next ----------

## [step, where, words], or [] when there is nothing to show.
func _next() -> Array:
	if m.menus.title.visible:
		if _in_the_way(true): return []
		for k in 3:
			if m.menus.erase_btns[k].visible: return []             # somebody has played here before
		return ["file", m.menus.file_btns[0].get_global_rect(), "Click here to play"]
	if m.round_n >= 2: _learn("done")
	if learnt().has("done") or m.demo.finished() or _in_the_way(false): return []
	match m.phase:
		"play": return _at_the_table()
		"shop": return _in_the_shop()
		"over":
			for b in m.over_panel.find_children("*", "Button", true, false):
				if b.is_visible_in_tree(): return ["over", b.get_global_rect(), "Click here to try again"]
	return []

## A question, a picture, a fear or somebody's scene is on: the hand keeps out of it.
func _in_the_way(at_title: bool) -> bool:
	var u = m.menus
	if get_tree().paused or is_instance_valid(m.meta.hall) or u.settings_panel.visible or u.warning.visible or u.pause_panel.visible: return true
	if u.wipe_dialog != null and u.wipe_dialog.visible or u.mic_panel != null and u.mic_panel.visible or u.mic_test.visible: return true
	if at_title: return false
	return u.blocking_menu() or m.busy or m.anim_lock or m.staring or m.scene() or m.meta.blocking() or m.demo.leading

func _at_the_table() -> Array:
	if not _rolled(): return ["roll", m.roll_btn.get_global_rect(), "Press ROLL to throw the dice"]
	if m.rolls <= 0: return ["score", m.score_btn.get_global_rect(), "No rolls left. Press SCORE"]
	var r: Dictionary = m._evaluate(m._cur_faces())
	var kept := 0
	for k in m.held: kept += int(k)
	spots = []
	if learnt().has("again") or kept == 5 or r.idx.size() == 5: return ["score", m.score_btn.get_global_rect(), "Press SCORE to get your points"]
	# All of the dice that belong together, or following the hand would lose three of four sixes. Somebody who picks others is left alone.
	var own := false
	for i in 5: own = own or m.held[i] and not i in r.idx
	if not own:
		for i in r.idx:
			if not m.held[i] and not m.sleepy[i] and not m.hz.gone(i): spots.append(m.die_rects[i].get_global_rect())
		if not spots.is_empty(): return ["keep", spots[0], "Click these dice to keep them" if spots.size() > 1 else "Click this die to keep it"]
	return ["again", m.roll_btn.get_global_rect(), "ROLL again. Kept dice stay"]

func _in_the_shop() -> Array:
	if m.demo.at_the_end(): return []                              # that one is Pip's
	if m.pending != "": return ["stick", m.die_rects[2].get_global_rect(), "Click a die to put it on"]
	if not learnt().has("buy") and m.charms.size() < 5:
		for j in m.shop.size():
			if m.shop[j].k == "c" and m._item(m.shop[j]).c <= m.coins and j < m.shop_row.get_child_count():
				return ["buy", m.shop_row.get_child(j).get_global_rect(), "Buy a charm. It helps every hand"]
	return ["next", m.next_button.get_global_rect(), "Click Next for the next round"]

# ---------- showing it ----------

func _process(dt: float) -> void:
	if m == null: return
	dt = minf(dt, .05)
	t += dt
	_room(dt)
	if is_instance_valid(m.meta.hall): return
	_watch(dt)
	var n := _next()
	if not n.is_empty() and n[1].size.x < 4.: n = []
	# The bar: said once, after the first hand, while there is nothing else to look at.
	if not n.is_empty() and n[0] == "roll" and learnt().has("score") and not learnt().has("bar"):
		n = ["bar", m.meter_fill.get_parent().get_global_rect(), "Fill this bar before your hands run out"]
		bar_for += dt
		if bar_for > 5.5: _learn("bar")
	if not n.is_empty() and (learnt().has(n[0]) or n[0] in ["file", "over"]) and still < (3. if n[0] in ["file", "over"] else LATER): n = []
	if n.is_empty():
		shown = move_toward(shown, 0., dt/.18)
		if shown == 0.: step = ""
	else:
		if step != n[0] or n[1].get_center().distance_to(aim.get_center()) > 30.:
			under = n[1].end.y < 322.
			hand.texture = preload("res://assets/demo_hand.png") if under else preload("res://assets/demo_hand_down.png")
			hand.pivot_offset = _tip()
			from = at if shown > 0. else _place(n[1])+Vector2(70, 60 if under else -60)
			way = 0.
			step = n[0]
			words.text = n[2]
			note.reset_size()
			note_at = Vector2(-1, -1)
		aim = n[1]
		words.text = n[2]
		shown = move_toward(shown, 1., dt/.25)
	box.modulate.a = shown
	box.visible = shown > 0.
	if not box.visible: return
	way = minf(1., way+dt/.62)
	var e := way*way*way*(way*(way*6.-15.)+10.)                    # it sets off and arrives gently, a little round
	var to := _place(aim)
	var side := (to-from).orthogonal()*.10*sin(e*PI)
	# It taps: down on the spot, a moment there, and back. Never quite the same way twice.
	var beat := fposmod(t, 1.7)
	var tap := smoothstep(.0, .20, beat)*(1.-smoothstep(.30, .62, beat)) if way >= 1. and not m.flashes.calm else 0.
	var float_ := Vector2(sin(t*1.3), sin(t*1.9+1.))*1.1
	at = from.lerp(to, e)+side
	var tip := at+(float_+Vector2(7, 9 if under else -9))*(1.-tap)
	hand.position = (tip-_tip()).round()
	hand.rotation = .05*sin(t*1.1)*(1.-tap)-.05*tap
	hand.scale = Vector2.ONE*(1.-.05*tap)
	_say_where()
	box.queue_redraw()

## The fingertip rests in the lower right part, so what is written there can still be read.
func _tip() -> Vector2: return TIP if under else Vector2(TIP.x, 64.-TIP.y)

func _place(r: Rect2) -> Vector2:
	if not under: return Vector2(r.end.x-minf(16., r.size.x*.25), r.position.y+minf(9., r.size.y*.28))
	return Vector2(r.end.x-minf(16., r.size.x*.25), r.end.y-minf(9., r.size.y*.28))

## Above the thing if there is room, else below; never under the hand, never off the screen.
func _say_where() -> void:
	var s := note.size
	var p := Vector2(aim.get_center().x-s.x*.5, aim.position.y-s.y-9.)
	if p.y < 4.: p = Vector2(aim.get_center().x-s.x*.5-20., aim.end.y+8.)
	match step:
		"roll", "again", "score": p.y = aim.position.y-s.y-27.                     # between the names and what the hand is worth
		"keep": p.x = minf(p.x, 430.-s.x)                                          # not over the bar
		"file", "bar", "next": p = Vector2(aim.position.x-s.x-9., aim.get_center().y-s.y*.5)
	p = p.clamp(Vector2(4, 4), Vector2(636, 356)-s)
	note.position = p.round()

func _ring() -> void:
	var k := .5+.5*sin(t*4.2) if not m.flashes.calm else .6
	for a in (spots if step == "keep" and not spots.is_empty() else [aim]): _one(a.grow(3.+1.5*k), k)

func _one(r: Rect2, k: float) -> void:
	for q in [[5., .16], [3., .28]]:
		var glow := StyleBoxFlat.new()
		glow.draw_center = false
		glow.border_color = Color(1., .78, .25, q[1]*(.5+.5*k))
		glow.set_border_width_all(int(q[0]))
		glow.set_corner_radius_all(9)
		box.draw_style_box(glow, r.grow(q[0]))
	var line := StyleBoxFlat.new()
	line.draw_center = false
	line.border_color = Color("ffc23d")
	line.set_border_width_all(3)
	line.set_corner_radius_all(7)
	box.draw_style_box(line, r)

# ---------- in the two fears: only the keys, once, when you can move ----------

func _room(dt: float) -> void:
	var h = m.meta.hall
	if not is_instance_valid(h) or not "controls_at" in h:
		if room_for > 0.:
			room_for = 0.
			layer = 58
			_keys(false)
		return
	box.visible = false
	var id := str(h.get_script().resource_path)
	if room_seen.has(id): return
	if room_for == 0. and (h.t < 1. or h.t < h.controls_at or h.scare >= 0. or h.exiting >= 0.): return
	room_for += dt
	layer = 104
	_keys(true)
	var a := smoothstep(0., .5, room_for)*(1.-smoothstep(ROOM_WORDS-.8, ROOM_WORDS, room_for))
	keys.modulate.a = a
	if room_for >= ROOM_WORDS or h.exiting >= 0.:
		room_seen[id] = true
		_keys(false)

var keys: HBoxContainer

func _keys(on: bool) -> void:
	if keys == null:
		if not on: return
		keys = HBoxContainer.new()
		keys.add_theme_constant_override("separation", 5)
		keys.mouse_filter = Control.MOUSE_FILTER_IGNORE
		for pair in [["W A S D", "walk"], ["Mouse", "look"], ["E", "use"], ["Esc", "stop"]]:
			var cap := PanelContainer.new()
			var look := StyleBoxFlat.new()
			look.bg_color = Color(.93, .92, .87, .92)
			look.border_color = Color(.45, .44, .42)
			look.border_width_bottom = 2
			look.set_corner_radius_all(3)
			look.content_margin_left = 6
			look.content_margin_right = 6
			cap.add_theme_stylebox_override("panel", look)
			var l := Label.new()
			l.text = pair[0]
			l.add_theme_font_size_override("font_size", 13)
			l.add_theme_color_override("font_color", Color("1d1c22"))
			cap.add_child(l)
			keys.add_child(cap)
			var w := Label.new()
			w.text = pair[1]+"   "
			w.add_theme_font_size_override("font_size", 13)
			w.add_theme_color_override("font_color", Color("e8e6dd"))
			w.add_theme_constant_override("outline_size", 4)
			w.add_theme_color_override("font_outline_color", Color(0, 0, 0, .8))
			keys.add_child(w)
		add_child(keys)
	keys.visible = on
	if on: keys.position = Vector2(320-keys.size.x*.5, 252).round()
