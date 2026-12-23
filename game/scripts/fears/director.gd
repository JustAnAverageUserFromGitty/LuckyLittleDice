extends Node
## Connects the fears to the dice game: which rule is active, what a 3D room reported, and what the
## player has found. main.gd calls the hooks below and knows nothing about any single fear.

const Registry := preload("res://scripts/fears/registry.gd")
const OUTCOMES := ["completed", "skipped", "cancelled", "preview", "caught"]
# What finishing a fear's room unlocks.
const UNLOCKS := {"F001": "steady"}

var m
var active = null            # the running modifier, or null
var practice := false        # started from F9: nothing is recorded
var hidden: Array = [false, false, false, false, false]
var hidden_before: Array = [false, false, false, false, false]
var steady = preload("res://scripts/fears/steady.gd").new()
var room_id := ""            # the 3D room that is open
var lights_on: bool:
	get: return bool(book().get("lights_on", false))
var _after: Callable
var _after_save := ""
var _goal_before := 0
# UI
var shade: ColorRect
var covers: Array = []
var marks: Array = []
var line: Label
var steady_btn: Button
var lights_btn: Button


# ---------- Saved progress ----------

## Progress for this save file. It lives in the story answers, so erasing a file erases it too.
func book() -> Dictionary:
	var a: Dictionary = m.hz.answers
	if not a.get("fears") is Dictionary:
		a["fears"] = {"v": 1, "found": {}, "unlocked": [], "lights_on": false}
		# Saves from before this system: the workshop counts, and its dice round is still owed.
		if a.get("water_break_seen", false):
			a["door_asked"] = true
			_entry("F001")["room"] = true
			_unlock("F001")
	var b: Dictionary = a["fears"]
	if not b.get("found") is Dictionary:
		b["found"] = {}
	if not b.get("unlocked") is Array:
		b["unlocked"] = []
	return b


func _entry(id: String) -> Dictionary:
	var found: Dictionary = book()["found"]
	if not found.get(id) is Dictionary:
		found[id] = {"visits": 0, "room": false, "dice": false, "outcome": ""}
	return found[id]


func _unlock(id: String) -> void:
	var list: Array = book()["unlocked"]
	if UNLOCKS.has(id) and not list.has(UNLOCKS[id]):
		list.append(UNLOCKS[id])


func owns(thing: String) -> bool:
	return book()["unlocked"].has(thing) or (practice and active != null)


func discovered() -> Array:
	return book()["found"].keys().filter(func(id): return not Registry.EXTRA.has(id))


func room_done(id: String) -> bool:
	return book()["found"].has(id) and bool(_entry(id).get("room", false))


## Both halves: the 3D room and the dice round.
func complete(id: String) -> bool:
	return room_done(id) and bool(_entry(id).get("dice", false))


## A finished room whose dice round hasn't been played yet (the player quit in between).
func owed(id: String) -> bool:
	return room_done(id) and not complete(id) and Registry.rule_path(id) != ""


# ---------- What the player can handle ----------

const Preferences := preload("res://phobias/preferences.gd")
const STRONG := 20  # answers needed for the stronger version

## The opening answers, kept in this save file.
func prefs() -> Dictionary:
	var a: Dictionary = m.hz.answers
	if not a.get("prefs") is Dictionary:
		a["prefs"] = {}
	var p: Dictionary = a["prefs"]
	for key in ["answers","limits"]:
		if not p.get(key) is Dictionary:
			p[key] = {}
	for tag in p.limits.keys():
		if not Preferences.DB.TOPICS.has(tag) or not p.limits[tag] in ["gentle","avoid"]:
			p.limits.erase(tag)
	for key in ["started","finished"]:
		if not p.get(key) is bool:
			p[key] = false
	return p


## phobias/preferences.gd working directly on this file's answers.
func taste() -> RefCounted:
	var t := Preferences.new()
	t.answers = prefs().answers
	t.limits = prefs().limits
	return t


## "standard", "gentle" or "avoid" for one fear.
func mode(id: String) -> String:
	var how: String = taste().eligibility(Registry.info(id))
	if id == "ROUTE9" and how == "avoid": how = "gentle"     # the end of the story is for everybody. It only gets quieter
	return "avoid" if how == "gentle" and not Registry.GENTLE.has(id) else how


func allows(id: String) -> bool:
	return mode(id) != "avoid"


func deep_answers() -> int:
	var given: Dictionary = prefs().answers
	return given.keys().filter(func(k): return not str(k).begins_with("intro_") and str(given[k]) != "skip").size()


## Answered enough of the long questions to ask for the stronger version.
func deep() -> bool:
	return deep_answers() >= STRONG


