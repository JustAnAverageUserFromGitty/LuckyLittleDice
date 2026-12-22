extends Node
## THE ARC DIRECTOR (horror-notes: THE ARC, Part 2m). The eleven stages a player walks through:
##  1 omg so cute  2 I love them  3 is that a bug?  4 huh... again?  5 ok, it's not a bug
##  6 what is going on?  7 is this my fault?  8 I feel uncomfortable  9 I can't stop
##  10 I am scared, help  11 (after closing) did that really happen?
## This script owns the pieces that only exist for one stage: the friends' little moments and the
## group photo (2), software-looking bugs (3), the same bug again, on your favourite (4), the
## admission (5), causes in the Ledger and thanks for the harm (7-8), Pip rehearsing, breath
## too close, answers already chosen, wrong cheerful sounds, and the false normal on launch (11).
## Everything uses only the game's own data.

const L := preload("res://scripts/lore.gd")
const A := preload("res://scripts/art.gd")

var m
var bug_t := 50.0
var again_n := 0
var admitting := false
var busy := false  # a scene of ours is playing (the photo, rehearsing, a thank-you)
var false_normal := 0.0  # seconds left of "nothing happened" after launch
var rehearsed := false  # once per run
var thanked := false
var idle := 0.0
var _discoveries:Array[String]=[]
var _delay:=0.
var _settled:=0.
var _last_mouse := Vector2.ZERO
var checker_tex: ImageTexture
var flash_rect: ColorRect
var layer: CanvasLayer


func build(main) -> void:
	m = main
	var im := Image.create(24, 24, false, Image.FORMAT_RGBA8)
	for y in 24:
		for x in 24:
			im.set_pixel(x, y, Color("ff00ff") if ((x / 6) + (y / 6)) % 2 == 0 else Color.BLACK)
	checker_tex = ImageTexture.create_from_image(im)  # the "missing texture" look every gamer knows
	layer = CanvasLayer.new()
	layer.layer = 92
	add_child(layer)
	flash_rect = ColorRect.new()
	flash_rect.color = Color.WHITE
	flash_rect.size = Vector2(640, 360)
	flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flash_rect.modulate.a = 0.0
	layer.add_child(flash_rect)


func stage() -> int:
	return m.arc_stage()


# ---------- run start ----------

func on_new_run() -> void:
	rehearsed = false
	thanked = false
	bug_t = randf_range(30.0, 60.0)
	var st := stage()
	# Keep these local to the current run. No old callbacks waiting across file changes.
	_discoveries.clear()
	_settled=0.
	_delay=5.
	# 2: the group photo. Everyone squishes in. It goes on the table.
	if not m.clock.enabled and st >= 2 and not m.hz.answers.get("group_photo", false):
		_discoveries.append("photo")
	# 5: if the admission hasn't happened by the time the bugs should be over, it happens now.
	# (Also: never stall on the bugs. A couple of runs of them is enough, however short the runs.)
	if not m.clock.enabled and (L.phase_of(m.srun()) >= 3 or m.srun() >= 11) and not m.hz.meta.has("admitted"):
		if _discoveries.is_empty():_delay=4.
		_discoveries.append("admit")
	# 6+: tapes unlock as the stages arrive.
	m.tapes.unlock_for_stage(st)
	# 7-8: thanks for the harm, sometimes, a little into the run.
	if st >= 7 and not m.flashes.good_day and randf() < 0.35:
		_later(9.0, func(): m.when_quiet(thank))


## Called with what this run's erosion took. 3-7: once, a cheerful jingle that sounds like an audio
## bug. 8+: every time someone fades, the happy sound plays. On purpose now.
func on_erode(lost: Array) -> void:
	if lost.is_empty():
		return
	var st := stage()
	if st >= 8:
		_later(2.2, func(): m.sfx.play("jackpot", -9.0))
	elif st >= 3 and not m.hz.meta.has("wrong_jingle"):
		m.hz.meta.append("wrong_jingle")
		_later(2.2, func(): m.sfx.play("jackpot", -12.0))


func on_game_over() -> void:
	var st := stage()
	if st >= 8:
		_later(0.9, func(): m.sfx.play("win", -11.0))  # a little cheer, under the loss
	elif st >= 3 and not m.hz.meta.has("wrong_cheer"):
		m.hz.meta.append("wrong_cheer")
		_later(0.9, func(): m.sfx.play("win", -14.0))


