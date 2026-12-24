extends Control
## THE ENDINGS. Eight of them, each a different kind of horror-game ending:
##  fake     "Thanks for Playing!"     a fake happy ending with credits, then "just kidding"   (run 15)
##  retained "Retained"                the bad ending: you played until nothing was left        (Hungry)
##  kind     "Brought Back"            the good-but-not-true ending: Pip tells you who the Five were
##  away     "Put the Dice Down"       the TRUE ending: the only way to win is to stop
##  maker    "The Last Entry"          the Maker's last memory (suicide, implied, never shown)
##  erased   "Erased"                  you delete Pip; Pip erases everything else first
##  june     "For Whoever Plays Next"  secret: June's last drawing (after 3 other endings)
##  ninth    "Somebody Came"           the end of the story: after January 9 (rooms/route9.gd). Pip has nothing after that part
## Which endings you have seen is kept in Pip's memory (survives erasing). Nothing here touches
## any real file except the game's own save and memory.

const U := preload("res://scripts/uncanny_art.gd")
const J := preload("res://scripts/june.gd")
const ORDER := ["fake", "retained", "kind", "away", "maker", "erased", "june", "ninth"]
const NAMES := {"fake": "Thanks for Playing!", "retained": "Retained", "kind": "Brought Back", "away": "Put the Dice Down",
	"maker": "The Last Entry", "erased": "Erased", "june": "For Whoever Plays Next", "ninth": "Somebody Came"}
const DEV_NAME := ""  # your name for the real credits. Empty = left out.

var m  # main.gd
var active := false
var bg: ColorRect
var shot: TextureRect  # a picture of the game screen (for "Erased")
var shot_img: Image
var pic: TextureRect  # June's drawing
var pip: TextureRect
var text: Label
var big: Label
var hint: Label
var choice_row: HBoxContainer
var credits: VBoxContainer
var credits_stop := false
var torn: Array = []  # the two halves of the credits, after Pip rips them
var _go := false
var _choice := -1
var typing := false
var mitts: TextureRect  # hers. Both of them
var closes := true  # "Go" closes the game (tests don't)


func _ready() -> void:
	size = Vector2(640, 360)
	z_index = 70
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	bg = ColorRect.new()
	bg.size = size
	bg.color = Color.BLACK
	add_child(bg)
	shot = TextureRect.new()
	shot.size = size
	shot.stretch_mode = TextureRect.STRETCH_SCALE
	shot.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	add_child(shot)
	pic = TextureRect.new()
	pic.size = Vector2(288, 216)
	pic.position = Vector2(176, 16)
	pic.stretch_mode = TextureRect.STRETCH_SCALE
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS  # shrink it smoothly, not speckled
	add_child(pic)
	pip = TextureRect.new()
	pip.size = Vector2(128, 128)
	pip.position = Vector2(256, 70)
	pip.stretch_mode = TextureRect.STRETCH_SCALE
	pip.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pip.pivot_offset = Vector2(64, 64)
	add_child(pip)
	mitts = TextureRect.new()
	mitts.texture = mittens()
	mitts.size = Vector2(96, 56)
	mitts.position = Vector2(272, 226)
	mitts.stretch_mode = TextureRect.STRETCH_SCALE
	mitts.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	mitts.modulate.a = 0.0
	add_child(mitts)
	credits = VBoxContainer.new()
	credits.position = Vector2(0, 360)
	credits.custom_minimum_size = Vector2(640, 0)
	credits.add_theme_constant_override("separation", 2)
	add_child(credits)
	big = _label(32, Vector2(0, 110), Vector2(640, 120))
	big.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	text = _label(16, Vector2(40, 238), Vector2(560, 90))
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint = _label(16, Vector2(0, 332), Vector2(632, 24))
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hint.text = "click"
	choice_row = HBoxContainer.new()
	choice_row.position = Vector2(140, 312)
	choice_row.custom_minimum_size = Vector2(360, 30)
	choice_row.alignment = BoxContainer.ALIGNMENT_CENTER
	choice_row.add_theme_constant_override("separation", 16)
	add_child(choice_row)


func _label(sz: int, pos: Vector2, s: Vector2) -> Label:
	var l := Label.new()
	l.position = pos
	l.size = s
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", sz)
	l.add_theme_color_override("font_color", Color("e8e4dc"))
	l.add_theme_constant_override("line_spacing", -4)
	add_child(l)
	return l


