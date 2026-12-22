extends Node
## PIP FIXES YOUR DICE. After you've lost about 5 runs in a row (all ending early), a bad roll
## sets Pip off: Pip glitches, leaves the corner, lunges at your worst die and SMACKS it onto
## a better face. "Move." It helps you. That's the disturbing part.

const U := preload("res://scripts/uncanny_art.gd")
const STREAK := 5  # runs in a row that ended before round 5
const LINES := [
	"Move.",
	"That one was wrong. I fixed it.",
	"Don't look at me like that. You were losing again.",
	"I'm helping. This is what helping looks like.",
	"She lost too. Every night. I fixed hers too. She stopped saying thank you.",
]
const LATER := ["Move.", "Bad die.", "Again? ...Again.", "You can't lose. I won't let you leave like that.", "Stop rolling ones. I'm tired."]

var m  # main.gd
var active := false  # Pip is out of the corner (main skips the bob and blink)
var this_run := 0
var this_hand := false


## A run ended. Early losses build the streak. Getting far breaks it.
func run_ended(round_n: int) -> void:
	var a: Dictionary = m.hz.answers
	if round_n < 5:
		a["lose_streak"] = int(a.get("lose_streak", 0)) + 1
	elif round_n >= 6:
		a["lose_streak"] = 0


func new_run() -> void:
	this_run = 0
	this_hand = false


func new_hand() -> void:
	this_hand = false


## Called after every roll with the dice that were just rolled.
func help_chance() -> float:
	var losses := int(m.hz.answers.get("lose_streak", 0))
	return 0.0 if losses < STREAK else minf(0.95, 0.32 + 0.105 * (losses - STREAK))


func check(rolled: Array) -> void:
	if active or this_hand or this_run >= 2 or m.phase != "play" or m.meta.blocking() or m.tut == 0 or m.tut == 1:
		return
	if m.fears.any_hidden():
		return  # fixing a die would show what was in the dark
	if int(m.hz.answers.get("lose_streak", 0)) < STREAK:
		return
	var worst := -1
	var low := 0
	var total := 0
	for i in 5:
		var v := int(m.dice[i][m.cur[i]]["v"])
		total += v
		if rolled.has(i) and v <= 2:
			low += 1
			if worst < 0 or v < int(m.dice[worst][m.cur[worst]]["v"]):
				worst = i
	if worst < 0 or (low < 2 and total > 13) or randf() > help_chance():
		return
	smack(worst)


func smack(i: int) -> void:
	if active or m.scene() or not m.pip_home():
		return
	m.weird()
	active = true
	this_hand = true
	this_run += 1
	m.busy = true
	var pip: TextureRect = m.pip_rect
	var die: TextureRect = m.die_rects[i]
	var home := pip.global_position
	var n := int(m.hz.answers.get("smacks", 0))
	m.hz.answers["smacks"] = n + 1
	# 1. Pip glitches in the corner.
	m.sfx.play("glitch", -2.0)
	for k in 14:
		if m.pip_changed():
			pip.texture = m.pip_tex[["normal", "worried", "blank"].pick_random()]  # her face as it is now
		else:
			pip.texture = U.face(m.PIP_PINK, randi_range(2, 4), ["normal", "worried"].pick_random(), true, true, 1.0, randi() % 50)
		pip.global_position = home + Vector2(randf_range(-4, 4), randf_range(-3, 3))
		pip.modulate = [Color(1.4, 0.6, 0.6), Color(0.6, 1.3, 1.4), Color.WHITE].pick_random()
		await get_tree().create_timer(0.045).timeout
	pip.modulate = Color.WHITE
	var stare: Texture2D = m.pip_tex["blank"] if m.pip_changed() else U.face(m.PIP_PINK, 3, "normal", true, true, 1.0, 7)
	pip.texture = stare
	await get_tree().create_timer(0.35).timeout
	# 2. Lunge: up and over, landing on top of the die.
	var over := die.global_position + Vector2(die.size.x * 0.5 - pip.size.x * 0.5, -pip.size.y * 0.85)
	var tw := create_tween()
	tw.tween_property(pip, "global_position", over + Vector2(0, -28), 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await tw.finished
	await get_tree().create_timer(0.12).timeout
	# 3. SMACK.
	tw = create_tween()
	tw.tween_property(pip, "global_position", over + Vector2(0, 10), 0.06).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await tw.finished
	m.sfx.play("smack")
	m._shake()
	var best := _best_face(i)
	m.cur[i] = best
	die.pivot_offset = die.size * 0.5
	die.texture = m._die_tex(i, m.dice[i][best])
	die.modulate = Color(2.2, 2.2, 2.2)
	die.scale = Vector2(1.35, 0.6)
	die.rotation = randf_range(-0.4, 0.4)
	_flash_word(die)
	tw = create_tween().set_parallel(true)
	tw.tween_property(die, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(die, "modulate", Color.WHITE, 0.4)
	tw.tween_property(die, "rotation", 0.0, 0.3)
	tw.tween_property(pip, "global_position", over, 0.12)
	await get_tree().create_timer(0.7).timeout  # Pip stays there. On your die. Looking at you.
	# 4. Back to the corner, as if nothing happened.
	tw = create_tween()
	tw.tween_property(pip, "global_position", home, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	await tw.finished
	active = false
	m.busy = false
	m._distort(0.35)
	m.refresh()
	var line: String = LINES[n] if n < LINES.size() else LATER.pick_random()
	m.say(line, "normal")
	pip.texture = stare  # say() set the face. Keep the real one a moment longer.
	await get_tree().create_timer(1.4).timeout
	if not active:
		pip.texture = m.pip_tex[m.pip_expr]


func _best_face(i: int) -> int:
	var best := m.cur[i] as int
	for k in (m.dice[i] as Array).size():
		if int(m.dice[i][k]["v"]) > int(m.dice[i][best]["v"]):
			best = k
	return best


## "MOVE" stamped over the die for a moment, in red.
func _flash_word(die: Control) -> void:
	var l := Label.new()
	l.text = "MOVE"
	l.add_theme_font_size_override("font_size", 16)
	l.add_theme_color_override("font_color", Color("d81e2c"))
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 4)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.size = Vector2(80, 20)
	m.stage.add_child(l)
	l.global_position = die.global_position + Vector2(die.size.x * 0.5 - 40, die.size.y * 0.5 - 10)
	l.rotation = randf_range(-0.2, 0.2)
	var tw := create_tween()
	tw.tween_interval(0.5)
	tw.tween_property(l, "modulate:a", 0.0, 0.25)
	tw.tween_callback(l.queue_free)
