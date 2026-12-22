extends Control
## main.dares: at the start of some rounds Pip slides a slip of paper across the table and dares you to do something.
## You put coins on it by clicking the slip, and get them back threefold if you manage. Ignore it and it costs nothing.
## Late in the story some dares are about you instead of the dice: hold still, close your eyes, keep looking. The room goes quiet, something
## seems to come nearer, and then nothing happens at all. That is the whole point: there is never a scare at the end of one.
const DICE := {
	"straight": ["Score a straight", 2, 6], "full": ["Score a full house", 2, 7], "once": ["One roll, then score %d", 1, 4],
	"nosix": ["Score 3 hands without a 6", 1, 4], "sum13": ["Make the dice add up to 13", 2, 7],
	"early": ["Win with 2 hands to spare", 2, 6], "same": ["Same combo, twice running", 1, 4]}
const YOU := {"still": "Don't touch anything", "eyes": "Close your eyes", "look": "Keep the mouse on me"}
const FIRST := ["I dare you!", "Bet you can't!", "Dare you. Double dare you!", "Ooh, I know. Try this one!"]
const DONE := ["You did it! ...I was so sure you wouldn't.", "Okay, okay! A dare's a dare.", "Hehe! Pay up, Pip."]
const LOST := ["Aww. That's mine now.", "Told you! Hehe.", "Next time. There's always a next time."]
var m
var id := ""
var taken := false
var need := 0
var count := 0
var last := ""
var stake := 0
var pays := 0
var testing := false               # one of the dares about you is going on
var t := 0.
var gone := 0.                     # until then: time the slip has been leaving
var told := {}
var from := Vector2.ZERO
var slip := Button.new()
var words := Label.new()
var dark := ColorRect.new()
var ended := false
var told_run := -1

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	dark.size = Vector2(640, 360)
	dark.mouse_filter = MOUSE_FILTER_IGNORE
	# The dark comes in from the edges towards one place. (The shader must be whole before the material gets it.)
	var night := Shader.new()
	night.code = "shader_type canvas_item;uniform vec2 at=vec2(.09,.13);uniform float amount=0.;uniform float opened=1.;void fragment(){vec2 d=(floor(UV*vec2(320.,180.))/vec2(320.,180.)-at)*vec2(1.78,1.);float k=smoothstep(opened*.75,opened*.75+.65,length(d));COLOR=vec4(.02,.01,.03,mix(k,1.,1.-smoothstep(0.,.12,opened))*amount);}"
	dark.material = ShaderMaterial.new()
	dark.material.shader = night
	dark.hide()
	add_child(dark)
	slip.focus_mode = FOCUS_NONE
	slip.position = Vector2(76, 103)
	slip.size = Vector2(290, 20)
	slip.pivot_offset = slip.size*.5
	slip.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	var paper := StyleBoxFlat.new()
	paper.bg_color = Color("fff3c4")
	paper.border_color = Color("3a2a40")
	paper.set_border_width_all(1)
	paper.shadow_color = Color(0, 0, 0, .18)
	paper.shadow_size = 1
	paper.shadow_offset = Vector2(1, 2)
	for k in ["normal", "disabled"]: slip.add_theme_stylebox_override(k, paper)
	var lit: StyleBoxFlat = paper.duplicate()
	lit.bg_color = Color("ffe98f")
	for k in ["hover", "pressed"]: slip.add_theme_stylebox_override(k, lit)
	words.set_anchors_preset(Control.PRESET_FULL_RECT)
	words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	words.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	words.add_theme_font_size_override("font_size", 14)
	words.add_theme_color_override("font_color", Color("3a2a40"))
	words.mouse_filter = MOUSE_FILTER_IGNORE
	slip.add_child(words)
	slip.pressed.connect(take)
	slip.hide()
	add_child(slip)

func late() -> bool: return m.L.phase_of(m.srun()) >= 3 or m.hz.steps >= 2