# ---------- 2: I love them ----------

var spoke_now := false

func on_scored(r: Dictionary, total: int, can_talk := true) -> void:
	spoke_now = false
	if total == 109:
		m.june_version.open()  # 1/09. Someone will find it.
		return
	if not can_talk or stage() != 2:
		return
	var sixes := 0
	for i in r["idx"]:
		if int(m.dice[i][m.cur[i]]["v"]) == 6:
			sixes += 1
	if sixes >= 2:
		_love(1, "Tilly", "SIXES! You're the best! The BEST!", "Tilly says you're her favourite. Don't tell the others! Hehe.")
	elif m.score >= m.target:
		_love(2, "Mags", "I'm writing down your best round. Round %d! I'm keeping it." % m.round_n, "Mags keeps everything. She has a notebook!")


func on_hold(i: int) -> void:
	if stage() != 2:
		return
	if i == 0:
		_love(0, "Bo", "...zzz...", "Shh! Bo fell asleep on your die. He trusts you. Hehe.")
	elif i == 4:
		_love(4, "Nib", "...thanks for keeping me.", "Nib talked! Nib never talks! ...She likes you.")
	elif i == 3 and not m.hz.meta.has("love_3") and randf() < 0.5:
		m.coins += 1
		m.refresh()
		_love(3, "Biscuit", "woof! woof!", "Biscuit found a coin for you! Good boy!")


func _love(i: int, who: String, said: String, pip: String) -> void:
	var key := "love_%d" % i
	if m.hz.meta.has(key) or m.scene():
		return  # (not over a scene: it'll happen another time)
	m.hz.meta.append(key)
	spoke_now = true
	m._hop(i)
	m.say(pip, "happy", "%s: \"%s\"" % [who, said])
	m._save()


func group_photo() -> void:
	if m.hz.answers.get("group_photo", false) or m.phase != "play":
		return
	busy = true
	m.say("Everyone squish in! You too! Say cheese!", "happy")
	await get_tree().create_timer(2.0).timeout
	m.sfx.play("shutter", -2.0)
	flash_rect.modulate.a = 0.85
	create_tween().tween_property(flash_rect, "modulate:a", 0.0, 0.6)
	for i in 5:
		m._hop(i)
	# The picture comes out. Big, for a moment, while it develops: look at it. (Something in it is off.)
	var pic := TextureRect.new()
	pic.texture = m.props.group_tex()
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_SCALE
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pic.size = Vector2(120, 140)
	pic.pivot_offset = pic.size * 0.5
	pic.position = Vector2(160, 110)
	pic.rotation = -0.05
	pic.modulate = Color(3.0, 3.0, 3.0, 0.0)  # white, still developing
	m.stage.add_child(pic)
	var tw := create_tween()
	tw.tween_property(pic, "modulate", Color(3.0, 3.0, 3.0, 1.0), 0.3)
	tw.tween_property(pic, "modulate", Color.WHITE, 2.2)
	await tw.finished
	m.say("Hehe! Look at us! I'll keep this one forever.", "happy")
	await get_tree().create_timer(3.5).timeout
	# Onto the table.
	var home: Control = m.props.nodes["group"]
	var tw2 := create_tween().set_parallel()
	tw2.tween_property(pic, "position", home.position - (pic.size - home.size) * 0.5, 0.7).set_trans(Tween.TRANS_QUAD)
	tw2.tween_property(pic, "scale", home.size / pic.size, 0.7).set_trans(Tween.TRANS_QUAD)
	tw2.tween_property(pic, "rotation", home.rotation, 0.7)
	await tw2.finished
	m.sfx.play("hop", -14.0)
	pic.queue_free()
	m.hz.answers["group_photo"] = true
	m.props.apply()
	m.say("There. It's on the table. Now we're always together.", "happy")
	m._save()
	busy = false


# ---------- 3-5: is that a bug? / again? / not a bug ----------