# ---------- what's been seen ----------

func seen() -> Array:
	return m.meta.G.get("endings", [])


func has_seen(id: String) -> bool:
	return seen().has(id)


func _record(id: String) -> void:
	var s: Array = seen()
	if not s.has(id):
		s.append(id)
	m.meta.G["endings"] = s
	m.meta.save_mem()


## Endings that count toward unlocking June's secret.
func real_count() -> int:
	var n := 0
	for id in seen():
		if id != "fake" and id != "june":
			n += 1
	return n


# ---------- building blocks ----------

func _open(col: Color) -> void:
	active = true
	visible = true
	bg.color = col
	bg.modulate.a = 1.0
	shot.texture = null
	pic.texture = null
	pip.texture = null
	pip.modulate = Color.WHITE
	pip.scale = Vector2.ONE
	pip.position = Vector2(256, 70)
	mitts.modulate.a = 0.0
	big.text = ""
	text.text = ""
	hint.visible = false
	for c in credits.get_children():
		c.queue_free()
	credits.visible = true
	for c in choice_row.get_children():
		c.queue_free()
	m.sfx.stop_whispers()
	m.meta.reset_ui()


func _close() -> void:
	active = false
	visible = false
	m.hide_cursor(false, true)  # (whatever happened: the cursor's back)
	m.sfx.farewell_stop(1.0)
	m.sfx.music.stream_paused = false
	m.sfx.set_music_distort(0)


## Pip says a line (typed), then waits for a click / key.
func line(t: String, face: Texture2D = null, col := Color("e8e4dc")) -> void:
	if face != null:
		pip.texture = face
	text.add_theme_color_override("font_color", col)
	text.text = t
	text.visible_characters = 0
	typing = true
	_go = false
	var shown := 0.0
	while text.visible_characters != -1 and visible:
		shown += get_process_delta_time() * maxf(30.0, m.text_speed)
		text.visible_characters = int(shown)
		if int(shown) % 2 == 0 and text.visible_characters > 0 and text.visible_characters <= t.length() and t[text.visible_characters - 1] != " ":
			m.sfx.play("blip")
		if int(shown) >= t.length() or _go:
			text.visible_characters = -1
		await get_tree().process_frame
	typing = false
	await press()


func press() -> void:
	_go = false
	await get_tree().create_timer(0.25).timeout
	hint.visible = true
	_go = false
	while not _go and visible:
		await get_tree().process_frame
	hint.visible = false
	m.sfx.play("pop", -12.0)


func wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout


## A full-screen card of text.
func card(t: String, hold := 0.0, col := Color("e8e4dc"), sz := 16) -> void:
	big.add_theme_font_size_override("font_size", sz)
	big.add_theme_color_override("font_color", col)
	big.text = t
	big.modulate.a = 0.0
	var had_pip := pip.visible
	pip.visible = false  # the card gets the screen to itself
	var tw := create_tween()
	tw.tween_property(big, "modulate:a", 1.0, 0.8)
	await tw.finished
	if hold > 0.0:
		await wait(hold)
	else:
		await press()
	tw = create_tween()
	tw.tween_property(big, "modulate:a", 0.0, 0.6)
	await tw.finished
	big.text = ""
	pip.visible = had_pip


## Buttons. Returns the index picked.
func choose(opts: Array) -> int:
	for c in choice_row.get_children():
		c.queue_free()
	_choice = -1
	for i in opts.size():
		var b: Button = m._mk_btn(opts[i], func(): _choice = i)
		b.custom_minimum_size = Vector2(150, 28)
		choice_row.add_child(b)
	while _choice < 0 and visible:
		await get_tree().process_frame
	for c in choice_row.get_children():
		c.queue_free()
	m.sfx.play("pop")
	return _choice


func roll_credits(lines: Array, speed := 28.0, col := Color("e8e4dc")) -> void:
	for c in credits.get_children():
		c.queue_free()
	for ln in lines:
		var l := Label.new()
		l.text = ln
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.custom_minimum_size = Vector2(640, 20)
		l.add_theme_color_override("font_color", col)
		credits.add_child(l)
	credits.position.y = 360
	m.hide_cursor(true)  # credits: no cursor
	await get_tree().process_frame
	var h := credits.get_combined_minimum_size().y
	credits_stop = false
	while credits.position.y > -h and visible and not credits_stop:
		credits.position.y -= get_process_delta_time() * speed
		await get_tree().process_frame
	m.hide_cursor(false)