## A new round. force: which one, for tests and F9.
func begin(force := "") -> void:
	clear()
	if force == "":
		if m.tut >= 0 or m.round_n < 2 or m.coins < 1 or randf() > .6 or m.fears.active != null: return
		if late() and told_run != m.runs and not m.flashes.calm and m.flashes.can_beat() and randf() < .45: force = YOU.keys().pick_random()
		else: force = DICE.keys().pick_random()
	id = force
	if DICE.has(id):
		stake = DICE[id][1]
		pays = DICE[id][2]
		if m.coins < stake:
			clear()
			return
		need = maxi(20, int(round(m.target*.2/10.))*10)
	else:
		stake = 0
		pays = 5
	if m.treat.get("sugar", false):
		pays *= 2
		m.treat["sugar"] = false
	ended = false
	_write()
	slip.disabled = false
	slip.show()
	slip.modulate.a = 1.
	slip.rotation = -.5
	slip.position = Vector2(20, 60)
	slip.scale = Vector2(.3, .3)
	var tw := create_tween().set_parallel()
	tw.tween_property(slip, "position", Vector2(76, 103), .42).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(slip, "rotation", -.012, .46).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(slip, "scale", Vector2.ONE, .3)

func clear() -> void:
	id = ""
	taken = false
	count = 0
	last = ""
	gone = 0.
	if testing: _finish(false)
	slip.hide()

func _task() -> String:
	if YOU.has(id): return YOU[id]
	return DICE[id][0] % need if DICE[id][0].contains("%d") else DICE[id][0]

func _write() -> void:
	if taken: words.text = _task()+("   %d / 3" % count if id == "nosix" else "")+"   +%d" % pays
	else: words.text = "Dare?  "+_task()+("   %d in, %d out" % [stake, pays] if stake > 0 else "   +%d" % pays)
	slip.tooltip_text = "" if taken else "Click to take the dare. "+("It costs %d now and pays %d if you manage it this round." % [stake, pays] if stake > 0 else "It costs nothing.")+" Leave it and nothing happens."
	words.add_theme_font_size_override("font_size", 14 if words.text.length() < 43 else 12)

func take() -> void:
	if id == "" or taken or testing or m.phase != "play" or m.busy or m.scene(): return
	if m.coins < stake:
		m.say("You need %d coins to take that one." % stake, "worried")
		return
	m.coins -= stake
	taken = true
	slip.tooltip_text = ""
	m.sfx.play("coin" if stake > 0 else "blip")
	_write()
	slip.disabled = true
	create_tween().tween_property(slip, "rotation", .0, .15)
	if YOU.has(id): _test()
	else: m.say(FIRST.pick_random(), "happy")
	m.refresh()

## A hand has been scored. r: the result, used: rolls it took, sum: of all five dice. True if Pip said something about it.
func scored(r: Dictionary, total: int, used: int, vals: Array, won: bool) -> bool:
	if id == "": return false
	if not taken:                       # you played on without it: Pip takes the slip back
		_away()
		return false
	if YOU.has(id): return false
	var ok := false
	match id:
		"straight": ok = r.t in ["small", "large"]
		"full": ok = r.t == "full"
		"once": ok = used == 1 and total >= need
		"nosix":
			if 6 not in vals: count += 1
			ok = count >= 3
		"sum13": ok = vals.reduce(func(a, b): return a+b, 0) == 13
		"early": ok = won and m.hands >= 2
		"same":
			ok = last == r.t
			last = r.t
	if ok:
		_pay()
		return true
	_write()
	if won or m.hands <= 0 or (id == "early" and m.hands < 3):
		m.say(LOST.pick_random(), "happy")
		_away()
		return true
	return false

func _pay() -> void:
	m.coins += pays
	m._pop("+%d coins" % pays)
	m.sfx.play("jackpot", -8.)
	m.say(DONE.pick_random(), "happy")
	m.hz.answers["dares"] = int(m.hz.answers.get("dares", 0))+1
	_away()