func ready_room(room, id: String) -> void:
	room.mild = mode(id) == "gentle"
	room.deep = deep() and not room.mild


## Something the player told Pip at the start, for Pip to bring up later. "" if there is nothing.
func told() -> String:
	var said := []
	for q in Preferences.DB.later():
		if q.kind == "chat" and prefs().answers.get(q.id) in q.keys:
			said.append(q.labels[q.keys.find(prefs().answers[q.id])])
	return "" if said.is_empty() else said.pick_random()


# ---------- 3D rooms ----------

## Permission only. Launchers still check discoveries, phase and interruptions.
func campaign_entry(id:String,entry:String)->bool:
	if m.meta.tour or m.demo:return false          # the demo opens its own two (demo.gd)
	if Registry.registered(id,entry):
		var required:int=Registry.CAMPAIGN[id].get("round",0)
		return (required==0 or required==m.round_n) and allows(id)
	if not OS.is_debug_build():return false
	if Registry.registered(id,entry,"marco"):
		if m.campaign.enabled:return false
		return (m.clock.marco or m.offer.on) and allows(id)
	if Registry.registered(id,entry,"dive"):
		return m.clock.dive
	return false

## Rooms implement start(main) and emit done(result) once after restoring
## the mouse, audio and main.process_mode.
var follows: Node
## `made`: the room itself, if it was made ahead (demo.gd)
func open_room(id: String, preview := false, made: Node = null) -> bool:
	# Workshop and dive have their own launchers. Generic previews never award credit.
	var study:bool=m.campaign.live() and m.campaign.launching==id and id in m.campaign.ROUTES and allows(id)
	if not preview and not study and not campaign_entry(id,"offer"):return false
	if preview and (Registry.info(id).is_empty() or not allows(id)):return false
	if is_instance_valid(m.dive_room) or room_id!="":return false
	var path := Registry.room_path(id)
	if path == "" or is_instance_valid(m.meta.hall) or DisplayServer.get_name() == "headless":
		return false
	var room = made
	if room == null:
		var res = load(path)
		if res==null or (res is Script and not res.can_instantiate()):
			push_warning("Cannot start room "+id)
			return false
		room = res.instantiate() if res is PackedScene else res.new()
	m.meta.hall = room
	if made == null:
		m.meta.add_child(room)
		ready_room(room, id)
	if "preview" in room:
		room.preview = preview
	opened(id, preview)
	room.done.connect(func(result):
		m.meta.hall = null
		var how := room_result(id, result, preview)
		if id == "ROUTE9" and how == "completed":  # out of the dark and straight on, without the table in between
			m._save()
			m.endings.play("ninth")
			return
		if preview or m.campaign.story:
			if not is_instance_valid(follows):
				follows = preload("res://scripts/follows.gd").new()
				m.add_child(follows)
			follows.come(m, id)
		if preview and Registry.STUDIES.has(id) and str(result)=="completed" and m.phase=="play":
			_study_return(id)
		if not preview:
			m._save())
	if made: room.go_on()
	else: room.start(m)
	return true

# Temporary lines for the three F9 studies. No discovery, unlock or clock credit.
func _study_return(id:String):
	match id:
		"F095":
			m.say("4,812 games together! ...Does it count if he was in the other room?", "normal")
		"F014":
			m.say("I held my breath for you. Then I remembered I don't have to.", "happy")
		"F051":
			m.say("One more? Oh. I keep saying that. We can stop here.", "normal")


func opened(id: String, preview := false) -> void:
	room_id = id
	if not preview:
		var e := _entry(id)
		e["visits"] = int(e.get("visits", 0)) + 1
		if is_instance_valid(m.meta.hall):m.campaign.started(id,m.meta.hall)


## What the room said when it closed. Accepts true / false, an outcome name, or
## {"outcome": "completed", "data": {...}}. The data reaches the dice rule as modifier.data.
## Returns the outcome, or "ignored" if that room isn't open (a second signal, for example).
func room_result(id: String, result, preview := false) -> String:
	if room_id != id:
		return "ignored"
	room_id = ""
	var outcome := "cancelled"
	var data := {}
	if result is bool:
		outcome = "completed" if result else "cancelled"
	elif result is String or result is StringName:
		outcome = str(result)
	elif result is Dictionary:
		outcome = str(result.get("outcome", "cancelled"))
		if result.get("data") is Dictionary:
			data = result["data"]
	if not OUTCOMES.has(outcome):
		push_warning("%s reported an unknown outcome: %s" % [id, outcome])
		outcome = "cancelled"
	if preview:
		outcome = "preview"
	if outcome == "preview":
		return outcome
	var e := _entry(id)
	if not (bool(e.get("room", false)) and outcome == "cancelled"):
		e["outcome"] = outcome
	if Registry.EXTRA.has(id) and outcome != "cancelled":
		m.hz.answers[id.to_lower()] = outcome  # it happened. Pip never mentions it
	if outcome != "cancelled":
		e["room"] = true
		_unlock(id)
		if owed(id):
			begin(id, data)
	m.campaign.finish(id,outcome)
	return outcome