func _discovery_tick(delta:float) -> void:
	if _discoveries.is_empty():return
	if m.clock.enabled or m.menus.title.visible:
		_discoveries.clear()
		return
	if m.phase!="play" or m.tut>=0 or m.scene() or m.menus.blocking_menu() or m.flashes.calm or get_tree().paused:
		_settled=0.
		return
	_delay-=delta
	if _delay>0:return
	if m.busy or m.anim_lock:
		_settled=0.
		return
	_settled+=delta
	# Preserve the normal pause. After repeated rolls, use the next empty hand.
	if _settled<1. and (_delay> -7. or m.cur[0]>=0):return
	if m.round_n==10 and m.meta._hall_due():return
	var next:String=_discoveries.pop_front()
	_settled=0.
	_delay=5.
	if next=="photo":group_photo()
	else:admit()

func _process(delta: float) -> void:
	if not m or not m.hz:
		return
	_discovery_tick(delta)
	var mouse: Vector2 = m.get_viewport().get_mouse_position()
	idle = 0.0 if mouse.distance_to(_last_mouse) > 0.5 else idle + delta
	_last_mouse = mouse
	if false_normal > 0.0:
		false_normal -= delta
		if false_normal <= 0.0:
			m._rebuild_faces()  # ...and it was all still there.
			m.queue_redraw()
	var playing: bool = m.phase == "play" and not m.busy and not m.menus.blocking() and not m.menus.title.visible \
		and not m.meta.blocking() and m.cur[0] >= 0
	if not playing:
		return
	var st := stage()
	if m.campaign.live() and not m.flashes.can_beat():return
	if st >= 6 and not rehearsed and idle > 12.0 and not m.scene():
		rehearse()
	if st < 3 or st > 5 or m.flashes.calm or admitting or m.scene():
		return
	bug_t -= delta
	if bug_t > 0.0:
		return
	if st == 3:
		bug_t = randf_range(45.0, 90.0)
		_bug([ "checker", "offset", "behind", "clip"].pick_random())
	else:
		bug_t = randf_range(35.0, 60.0)
		if not m.clock.enabled and again_n >= 2 and m.hz.answers.get("group_photo",false) and not m.hz.meta.has("admitted"):
			admit()
		else:
			again()


func fav() -> int:
	var f := 0
	for i in 5:
		if m.hz.use[i] + (3 if m.held[i] else 0) > m.hz.use[f] + (3 if m.held[f] else 0):
			f = i
	return f


## One software-looking bug. Nothing spooky about it. You'd half want to report it.
func _bug(kind: String, at := -1) -> void:
	m.flashes.seen("bug_" + kind)
	match kind:
		"checker":
			_checker(at if at >= 0 else randi() % 5, 0.13)
		"offset":
			var i := randi() % 5
			m.name_lbls[i].position.x += 1.0
			_later(7.0, func(): m.name_lbls[i].position.x -= 1.0)
		"behind":
			m.pip_rect.z_index = -5
			m.pip_rect.z_as_relative = false
			_later(0.45, func(): m.pip_rect.z_index = 0; m.pip_rect.z_as_relative = true)
		"clip":
			m.sfx.music.volume_db = -80.0
			_later(0.22, func(): m.sfx.apply_volume())


func _checker(i: int, dur: float) -> TextureRect:
	var c := TextureRect.new()
	c.texture = checker_tex
	c.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	c.stretch_mode = TextureRect.STRETCH_SCALE
	c.size = m.die_rects[i].size
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.die_rects[i].add_child(c)
	if dur > 0.0:
		_later(dur, c.queue_free)
	return c


## 4: the same bug again, slightly different. Always on the die of the friend you lean on most.
func again() -> void:
	again_n += 1
	var f := fav()
	_checker(f, 0.25)
	_later(0.45, func(): _checker(f, 0.25))
	m.flashes.seen("bug_again")


## 5: the game admits it knows. Once per file.
func admit() -> void:
	if m.hz.meta.has("admitted") or admitting:
		return
	admitting = true
	var f := fav()
	var c := _checker(f, 0.0)
	await get_tree().create_timer(0.9).timeout
	# Pip's eyes slide to it. Then back to you.
	if m.hz.level() == 0 and not m.pip_changed():
		m.pip_rect.texture = A.pip("normal", Vector2i(1, 1))
	await get_tree().create_timer(1.3).timeout
	m.pip_rect.texture = m.pip_tex["normal"]
	m.say("...you saw that?", "normal")
	await get_tree().create_timer(2.6).timeout
	if is_instance_valid(c):
		c.queue_free()
	m.say("Hehe! Don't look at that one.", "happy")
	m.hz.meta.append("admitted")
	if m.clock.enabled:
		m.spiral.on_new_run()
		m.tapes.unlock_for_stage(m.arc_stage())
		m._rebuild_faces()
	admitting = false
	m.flashes.story_beat(60.0, 20.0)
	m._save()


