extends Control
## main.box: the shop sometimes sells a small wooden box. It says not to open it.
## Left shut it is worth more every round. To open it, hold the mouse on the lid: it comes up slowly, the music goes, and you wait for it.
## There is nothing in it but coins. There never is.
const HOLD := 3.3
const WOOD := Color("a9764a")
var m
var have := false
var rounds := 0
var emptied := false
var lift := 0.                     # 0 shut, 1 open
var down := false
var over := false
var wait := 0.
var hop := 0.
var hands := 0
var lid_from := 0.
var creak: AudioStreamPlayer
var opened_t := -1.
var shut_itself := false

func _ready() -> void:
	position = Vector2(20, 246)
	size = Vector2(44, 40)
	mouse_default_cursor_shape = CURSOR_POINTING_HAND
	texture_filter = TEXTURE_FILTER_NEAREST
	creak = AudioStreamPlayer.new()
	creak.stream = load("res://audio/table/box_creak.wav")
	creak.volume_db = -9.
	creak.bus = "Fx"
	add_child(creak)
	mouse_entered.connect(func(): over = true)
	mouse_exited.connect(func():
		over = false
		_let_go())
	hide()

func worth() -> int: return 0 if emptied else mini(12, 2+2*rounds)
func late() -> bool: return m.L.phase_of(m.srun()) >= 3 or m.hz.steps >= 2

func reset() -> void:
	have = false
	rounds = 0
	emptied = false
	lift = 0.
	opened_t = -1.
	hands = 0
	shut_itself = false
	_let_go()

func buy() -> void:
	reset()
	have = true
	m.say("Oh. That one. ...Don't open it. It's worth more if you don't.", "normal")

func round_begins() -> void:
	if have and not emptied: rounds += 1

func on_hand() -> void:
	if not have: return
	hands += 1
	if emptied:
		# You left it standing open.
		if lift > .9 and hands >= 3 and late() and not m.flashes.calm:
			lift = 0.
			shut_itself = true
		return
	if randf() < .4: _stir()

func _stir() -> void:
	var what: String = (["box_move", "box_scratch", "box_roll"] if late() else ["box_move", "box_roll"]).pick_random()
	if what == "box_move": hop = 1.
	_hear(what, -15.)

func _hear(file: String, db: float) -> void:
	var p := AudioStreamPlayer.new()
	p.stream = load("res://audio/table/%s.wav" % file)
	p.volume_db = db
	p.bus = "Fx"
	p.finished.connect(p.queue_free)
	add_child(p)
	p.play()

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed and m.phase == "play" and not m.busy and not m.scene() and opened_t < 0. and lift < .99:
			down = true
			if lift <= 0.: _hear("lift", -8.)
			creak.play(lift*HOLD)
		elif not e.pressed: _let_go()

func _let_go() -> void:
	if not down: return
	down = false
	creak.stop()

func _process(dt: float) -> void:
	visible = have and m.phase == "play"
	if not visible:
		_let_go()
		if opened_t < 0.:
			if lift > 0. and lift < 1.:
				lift = 0.
				m.hush = 1.
			return
	tooltip_text = ("A box. It's empty." if emptied else "A box. Worth %d coins now, more every round you leave it shut.\nHold the mouse on it to open it." % worth()) if not down else ""
	hop = move_toward(hop, 0., dt*3.5)
	if m.scene() or m.menus.blocking_menu(): _let_go()
	if down:
		lift = minf(1., lift+dt/HOLD)
		m.hush = move_toward(m.hush, 0., dt*1.4)
		if lift >= 1.:
			down = false
			creak.stop()
			opened_t = 0.
	elif opened_t >= 0.:
		opened_t += dt
		# It is open. The quiet goes on for just as long as you can stand it.
		if opened_t > 1.7:
			opened_t = -1.
			m.hush = 1.
			_give()
	elif lift > 0. and lift < 1.:
		lift = maxf(0., lift-dt*3.2)
		if lift <= 0.:
			m.hush = 1.
			_hear("box_shut", -8.)
	queue_redraw()

func _give() -> void:
	if emptied:
		m.say("Still nothing. ...What are you hoping for?" if not shut_itself else "Empty. I looked too. ...I wasn't the one who shut it.", "normal")
		shut_itself = false
		return
	var n := worth()
	emptied = true
	hands = 0
	m.coins += n
	m._pop("+%d coins" % n)
	m.sfx.play("coin")
	m.say(["Just coins! Hehe. What did you think was in there?", "Coins. See? You were holding your breath.", "Only coins. ...It was lighter than I remember."].pick_random() if rounds < 4
		else "You waited %d rounds. I would have opened it on the first night." % rounds, "happy")
	m.refresh()

func _draw() -> void:
	var y := 15.+(-3. if hop > .5 else 0.)
	var x := 5.+(1. if hop > .25 and hop <= .5 else 0.)
	var ink := Color("2b1c2e")
	draw_rect(Rect2(x-2, 37, 38, 2), Color(0, 0, 0, .20))
	draw_rect(Rect2(x, y+6, 34, 16), ink)
	draw_rect(Rect2(x+1, y+7, 32, 14), WOOD)
	draw_rect(Rect2(x+1, y+17, 32, 4), WOOD.darkened(.22))
	for k in [9., 13., 18.]: draw_rect(Rect2(x+3+k, y+8+fmod(k, 5.), 9, 1), WOOD.darkened(.14))
	for k in [2., 30.]: draw_rect(Rect2(x+k, y+8, 2, 12), Color("5f4a55"))
	draw_rect(Rect2(x+14, y+10, 6, 6), Color("5f4a55"))
	draw_rect(Rect2(x+16, y+12, 2, 2), ink)
	# The lid turns on its back edge: seen from here it rises and gets thinner, and the dark under it grows.
	var up := roundf(lift*11.)
	if up > 0.: draw_rect(Rect2(x+1, y+6-up*.75, 32, up*.75+1), Color("09060c"))
	var thick := maxf(4., 7.-lift*3.)
	var top := y+1-up
	draw_rect(Rect2(x-1, top, 36, thick), ink)
	draw_rect(Rect2(x, top+1, 34, thick-2), WOOD.lightened(.16 if over else .07))
	if thick > 5.: draw_rect(Rect2(x+2, top+1, 30, 1), WOOD.lightened(.28))