# ---------- The dice round ----------

func begin(id: String, data := {}, as_practice := false) -> bool:
	if not as_practice and not Registry.campaign_rule(id):return false
	var path := Registry.rule_path(id)
	if path == "" or m.phase != "play" or m.busy:
		return false
	abort()
	active = load(path).new()
	active.m = m
	active.fears = self
	active.id = id
	active.data = data
	active.mild = mode(id) == "gentle"
	active.deep = deep() and not active.mild
	practice = as_practice
	_goal_before = m.target
	_scale_goal()
	active.start()
	if active.deep and not practice and told() != "":
		m.say("\"%s.\" That’s what you said. I wrote it down." % told(), "normal")
	m.refresh()
	return true


## Round 10 again after quitting halfway: the room isn't repeated, but its dice round is.
func resume() -> bool:
	if m.meta.tour or active != null:
		return false
	for id in book()["found"].keys():
		if not Registry.campaign_rule(id):continue
		if owed(id) and allows(id) and load(Registry.rule_path(id)).new().resume_round() == m.round_n:
			return begin(id)
	return false


## Runs f when the fear round is over, or right now if there isn't one.
func after_round(f: Callable) -> void:
	if active == null:
		f.call()
	else:
		_after = f
		_after_save = m.save_path


func round_over() -> void:
	if active == null:
		return
	if not practice:
		_entry(active.id)["dice"] = true
	var f := _after
	var file := _after_save
	_close()
	if f.is_valid():
		m.when_quiet(func():
			if m.save_path == file and not m.menus.title.visible:
				f.call())


## Stop without recording anything. An unfinished dice round stays owed.
func abort() -> void:
	if active != null:
		if m.phase == "play":
			m.target = _goal_before
		_close()


func _close() -> void:
	active.stop()
	active = null
	practice = false
	_after = Callable()
	_clear_dark()
	steady.clear()
	refresh()


func _clear_dark() -> void:
	hidden = [false, false, false, false, false]
	hidden_before = hidden.duplicate()


func _scale_goal() -> void:
	m.target = maxi(10, int(round(_goal_before * active.goal_scale() / 10.0)) * 10)


func set_lights(on: bool) -> void:
	book()["lights_on"] = on
	if active != null:
		if on:
			_clear_dark()
		_scale_goal()
	m._save()
	m.refresh()


# ---------- Hooks called by main.gd ----------

func on_hand() -> void:
	_clear_dark()
	steady.hand()
	if active != null:
		active.hand()


func before_roll(targets: Array) -> void:
	hidden_before = hidden.duplicate()
	if active != null:
		active.before_roll(targets)
	steady.before_roll(targets)


func rolled(targets: Array) -> void:
	if active != null:
		active.rolled(targets)
	steady.rolled()


func on_score() -> void:
	if active != null:
		active.scoring()


func bonus(result: Dictionary) -> int:
	return active.bonus(result) if active != null else 0


func click(i: int) -> bool:
	return steady.click(i) or (active != null and active.click(i))


func any_hidden() -> bool:
	return hidden.has(true)


## Which dice would be dark after a notebook move. A die that copies a dark neighbour stays dark,
## or the move would give the answer away.
func hidden_after(kind: int) -> Array:
	var out := hidden.duplicate()
	for i in 5:
		if m.held[i] or m.sleepy[i]:
			continue
		match kind:
			2: out[i] = hidden_before[i] if m.notebook.previous.size() == 5 else hidden[i]
			3: out[i] = hidden[(i + 4) % 5]
			4:
				if i == 0 or i == 4:
					out[i] = hidden[2]
	return out


## The preview while some dice are dark: only what the lit ones are worth.
func preview_text(result_for: Callable) -> String:
	var lit := []
	for i in 5:
		if not hidden[i]:
			lit.append(m.dice[i][m.cur[i]])
	var dark := 5 - lit.size()
	if lit.is_empty():
		return "All %d dice are in the dark" % dark
	var r: Dictionary = result_for.call(lit)
	return "Lit dice: %s = %d   + %d dark" % [m.R.HANDS[r["t"]][0], r["total"], dark]


# ---------- Looks ----------