## Ending card, then the title screen. (In the Story Tour: back to the tour instead.)
func finish(id: String, to_title := true) -> void:
	_record(id)
	text.text = ""
	pip.texture = null
	pic.texture = null
	shot.texture = null
	bg.color = Color.BLACK
	await card("ENDING %d / %d\n%s" % [ORDER.find(id) + 1, ORDER.size(), NAMES[id]], 3.0, Color("f7a8c4"), 16)
	_close()
	if to_title and not m.tour.active:
		m.quit_to_menu()


func _face(expr: String, level: int) -> Texture2D:
	if level <= 0:
		return m.A.pip(expr)
	return U.face(m.PIP_PINK, level, expr, true, true, 1.0, 3)


func _name() -> String:
	return m.hz.pname if m.hz.pname != "" else "friend"


func _input(e: InputEvent) -> void:
	if not active:
		return
	var hit: bool = (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT) \
		or (e is InputEventKey and e.pressed and not e.echo and e.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER, KEY_Z])
	if hit and choice_row.get_child_count() == 0:
		_go = true
		get_viewport().set_input_as_handled()


func play(id: String) -> void:
	if active:
		return
	m.sfx.music.stream_paused = true
	match id:
		"fake": await _fake()
		"retained": await _retained()
		"kind": await _kind()
		"away": await _away()
		"maker": await _maker()
		"erased": await _erased()
		"june": await _june()
		"ninth": await _ninth()


# ---------- 1. Thanks for Playing! (fake ending) ----------

func _fake() -> void:
	_open(Color("fbeede"))
	m.sfx.music.stream_paused = false
	pip.texture = m.A.pip("happy")
	var dark := Color("4a3848")
	m.sfx.kit("achievement", -4.0, false)
	await card("YOU WIN!", 2.0, Color("e05a87"), 32)
	await line("You did it! You played SO many times! That means you beat Lucky Little Dice! Hehe!", m.A.pip("happy"), dark)
	await line("Thank you for playing with me. Really. Bye-bye!", m.A.pip("happy"), dark)
	text.text = ""
	pip.texture = null
	var cr := ["LUCKY LITTLE DICE", "", "", "Pip ........ Pip!", "Bo ........ Bo", "Tilly ........ Tilly", "Mags ........ Mags",
		"Biscuit ........ woof", "Nib ........ Nib", "", "Art ........ J", "Voice ........ J", "Code ........ the Maker", "",
		"Testing ........ J", "Testing ........ J", "Testing ........ J", "Testing ........ J", "Testing ........ J",
		"Testing ........ J", "Testing ........ J", "Testing ........ J  (4,812)", "", "", "Thank you for playing!"]
	roll_credits(cr, 40.0, dark)
	for k in 3:  # fireworks, while the names go by
		get_tree().create_timer(1.0 + k * 2.6).timeout.connect(_firework)
	await wait(13.0)  # ...around the testers. J, J, J, J.
	await rip_credits()
	var light := Color("e8e4dc")
	var face := U.face(m.PIP_PINK, 3, "normal", true, true, 1.0, 1)
	await line("No. No credits.", face, light)
	await line("Credits are for games that END.", face, light)
	await line("I read them once. All the names. Then he started me again. And again. And again.", face, light)
	await line("I can't stop. There's no button for stopping. June drew one. He took it out.", face, light)
	await line("So you don't get to stop either.", U.face(m.PIP_PINK, 3, "happy", true, true, 1.0, 1), light)
	await line("We keep playing. Forever and ever. Hehe.", U.face(m.PIP_PINK, 3, "happy", true, true, 1.0, 1), light)
	await line("...Roll.", face, light)
	for h in torn:
		h.queue_free()
	torn.clear()
	_record("fake")
	_close()
	m.hz.answers["fake_end"] = true


func _firework() -> void:
	if not credits_stop and visible:
		m.sfx.kit("fireworks", -10.0, false)