# ---------- 6+: Pip rehearses ----------

const REHEARSE := ["you'll stay. you'll stay. you have to", "i counted your re-rolls. %d. i count everything",
	"don't look at the door", "she used to sit right there", "please don't go please don't go please"]
const COVER := ["Hi! Roll when you're ready! Hehe!", "Ooh, I like this hand!", "Everyone's having fun! Right?", "Take your time! I'm not going anywhere!"]


## Typed... then deleted, letter by letter... then something cheerful instead.
func rehearse() -> void:
	rehearsed = true
	var rr := 0
	for i in 5:
		rr += int(m.rr[i])
	var line: String = REHEARSE.pick_random()
	if line.contains("%d"):
		line = line % maxi(rr, int(m.hz.use[fav()]))
	m.flashes.seen("rehearse")
	m.flashes.incidental(5.)
	busy = true
	m.say(line, "normal")
	var lbl: Label = m.bubble_lbl
	await get_tree().create_timer(line.length() / maxf(1.0, m.text_speed) + 1.1).timeout
	if lbl.text != line:
		busy = false
		return
	lbl.visible_characters = -1
	var t := line
	while t.length() > 0:
		t = t.substr(0, t.length() - 1)
		lbl.text = t
		await get_tree().create_timer(0.035).timeout
		if m.phase != "play" or lbl.text != t:
			busy = false
			return  # (someone else is talking now: don't scribble over them)
	await get_tree().create_timer(0.5).timeout
	busy = false
	if lbl.text == "":
		m.say(COVER.pick_random(), "happy")


# ---------- 7-8: is this my fault? / uncomfortable ----------

func thank() -> void:
	if thanked or m.phase != "play" or m.scene():
		return
	thanked = true
	var f := 0
	for i in 5:
		if m.hz.use[i] > m.hz.use[f]:
			f = i
	var n: String = m.FRIENDS[f]["n"]
	var uses := int(m.hz.use[f])
	var line: String
	if stage() == 7:
		line = ["You leaned on %s %d times. ...They don't mind! They like being useful." % [n, uses],
			"%s gets tired faster than the others. Isn't that funny? I wonder why." % n].pick_random()
	else:
		var opts := ["Thank you for re-rolling %s so much. %s doesn't mind. %s doesn't anything anymore." % [n, n, n],
			"Thank you for coming back. Every time you come back, someone stays a little less."]
		if m.hz.sixes_kept > 10:
			opts.append("Thank you for keeping all those sixes. %d of them. Tilly smiles the whole time now. She can't stop." % m.hz.sixes_kept)
		line = opts.pick_random()
	m.flashes.seen("thanks")
	m.say(line, "happy")


## 8+: Pip's voice, sometimes, is a breath right against the microphone.
func blip_name() -> String:
	if m.hz.dist >= 3.0:
		return "breath"
	if m.hz and stage() >= 8 and randf() < 0.18:
		return "mouth" if randf() < 0.5 else "breath"
	return "blip"


## 8+: the answer is already chosen. "Yes" has focus; "No" shrinks away from your hand.
func shape_answers(buttons: Array) -> void:
	if buttons.size() < 2 or stage() < 8:
		return
	(buttons[0] as Button).grab_focus.call_deferred()
	var no: Button = buttons[-1]
	no.pivot_offset = no.size / 2.0
	no.mouse_entered.connect(func():
		no.pivot_offset = no.size / 2.0
		var tw := no.create_tween()
		tw.tween_property(no, "scale", Vector2(0.86, 0.86), 0.25)
		tw.parallel().tween_property(no, "modulate:a", 0.7, 0.25))
	no.mouse_exited.connect(func():
		var tw := no.create_tween()
		tw.tween_property(no, "scale", Vector2(0.94, 0.94), 0.6))


# ---------- 11: did that really happen? ----------

## Keep the selected file's appearance during the welcome-back speech.
func on_open_file() -> void:
	false_normal = 0.0
	m._rebuild_faces()
	m.queue_redraw()


func _later(t: float, f: Callable) -> void:
	get_tree().create_timer(t).timeout.connect(f)