func _away() -> void:
	id = ""
	taken = false
	slip.disabled = true
	var tw := create_tween().set_parallel()
	tw.tween_property(slip, "position", Vector2(14, 44), .3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.tween_property(slip, "scale", Vector2(.25, .25), .3)
	tw.tween_property(slip, "modulate:a", 0., .1).set_delay(.2)
	tw.chain().tween_callback(func(): if id == "": slip.hide())

# ---- the dares about you
func _test() -> void:
	testing = true
	told_run = m.runs
	t = 0.
	told.clear()
	from = m.touch.mouse
	m.flashes.beat(45., 10.)
	m.say({"still": "Ten seconds. Don't touch the mouse. Don't touch anything. ...Go.", "eyes": "Close them. No peeking. I'll tell you when.",
		"look": "Put the mouse on me and leave it there. ...I want to see how long you can."}[id], "normal")
	dark.show()
	dark.material.set_shader_parameter("amount", 0.)

func _once(at: float, what: String) -> bool:
	if t < at or told.has(what): return false
	told[what] = true
	return true

func _hear(file: String, db: float) -> void:
	var p := AudioStreamPlayer.new()
	p.stream = load("res://audio/%s.wav" % file)
	p.volume_db = db
	p.bus = "Fx"
	p.finished.connect(p.queue_free)
	add_child(p)
	p.play()

func _process(dt: float) -> void:
	if not testing: return
	if m.phase != "play" or m.menus.title.visible:
		_finish(false)
		return
	if m.menus.blocking_menu():                                    # paused: it waits, and moving the mouse there doesn't count
		from = m.touch.mouse
		return
	t += dt
	m.hush = move_toward(m.hush, 0., dt*.8)
	var pip: Vector2 = m.pip_rect.position+Vector2(34, 34)
	var on_pip: bool = m.touch.mouse.distance_to(pip) < 38.
	var u := clampf((t-2.)/8., 0., 1.)
	var set_ := func(d: float, o: float):
		dark.material.set_shader_parameter("amount", d)
		dark.material.set_shader_parameter("opened", o)
	dark.material.set_shader_parameter("at", pip/Vector2(640, 360))
	if id == "eyes":
		set_.call(clampf((t-1.6)/.9, 0., 1.), 0.)
		dark.mouse_filter = MOUSE_FILTER_STOP
	else: set_.call(smoothstep(0., .35, u)*.93, lerpf(1., .20, smoothstep(0., 1., u)))
	if t < 2.:
		from = m.touch.mouse
		return
	# Everything here says that something is about to happen.
	if _once(3.4, "floor"): _hear("table/floor", -13.)
	if _once(5., "near"): _hear("table/near", -12. if id == "eyes" else -17.)
	if _once(7.6, "floor2") and id != "look": _hear("table/floor", -7.)
	if _once(9.4, "heart"): _hear("wipe/heart", -9.)
	if t > 2.6 and ((id == "still" and m.touch.mouse.distance_to(from) > 7.) or (id == "look" and not on_pip and t > 4.5)):
		_finish(false)
		m.say("You moved. ...It's okay. So did I." if id == "still" else "You looked away. ...What did you see?", "normal")
		_away()
		return
	# And then a little longer than you thought.
	if t > 12.:
		var was := id
		_finish(true)
		m.coins += pays
		m._pop("+%d coins" % pays)
		m.say({"still": "...See? Nothing happened. Nothing ever happens. Good job.", "eyes": "Okay. Open. ...I was here the whole time.",
			"look": "Okay! You can stop now. ...You can stop now."}[was], "happy")
		_away()
		m.refresh()

func _finish(slow: bool) -> void:
	testing = false
	dark.mouse_filter = MOUSE_FILTER_IGNORE
	m.hush = 1.
	for c in get_children():
		if c is AudioStreamPlayer: c.queue_free()
	if not slow:
		dark.hide()
		return
	var d: float = dark.material.get_shader_parameter("amount")
	var tw := create_tween()
	tw.tween_method(func(v: float): dark.material.set_shader_parameter("amount", v), d, 0., 1.3)
	tw.tween_callback(func(): if not testing: dark.hide())

func _input(e: InputEvent) -> void:
	if testing and t > 2.6 and id == "still" and e is InputEventKey and e.pressed and e.keycode != KEY_ESCAPE:
		_finish(false)
		m.say("You moved. ...It's okay. So did I.", "normal")
		_away()
