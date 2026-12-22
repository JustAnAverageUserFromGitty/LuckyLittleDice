extends Control
## Pip interrupts the dice game and proposes Marco Polo. NO is a trick: a drawn hand presses YES.
## The trick never touches the real mouse, the pause menu, quitting, settings or the microphone
## question, which is asked plainly and where No means no.

const Cur := preload("res://scripts/cursor.gd")
const LINES := [
	["Is my game boring?", 3.4],
	["Is it really THAT boring? You're just pressing buttons now.", 4.2],
	["Well, if this game is so boring, let's play something more fun.", 4.0],
	["Something we'll BOTH enjoy.", 2.8],
	["Let's play Marco Polo! You say Marco, and I'll say Polo. It'll be such fun!", 4.4],
]
const LOOK := 6             # how many hands back the pattern looks
const BORED := 5            # how many of those must look bored
const QUICK := 2.6          # seconds from a new hand to its score
const LOW := ["high","pair"]
const RUN := 4              # the ordinary way in: this run
const ROUND := 7            # and this round

var m
var on := false             # not in normal play until the user approves the encounter
var active := false
var step := -1
var wait := 0.0
var hands := []
var since := 0.0
var row := HBoxContainer.new()
var hand := TextureRect.new()
var pushing := -1.0
var waiting := false
var start_at := Vector2.ZERO
var end_at := Vector2.ZERO

func _ready() -> void:
	size = Vector2(640,360)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.position = Vector2(150,150)
	row.size = Vector2(160,40)
	row.add_theme_constant_override("separation",30)
	add_child(row)
	hand.texture = ImageTexture.create_from_image(Cur.hand(1,0,true))
	hand.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hand.scale = Vector2(2,2)
	hand.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hand)
	hide()


# ---------- When ----------
# These are patterns in how the dice are played. They say nothing about how the player feels.

func new_hand() -> void:
	since = 0

func scored(kind: String, rolls_left: int) -> void:
	var signs := int(since<QUICK)+int(rolls_left>0)+int(LOW.has(kind))
	hands.append(signs>=2)
	if hands.size()>LOOK:
		hands.pop_front()
	if due():
		request()

func bored() -> bool:
	return hands.size()>=LOOK and hands.count(true)>=BORED

func due() -> bool:
	if not m.fears.campaign_entry("MARCO","offer") or active or waiting or m.tut>=0 or m.fears.active != null or m.flashes.calm:
		return false
	if m.hz.answers.has("marco") or m.round_n in [9,10,11]:
		return false
	if m.clock.marco:
		return hands.size()>=2 and m.clock.encounter(m.hz.answers,m.hz.meta.has("admitted"),"marco")
	return bored() or (m.played_runs()>=RUN and m.round_n>=ROUND)

func request() -> void:
	waiting = true
	var file: String = m.save_path
	var token:int=m.meta.run_token
	m.when_quiet(func():
		if token!=m.meta.run_token or not waiting or m.save_path!=file:return
		waiting=false
		if not m.menus.blocking_menu() and due():begin())


# ---------- The scene ----------

func begin() -> void:
	if active:
		return
	active = true
	step = -1
	wait = .4
	pushing = -1
	hands.clear()
	_clear()
	hand.hide()
	show()

func stop() -> void:
	active = false
	waiting = false
	hands.clear()
	hide()

func _clear() -> void:
	for c in row.get_children():
		row.remove_child(c)
		c.queue_free()

func _process(dt: float) -> void:
	since += dt
	# Pausing holds the scene where it is.
	if not active or m.menus.blocking_menu():
		return
	if pushing>=0:
		_push(dt)
		return
	if wait<0:
		return
	wait -= dt
	if wait>=0:
		return
	step += 1
	if step<LINES.size():
		m.say(LINES[step][0],"happy")
		wait = LINES[step][1]
	elif step==LINES.size():
		for text in ["YES","NO"]:
			var b: Button = m._mk_btn(text,choose.bind(text))
			b.custom_minimum_size = Vector2(64,34)
			row.add_child(b)
	else:
		_go()

func choose(text: String) -> void:
	if pushing>=0 or row.get_child_count()<2:
		return
	if text=="NO":
		start_at = row.get_child(1).global_position-global_position+Vector2(24,16)
		end_at = row.get_child(0).global_position-global_position+Vector2(24,16)
		hand.position = start_at
		hand.show()
		pushing = 0
		for b in row.get_children():
			b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	else:
		_yes()

func _push(dt: float) -> void:
	pushing += dt
	# It fights for a moment, then slides across.
	var u := smoothstep(.55,1.5,pushing)
	hand.position = start_at.lerp(end_at,u)+Vector2(sin(pushing*46)*1.5*(1-u),0)
	if pushing>1.5:
		row.get_child(0).modulate = Color(.8,.8,.8)
	if pushing>1.85:
		pushing = -1
		_yes()

func _yes() -> void:
	m.sfx.play("pop")
	_clear()
	hand.hide()
	m.say("Wonderful!","happy")
	wait = 1.8

func _go() -> void:
	stop()
	m._save()   # the checkpoint: the dice game continues from here, whatever happens
	m.menus.ask_mic(func(): m.fears.open_room("MARCO"))