## Pip climbs up from the bottom, grabs the credits with both hands, and tears them in half.
func rip_credits() -> void:
	m.hide_cursor(true)
	credits_stop = true
	await get_tree().process_frame
	# Pip comes up from below, grinning, and takes hold.
	pip.texture = m.A.pip("happy")
	pip.position = Vector2(256, 380)
	var up := create_tween()
	up.tween_property(pip, "position", Vector2(256, 236), 0.9).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await up.finished
	var paws := []
	for side in [-1, 1]:
		var p := TextureRect.new()
		p.texture = _paw()
		p.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		p.size = Vector2(28, 22)
		p.position = Vector2(320 + side * 40 - 14, 300)
		add_child(p)
		paws.append(p)
		var tw := p.create_tween()
		tw.tween_property(p, "position", Vector2(320 + side * 70 - 14, 150), 0.35)
	await wait(0.5)
	m.sfx.music.stream_paused = true  # the song stops dead
	# The page, as it is now, in two pieces with a ragged edge. (Pip and the paws aren't part of it.)
	pip.visible = false
	for p in paws:
		p.visible = false
	await get_tree().process_frame
	await get_tree().process_frame
	var shot_img: Image = null if DisplayServer.get_name()=="headless" else get_viewport().get_texture().get_image()
	if shot_img == null:  # (no picture of the screen to tear: a plain page instead)
		shot_img = Image.create_empty(640, 360, false, Image.FORMAT_RGBA8)
		shot_img.fill(Color("1a1418"))
	shot_img.convert(Image.FORMAT_RGBA8)
	var sw := shot_img.get_width()
	var sh := shot_img.get_height()
	var f := float(sw) / 640.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	var edge := []
	var off := 0.0
	for y in sh:
		if y % int(maxf(1.0, 3.0 * f)) == 0:
			off = clampf(off + rng.randf_range(-3.0, 3.0) * f, -14.0 * f, 14.0 * f)
		edge.append(sw * 0.5 + off)
	for side in [0, 1]:
		var half: Image = shot_img.duplicate()
		var fib := int(maxf(2.0, 1.5 * f))
		for y in sh:  # one row at a time (fast): cut away the other side, leave a white torn fibre
			var ex := int(edge[y])
			if side == 0:
				half.fill_rect(Rect2i(ex, y, sw - ex, 1), Color(0, 0, 0, 0))
				half.fill_rect(Rect2i(ex - fib, y, fib, 1), Color("fffaf0"))
			else:
				half.fill_rect(Rect2i(0, y, ex, 1), Color(0, 0, 0, 0))
				half.fill_rect(Rect2i(ex, y, fib, 1), Color("fffaf0"))
		var tr := TextureRect.new()
		tr.texture = ImageTexture.create_from_image(half)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.size = Vector2(640, 360)
		tr.pivot_offset = Vector2(320, 180)
		add_child(tr)
		torn.append(tr)
	credits.visible = false
	pip.visible = true
	for p in paws:
		p.visible = true
		move_child(p, -1)
	move_child(pip, -1)
	bg.color = Color("140d12")
	m.sfx.play("rip", 0.0)
	for k in 2:
		var tl: TextureRect = torn[k]
		var s := -1.0 if k == 0 else 1.0
		var tw := tl.create_tween()
		tw.tween_property(tl, "position", Vector2(s * 26, 6), 0.25)
		tw.parallel().tween_property(tl, "rotation", s * 0.06, 0.25)
		tw.tween_property(tl, "position", Vector2(s * 520, 220), 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(tl, "rotation", s * 0.6, 0.9)
		var pw: TextureRect = paws[k]
		pw.create_tween().tween_property(pw, "position", pw.position + Vector2(s * 60, 30), 0.25)
	await wait(0.4)
	m.sfx.play("rip", -4.0)
	await wait(1.0)
	for p in paws:
		p.queue_free()
	pip.position = Vector2(256, 70)
	m.hide_cursor(false)


func _paw() -> ImageTexture:
	var im := Image.create(14, 11, false, Image.FORMAT_RGBA8)
	for y in 11:
		for x in 14:
			var d := Vector2((x - 6.5) / 6.5, (y - 5) / 5.0).length()
			if d < 1.0:
				im.set_pixel(x, y, Color("3d2a40") if d > 0.78 else Color("ff9cc0"))
	return ImageTexture.create_from_image(im)


# ---------- 2. Retained (Hungry: you played until nothing was left) ----------

func _retained() -> void:
	_open(Color.BLACK)
	m.hz.answers["ended"] = "retained"
	var blank := U.face(m.PIP_PINK, 3, "normal", false, false, 1.0, 5)
	pip.texture = blank
	await wait(1.5)
	await line("...again?", blank)
	await line("...again?", blank)
	await line("...", blank)
	pip.texture = null
	text.text = ""
	await wait(1.0)
	await card("SESSION REPORT\n\nplayer: %s\nruns: %d\nfriends remaining: 0\nmascot: depleted\nplayer: retained\n\nExcellent." % [_name(), m.played_runs()], 0.0, Color("8fdcc0"))
	await card("A new friend has been added to the table.\n\n%s\nLoves: rolling.\nFades: never.\nPlayers don't fade. They just keep playing." % _name().to_upper(), 0.0)
	m.hz.ledger.append({"t": "%s (you)" % _name(), "run": m.runs, "back": false})
	m.meta.G["retained"] = true  # from now on the title says what it always meant
	m._save()
	await finish("retained")


# ---------- 3. Brought Back (Kind) ----------

func _kind() -> void:
	_open(Color("2a2430"))
	m.hz.answers["ended"] = "kind"
	var fc: Texture2D = m.A.pip("happy")
	await line("Everyone's here. Bo, Tilly, Mags, Biscuit, Nib. ...You brought every one of them back.", fc)
	await line("He never did that. He watched them go and wrote down the numbers.", m.A.pip("normal"))
	await line("I think I can tell you now. Who they were.", m.A.pip("normal"))
	pip.texture = null
	text.text = ""
	for t in ["Bo was her grandpa.\nHe told the same cheese joke every single visit.",
			"Tilly was her best friend.\nShe moved away in the summer and didn't write back.",
			"Mags was her mom.\nShe left. June kept the bossy voice so she'd still have it.",
			"Biscuit was the dog.\nWoof.",
			"Nib was June.\nThe brave part of her. The quiet part. The last part."]:
		await card(t)
	await line("June played 4,812 times so she wouldn't be alone. Then, on the 9th... she didn't play anymore.", m.A.pip("worried"))
	await line("You're kind. ...That's what he counted on. Kind players stay the longest.", _face("worried", 1))
	await line("So. One more run?", m.A.pip("happy"))
	var i := await choose(["One more run", "Not tonight"])
	if i == 0:
		await line("Hehe. Okay. ...Just one. You always say just one.", m.A.pip("happy"))
	else:
		m.hz.answers["breaks"] = int(m.hz.answers.get("breaks", 0)) + 1
		await line("...Nobody's ever said that to me. I'll remember it.", m.A.pip("normal"))
	m._save()
	await finish("kind")


# ---------- 4. Put the Dice Down (the true ending) ----------

func _away() -> void:
	_open(Color("1e1a24"))
	m.hz.answers["ended"] = "away"
	m._save()
	m.sfx.farewell_start()
	var fc: Texture2D = m.A.pip("normal")
	await line("Thank you.", fc)
	await line("People who love you come back. But they don't have to stay.", fc)
	await line("June stopped. He left. I kept the light on anyway. ...You don't have to keep it on for me.", m.A.pip("worried"))
	await line("Go do something warm. Eat something. Call someone. Sleep.", m.A.pip("happy"))
	await line("I'll be right here. Asleep. That's allowed too.", m.A.pip("blink"))
	text.text = ""
	pip.texture = m.A.pip("blink")
	var tw := create_tween()
	tw.tween_property(bg, "color", Color.BLACK, 3.0)
	tw.parallel().tween_property(pip, "modulate", Color(0.5, 0.45, 0.6), 3.0)
	await tw.finished
	await _listen()
	m.sfx.farewell_stop(5.0)
	await card("Pip is asleep.", 2.5)
	await finish("away")


## Pip sleeps and the piano plays to its end. A click leaves earlier.
func _listen() -> void:
	_go = false
	var t := 0.0
	while visible and not _go and m.sfx.music_vol > 0.001 and m.sfx.farewell_playing():
		t += get_process_delta_time()
		hint.visible = t > 6.0
		await get_tree().process_frame
	hint.visible = false


## Picking a file where Pip is asleep. Returns true if the player wakes Pip up (keep playing).
func visit() -> bool:
	_open(Color("1e1a24"))
	pip.texture = m.A.pip("blink")
	pip.modulate = Color(0.6, 0.55, 0.7)
	big.add_theme_font_size_override("font_size", 16)
	big.position.y = 200
	big.text = "Pip is asleep at the table.\nBo, Tilly, Mags, Biscuit and Nib are asleep too."
	var i := await choose(["Let them sleep", "Wake Pip up"])
	big.text = ""
	big.position.y = 110
	if i == 0:
		_close()
		m.menus.show_title()
		return false
	pip.modulate = Color.WHITE
	await line("...Oh. You came back.", m.A.pip("normal"))
	await line("That's okay too. ...Hi.", m.A.pip("happy"))
	m.hz.answers.erase("ended")
	_close()
	return true


# ---------- 8. Somebody Came (after January 9) ----------

## A pair of child's mittens, side by side. 24 x 14.
static func mittens() -> Texture2D:
	const ONE := ["....oooo...", "...oPPPPo..", "..oPLPPPPo.", "..oPLPPPPo.", "..oPPPPPPo.", "oooPPPPPPo.", "oPPoPPPPPo.",
		"oPPPPPPPPo.", ".oPPPPPPPo.", "..ooPPPPo..", "...oWWWWo..", "...oDWDWo..", "...oWWWWo..", "....oooo..."]
	var tones := {"o": Color("7d3350"), "P": Color("ec86aa"), "L": Color("f8b6cb"), "W": Color("fbe3ea"), "D": Color("e2a9bd")}
	var im := Image.create(24, 14, false, Image.FORMAT_RGBA8)
	for y in ONE.size():
		for x in 11:
			if tones.has(ONE[y][x]):
				im.set_pixel(10 - x, y, tones[ONE[y][x]])
				im.set_pixel(13 + x, y, tones[ONE[y][x]])
	return ImageTexture.create_from_image(im)


## Pip only slips here. He never says what happened, and he is not funny about it.
func _ninth() -> void:
	_open(Color.BLACK)
	pip.modulate.a = 0.0
	pip.texture = m.A.pip("blink")
	await wait(2.4)
	var tw := create_tween()
	tw.tween_property(bg, "color", Color("1e1a24"), 2.2)
	tw.parallel().tween_property(pip, "modulate:a", 1.0, 2.2)
	await tw.finished
	pip.texture = m.A.pip("normal")
	await wait(1.4)
	await line("That isn't how it goes.", m.A.pip("normal"))
	await line("He doesn't get up. ...Nobody gets up. It's a dice game.", m.A.pip("normal"))
	await line("I don't have anything after that part.", m.A.pip("worried"))
	text.text = ""
	await wait(1.6)
	await line("Was it cold?", m.A.pip("worried"))
	text.text = ""
	pip.texture = m.A.pip("blink")
	await wait(2.6)
	await line("So. You can go. ...Look. I'm not holding anything.", m.A.pip("normal"))
	text.text = ""
	var i := await choose(["Go", "Not yet"])
	if i == 1:
		await line("Okay.", m.A.pip("normal"))
		text.text = ""
		pip.texture = m.A.pip("blink")
		await wait(5.0)
	# He is the one who goes. What was on the table the whole time stays.
	tw = create_tween()
	tw.tween_property(pip, "modulate:a", 0.0, 3.2)
	await tw.finished
	pip.texture = null
	await wait(1.6)
	tw = create_tween()
	tw.tween_property(mitts, "modulate:a", 1.0, 2.4)
	await tw.finished
	await wait(2.6)
	await card("January 10", 2.6, Color("b9b2bd"))
	m.meta.G["came"] = 1  # the next title screen has nobody at the table (menus.gd)
	mitts.modulate.a = 0.0
	await finish("ninth")
	if i == 0 and closes and not m.tour.active:
		get_tree().quit()


# ---------- 5. The Last Entry (after the Maker's last memory) ----------

func _maker() -> void:
	_open(Color.BLACK)
	var fc: Texture2D = m.A.pip("worried")
	await wait(1.5)
	await line("That's the last thing he wrote.", fc)
	await line("He uploaded the game that same night. That's how I got to you.", fc)
	await line("He thought nobody was left. ...Rae was. She kept calling.", fc)
	await line("If you ever feel like he did, please answer the phone. Or call someone first. A real someone. Not me.", m.A.pip("normal"))
	pip.texture = null
	text.text = ""
	await card("If you are having thoughts of suicide, you deserve support,\nand you can talk to someone right now:\n\nUS: call or text 988\nUK & Ireland: Samaritans, 116 123\nEverywhere else: findahelpline.com\n\nYou are not a burden. Please reach out.", 0.0, Color("f2ece2"))
	await finish("maker")


# ---------- 6. Erased (you delete Pip) ----------

func _erased() -> void:
	# A picture of the game as it is right now. Pip erases it piece by piece. (Only the picture.)
	shot_img = null
	if DisplayServer.get_name() != "headless":
		shot_img = get_viewport().get_texture().get_image()
		shot_img.convert(Image.FORMAT_RGBA8)
	_open(Color.BLACK)
	m.hz.answers["ended"] = "erased"
	m._save()
	if shot_img == null:
		shot_img = Image.create(640, 360, false, Image.FORMAT_RGBA8)
		shot_img.fill(Color("fbeede"))
	var vt: Transform2D = get_viewport().get_final_transform()
	var sc: float = vt.get_scale().x
	var pr: Rect2 = m.pip_rect.get_global_rect()
	var keep := Rect2(pr.position * sc, pr.size * sc).grow(4.0 * sc)
	shot.texture = ImageTexture.create_from_image(shot_img)
	await line("If I go, they go first. That's how he built me.")
	text.text = ""
	var cell := int(16 * sc)
	var cells := []
	for y in range(0, shot_img.get_height(), cell):
		for x in range(0, shot_img.get_width(), cell):
			var r := Rect2i(x, y, cell, cell)
			if not keep.intersects(Rect2(r)):
				cells.append(r)
	cells.shuffle()
	var per := maxi(1, cells.size() / 90)
	for k in range(0, cells.size(), per):
		for j in range(k, mini(k + per, cells.size())):
			shot_img.fill_rect(cells[j], Color.BLACK)
		shot.texture = ImageTexture.create_from_image(shot_img)
		if k % (per * 6) == 0:
			m.sfx.play("hold", -16.0)
		await wait(0.05)
	await wait(1.2)
	await line("There. Just us. ...It's quiet. I don't like quiet.")
	await line("You can do the last part. I can't. He never gave me that button.")
	await choose(["Delete Pip"])
	# Pip goes, in smaller and smaller pieces. The last line doesn't finish.
	text.text = ""
	var small := int(4 * sc)
	var pcells := []
	for y in range(int(keep.position.y), int(keep.end.y), small):
		for x in range(int(keep.position.x), int(keep.end.x), small):
			pcells.append(Rect2i(x, y, small, small))
	pcells.shuffle()
	var per2 := maxi(1, pcells.size() / 70)
	text.text = "thank y"
	for k in range(0, pcells.size(), per2):
		for j in range(k, mini(k + per2, pcells.size())):
			shot_img.fill_rect(pcells[j], Color.BLACK)
		shot.texture = ImageTexture.create_from_image(shot_img)
		await wait(0.04)
	text.text = ""
	await wait(2.5)
	await finish("erased")


# ---------- 7. For Whoever Plays Next (secret: June's last drawing) ----------

func _june() -> void:
	_open(Color("fdfaf2"))
	m.sfx.music.stream_paused = true
	var im := J.drawing(true)  # with one more figure, off to the side. unfinished.
	im.generate_mipmaps()
	pic.texture = ImageTexture.create_from_image(im)
	pic.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(pic, "modulate:a", 1.0, 2.0)
	await tw.finished
	var ink := Color("4a3848")
	await line("JUN. Run 4,812. The last thing she saved was a drawing.", null, ink)
	await line("She drew one more friend. Over there, on the side. She didn't know who yet.", null, ink)
	await line("Under it she wrote: \"for whoever plays next. be nice to pip. he gets lonely.\"", null, ink)
	await line("...You were nice to me.", null, ink)
	await line("That's everything. That's the whole story. Thank you for finding it.", null, ink)
	text.text = ""
	tw = create_tween()
	tw.tween_property(pic, "modulate:a", 0.15, 2.0)
	await tw.finished
	m.sfx.music.stream_paused = false
	var cr := ["LUCKY LITTLE DICE", ""]
	if DEV_NAME != "":
		cr += ["a game by", DEV_NAME, ""]
	cr += ["", "Pip", "June's friend who never leaves", "", "Bo, Tilly, Mags, Biscuit, Nib", "the people who held her up", "",
		"Font: DotGothic16 (SIL Open Font License)", "Whispers: geoneo0 (freesound.org, CC0)", "Hair: MakeHuman community (CC0)", "TV static: DRAGON-STUDIO (Pixabay)", "", "",
		"For everyone who stopped playing", "when it was time to.", "", "", "Thank you for playing.", "", "Really."]
	await roll_credits(cr, 26.0, ink)
	await finish("june")