func build() -> void:
	steady.m = m
	steady.fears = self
	shade = ColorRect.new()
	shade.size = Vector2(640, 360)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = Shader.new()
	mat.shader.code = """shader_type canvas_item;
uniform vec2 lamp = vec2(228.0, 160.0);
uniform float amount = 0.0;
uniform float reach = 1.0;
void fragment() {
	vec2 p = floor(UV * vec2(320.0, 180.0)) * 2.0;
	float d = distance(p, lamp) / (118.0 * reach);
	float dark = smoothstep(0.35, 1.0, d);
	dark = floor(dark * 6.0) / 6.0;
	COLOR = vec4(0.07, 0.05, 0.13, mix(0.04, 0.60, dark) * amount);
}"""
	shade.material = mat
	shade.hide()
	m.stage.add_child(shade)
	m.stage.move_child(shade, m.shop_panel.get_index())
	for i in 5:
		var cover := Panel.new()
		cover.size = Vector2(44, 44)
		cover.position = Vector2(2, 2)
		cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cover.add_theme_stylebox_override("panel", m._box(Color("2a2338"), Color("a996d6"), 2, 8))
		m.die_rects[i].add_child(cover)
		var q: Label = m._label(Vector2.ZERO, 16, Color("cdbdf2"), cover)
		q.text = "?"
		q.size = cover.size
		q.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		q.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		cover.hide()
		covers.append(cover)
		var ring := Panel.new()
		ring.size = Vector2(52, 52)
		ring.position = Vector2(-2, -2)
		ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ring.add_theme_stylebox_override("panel", m._box(Color(1, 0.8, 0.3, 0.0), Color("ffc94d"), 2, 8))
		m.die_rects[i].add_child(ring)
		ring.hide()
		marks.append(ring)
	line = m._label(Vector2(16, 240), 14, Color("fff1cf"))
	line.size = Vector2(410, 16)
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	line.add_theme_color_override("font_outline_color", Color("2a2338"))
	line.add_theme_constant_override("outline_size", 4)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	steady_btn = _small("Steady", steady.press, Vector2(368, 266))
	lights_btn = _small("Lights", func(): set_lights(not lights_on), Vector2(8, 266))
	lights_btn.tooltip_text = "Keep the lights on: no dark dice and no silence. You still finish the fear."
	for node in [steady_btn, lights_btn, shade, line]:  # the shade covers the buttons, never the hint
		m.stage.move_child(node, m.shop_panel.get_index() - (1 if node.get_index() < m.shop_panel.get_index() else 0))


func _small(text: String, f: Callable, at: Vector2) -> Button:
	var b: Button = m._mk_btn(text, f)
	b.position = at
	b.size = Vector2(66, 34)
	b.add_theme_font_size_override("font_size", 14)
	b.add_theme_color_override("font_disabled_color", Color("654b60"))
	b.add_theme_stylebox_override("disabled", m._box(Color("ecdfd7"), Color("846c79"), 2, 4))
	b.hide()
	m.stage.add_child(b)
	return b


func refresh() -> void:
	if line == null:
		return
	var playing: bool = m.phase == "play"
	for i in 5:
		covers[i].visible = hidden[i] and playing and m.cur[i] >= 0 and not m.busy
		marks[i].visible = playing and steady.mark == i
	line.text = active.status() if active != null and playing and not m.busy else ""
	m.preview_lbl.position.y = 223 if active != null and playing else 230  # room for the hint
	lights_btn.visible = active != null and playing
	lights_btn.text = "Lights on" if lights_on else "Lights"
	steady_btn.visible = steady.available()
	steady_btn.text = steady.text()
	steady_btn.disabled = not steady.usable()
	steady_btn.tooltip_text = "Press S. Choose a die before you roll. It can't land in the dark, and you can put its old side back."


func _process(dt: float) -> void:
	if shade == null:
		return
	var on: bool = active != null and m.phase == "play" and not lights_on
	var mat: ShaderMaterial = shade.material
	var now: float = mat.get_shader_parameter("amount") if mat.get_shader_parameter("amount") != null else 0.0
	now = move_toward(now, 1.0 if on else 0.0, dt * 1.6)
	mat.set_shader_parameter("amount", now)
	shade.visible = now > 0.0
	if shade.visible:
		# The lamp follows the mouse slowly, and stays over the dice.
		var to: Vector2 = m.stage.get_local_mouse_position().clamp(Vector2(50, 120), Vector2(400, 215))
		var at = mat.get_shader_parameter("lamp")
		at = to if at == null else (at as Vector2).lerp(to, 1.0 - exp(-6.0 * dt))
		mat.set_shader_parameter("lamp", at)
	if active != null and m.phase == "play" and not m.busy and not m.scene():
		active.tick(dt)
