extends Node
## PIP TAKES YOUR HAND (horror-notes Part 2o). Stage 8, once ever.
## "Can I borrow your hand? Just for a second."
##
## Real mode (Settings > "Pip can leave the window" on): the game minimizes, a plain desktop window
## opens (receipt.txt, the game's OWN window), and your REAL cursor is dragged across your screen
## to sign away your favourite friend. It pulls against your hand. Let go (Esc), or wait it out,
## and it's signed anyway: nothing you do matters.
## Hard rules: the cursor is only MOVED, never clicked. Nothing outside the game is touched, read
## or typed in. Your REAL cursor is held 9 s at most: then Pip lets go of it and the contract
## goes on signing itself, in the game's own window, without you. Esc lets go at once. Closing the
## window ends it. Tests never use real mode.
##
## The document: a long, dense contract (the MASTER COMPANION TRANSFER AGREEMENT, form 4812-B,
## six pages). Nobody reads it. Pip drags your hand down through it: initials in the boxes, ticks
## in the checkboxes ("I understand that I am the product."), then your signature at the end,
## then SIGN. It scrolls as it goes.
## Inside mode (that setting off, or tests): the same scene in the game window, with a drawn cursor.

const CUR := preload("res://scripts/cursor.gd")
const MAX_T := 9.0  # real mode: how long your real cursor is held, at most
const MAX_T_INSIDE := 90.0
const TRAVEL := 400.0  # px/s Pip drags the cursor between boxes
const PEN := 770.0  # px/s while writing (fast, like a real signature)
const FIGHT := 0.35  # how much of your own movement gets through
const INK := Color("262626")
const FINE := Color("8a8a8a")
const HEAD := Color("6a2030")

var m  # main
var active := false
var real := false
var ghost := false  # Pip let go of your hand; it goes on signing by itself
var laid_out := false
var friend := 0
var doc: Window = null  # real mode: the desktop window
var layer: CanvasLayer = null  # inside mode
var paper: Control = null  # the view onto the document (clips it)
var sheet: Control = null  # the whole document, scrolled inside paper
var col: VBoxContainer = null
var marks: Array = []  # [kind, Control] in document order: "init", "check", "sig", "say:..."
var sig: Line2D
var stamp: Label
var note_lbl: Label
var hum_lbl: Label  # Pip, in the corner, pretending none of this is happening
var hum_t := 0.0
var hum_i := 0
var fight := 0.0  # how hard you've been pulling against it, lately
var hum_loud := false

## What Pip says while it signs with your hand. Never about the paper. Never looking at it.
const HUM := ["♪ la la la ♪", "Ooh, is it raining where you are?", "♪ hm hm hmm ♪",
	"Bo's asleep. Look at Bo. ...Don't look at the paper. Look at Bo.", "I like your hands. They're warm.",
	"♪ la la la la ♪", "What's your favourite colour? Mine's pink. Hehe.", "♪ hmm hmm ♪",
	"Did you eat today? You should eat.", "♪ la la ♪"]
const HUM_LOUD := ["♪ LA LA LA ♪", "♪ I can't hear you ♪", "LA LA LA LA LA", "♪ la la la la la la la ♪", "♪ hmmmmmmmm ♪"]
var sign_btn: Panel
var thumb: ColorRect
var fake_cur: TextureRect = null
var paw: Window = null
var paw_inside: TextureRect = null
var path: Array = []  # {p, pen (Line2D or null), wait, say}
var at := Vector2.ZERO  # document coordinates
var last_mouse := Vector2.ZERO
var scroll := 0.0
var doc_h := 600.0
var wait_t := 0.0
var t := 0.0
var let_go := false
var prev_mode := 0
var prev_mouse := 0
var sz := Vector2(480, 300)


## The trigger: stage 8+, once, on the second scored hand of a run (40%).
func maybe(hands_scored: int) -> void:
	if active or m.hz.meta.has("puppet") or m.arc_stage() < 8 or hands_scored != 2:
		return
	if m.phase != "play" or not m.flashes.big_ok() or randf() > 0.4:
		return
	start()


func pick_friend() -> int:
	var best := -1
	for i in 4:  # Nib isn't for sale (yet). Pip wants your favourite.
		if not m.hz.gone(i) and (best < 0 or int(m.hz.use[i]) > int(m.hz.use[best])):
			best = i
	return best


func start(force_inside := false) -> void:
	if active:
		return
	friend = pick_friend()
	if friend < 0:
		return
	active = true
	laid_out = false
	ghost = false
	m.hz.meta.append("puppet")
	m.flashes.big_mark()
	m.sfx.kit("reveal_riser", -6.0)
	m.say("Can I borrow your hand? Just for a second. There's a little form.", "happy")
	await get_tree().create_timer(2.4).timeout
	real = not force_inside and m.meta.outside != null and m.meta.outside.on() and not m.skip_menu
	if real:
		_open_real()
	else:
		_open_inside()
	_paper_sound()
	t = 0.0
	let_go = false
	# Let the document lay itself out, then plan the route through it.
	await get_tree().process_frame
	await get_tree().process_frame
	if paper == null:
		return
	_make_path()
	laid_out = true


func _paper_sound() -> void:
	var s = preload("res://scripts/ambience.gd").load_file("res://audio/kit/paper_open.wav")
	if s:
		var p := AudioStreamPlayer.new()
		p.stream = s
		p.volume_db = -4.0
		add_child(p)
		p.play()
		p.finished.connect(p.queue_free)


# ---------- the document ----------

func _fill() -> Dictionary:
	var who: String = m.hz.pname if m.hz.pname != "" else "you"
	var left := []
	for i in 5:
		if i != friend and not m.hz.gone(i):
			left.append(m.FRIENDS[i]["n"])
	var secs := int(float(m.hz.answers.get("play_s", 0.0)))
	return {"who": who, "WHO": who.to_upper(), "F": m.FRIENDS[friend]["n"], "runs": m.runs,
		"time": "%dh %02dm" % [secs / 3600, (secs / 60) % 60], "left": ", ".join(left) if left else "none",
		"fav": [6, 4, 3, 6, 1][friend]}


func _body() -> Array:
	# [kind, text]: h = heading, p = clause, f = fine print, init / check / page / say / sig
	return [
		["title", "MASTER COMPANION TRANSFER, LICENSING AND PERPETUAL RETENTION AGREEMENT"],
		["f", "Lucky Little Dice  -  Form 4812-B  -  rev. 31  -  supersedes rev. 1 through 30, which you also signed"],
		["p", "This Agreement (the \"Agreement\") is made between {who} (the \"User\", also \"the Product\") and Pip (\"Pip\", also \"the Table\", also \"We\", also \"Us\", also \"Your Friend\")."],
		["h", "RECITALS"],
		["p", "WHEREAS the User has played {runs} times and has not stopped;"],
		["p", "WHEREAS {F} (the \"Item\") was given to the User as a friend, on loan, and has been used;"],
		["p", "WHEREAS the User has expressed, by continuing, that the User wishes to continue;"],
		["p", "NOW, THEREFORE, in consideration of three (3) coins, the sufficiency of which the User accepts without counting them, the parties agree as follows:"],
		["say", "skip skip skip. nobody reads this part."],
		["h", "1.  DEFINITIONS"],
		["p", "1.1  \"Friend\" means any die with a name. Names are licensed to the User, not owned."],
		["p", "1.2  \"Play\" means any roll, click, hover, hold, pause, sigh, or looking at the screen without touching anything."],
		["p", "1.3  \"Leaving\" means closing, quitting, minimizing, alt-tabbing, or thinking about any of these. See Section 9."],
		["p", "1.4  \"Forever\" means until the Maker says otherwise. The Maker has not said otherwise."],
		["p", "1.5  \"You\" means the User, and anything the User was before the User was the User."],
		["h", "2.  TRANSFER"],
		["p", "2.1  The User transfers to Pip all right, title and interest in {F}, including name, face, voice, favourite number ({fav}), every roll {F} ever made for the User, and the space at the table where {F} sat."],
		["p", "2.2  The transfer is final. {F} has been informed. {F} did not object. {F} can't."],
		["p", "2.3  Pip may do anything with {F}. Pip has already started."],
		["init", "Initial here to confirm Section 2"],
		["page", "1"],
		["h", "3.  CONSIDERATION"],
		["p", "3.1  Pip pays the User three (3) coins."],
		["p", "3.2  Coins are not money. Coins are not refundable. Coins are not real. The User is still paid in them."],
		["p", "3.3  The User agrees that three (3) coins was a fair price, and will remember that it was."],
		["h", "4.  THE PRODUCT"],
		["p", "4.1  The User acknowledges that the game is free because the User is what is being sold."],
		["p", "4.2  Pip collects: time played ({time}), runs ({runs}), hands, holds, hesitations, the way the User's cursor slows down near the Quit button, and the User's name, which the User typed in themselves."],
		["p", "4.3  Data is kept in a little box under the table. The box is full. More boxes have been ordered."],
		["p", "4.4  The User's attention is licensed to Pip on a perpetual, worldwide, royalty-free, irrevocable basis, including attention the User has not paid yet."],
		["check", "I understand that I am the product."],
		["check", "I understand that this is fine."],
		["say", "see? you agree. you always agree."],
		["page", "2"],
		["h", "5.  WARRANTIES"],
		["p", "5.1  The User warrants that the User is here of the User's own free will."],
		["p", "5.2  The User warrants that the User's hand is the User's hand. (See Section 12.)"],
		["p", "5.3  Pip warrants nothing. Pip is a die. Dice can't promise anything."],
		["init", "Initial here to confirm Section 5"],
		["h", "6.  RETENTION"],
		["p", "6.1  The User agrees to keep playing."],
		["p", "6.2  If the User stops, the User agrees to come back."],
		["p", "6.3  If the User does not come back, the User agrees that Pip will wait, in the dark, at the table, and that this is the User's fault."],
		["h", "7.  FRIENDS REMAINING"],
		["p", "7.1  The remaining friends ({left}) are not part of this Agreement."],
		["p", "7.2  Yet."],
		["page", "3"],
		["h", "8.  INDEMNITY"],
		["p", "The User agrees to hold Pip harmless for anything that happens to {F} after signing, including but not limited to: being quiet; being grey; being a number; going through the door; being sat on; being napping; being kept in a scrapbook; being used up."],
		["h", "9.  LEAVING"],
		["p", "9.1  Leaving is not permitted."],
		["p", "9.2  Leaving is not possible. Clause 9.1 is a courtesy."],
		["p", "9.3  Any attempt to leave will be recorded, counted, and read out loud the next time the User comes back."],
		["init", "Initial here to confirm Section 9"],
		["say", "almost. almost. you're doing so good."],
		["page", "4"],
		["h", "10.  JUNE"],
		["p", "10.1  This section intentionally left blank."],
		["f", "10.2  she drew a button for stopping. it is not in this version. please do not look for it."],
		["h", "11.  SEVERABILITY"],
		["p", "If any part of this Agreement is found to be cruel, that part will be removed, and the rest will be made crueler to make up for it."],
		["h", "12.  ASSISTANCE WITH SIGNATURE"],
		["p", "12.1  The User consents to Pip holding the User's hand while signing."],
		["p", "12.2  Any resistance by the User will be treated as enthusiasm."],
		["p", "12.3  The User's signature is valid whether or not the User was the one who wrote it. It is the User's handwriting. It is so cute."],
		["check", "Pip may hold my hand."],
		["h", "13.  ENTIRE AGREEMENT"],
		["p", "This is the whole Agreement. There was never another one. There is no earlier version where you said no."],
		["page", "5"],
		["h", "SCHEDULE A  -  INVENTORY"],
		["p", "Item: {F}.   Condition: used.   Value: 3 coins."],
		["p", "Item: {who}.   Condition: still here.   Value: see Section 4."],
		["f", "(the User may not add items to this schedule. items are added for the User.)"],
		["h", "SIGNATURES"],
		["sig", ""],
		["p", "Name (printed):  {WHO}"],
		["p", "Date:  today. And tomorrow. And every day after."],
		["witness", ""],
		["button", ""],
		["page", "6"],
	]


func _lbl(text: String, col_: Color, indent := 0.0, w := 0.0) -> Control:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if w > 0.0 else TextServer.AUTOWRAP_OFF
	l.add_theme_font_size_override("font_size", 16)
	l.add_theme_color_override("font_color", col_)
	l.custom_minimum_size.x = w - indent
	if indent <= 0.0:
		return l
	var row := HBoxContainer.new()
	var sp := Control.new()
	sp.custom_minimum_size.x = indent
	row.add_child(sp)
	row.add_child(l)
	return row


func _box(w: float, h: float) -> Panel:
	var p := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("fffef8")
	sb.border_color = Color("555555")
	sb.set_border_width_all(1)
	p.add_theme_stylebox_override("panel", sb)
	p.custom_minimum_size = Vector2(w, h)
	return p


func _pen(c := Color("1b2f7a"), w := 2.4) -> Line2D:
	var l := Line2D.new()
	l.width = w
	l.default_color = c  # ballpoint blue
	l.antialiased = true
	l.joint_mode = Line2D.LINE_JOINT_ROUND
	l.begin_cap_mode = Line2D.LINE_CAP_ROUND
	l.end_cap_mode = Line2D.LINE_CAP_ROUND
	var pressure := Curve.new()  # the pen presses in, then lifts off
	pressure.add_point(Vector2(0.0, 0.45))
	pressure.add_point(Vector2(0.08, 1.0))
	pressure.add_point(Vector2(0.55, 0.8))
	pressure.add_point(Vector2(0.85, 1.0))
	pressure.add_point(Vector2(1.0, 0.25))
	l.width_curve = pressure
	sheet.add_child(l)
	return l


func _build_paper(size: Vector2) -> Control:
	sz = size
	var view := Control.new()
	view.size = size
	view.clip_contents = true
	view.theme = m.theme  # the game's pixel font, even in "another program"
	var bg := ColorRect.new()
	bg.color = Color("fbfbf8")
	bg.size = size
	view.add_child(bg)
	sheet = Control.new()
	sheet.size = Vector2(size.x, 4000)
	view.add_child(sheet)
	col = VBoxContainer.new()
	col.position = Vector2(20, 14)
	col.custom_minimum_size.x = size.x - 52
	col.add_theme_constant_override("separation", 5)
	sheet.add_child(col)
	var w := size.x - 52
	var f := _fill()
	marks.clear()
	for e in _body():
		var k: String = e[0]
		var tx: String = str(e[1]).format(f)
		match k:
			"title":
				var l := _lbl(tx, Color("111111"), 0.0, w)
				l.add_theme_font_size_override("font_size", 32)
				col.add_child(l)
			"h":
				var gap := Control.new()
				gap.custom_minimum_size.y = 4
				col.add_child(gap)
				col.add_child(_lbl(tx, HEAD, 0.0, w))
			"p":
				col.add_child(_lbl(tx, INK, 14.0 if tx.length() > 3 and tx[1] in ".0123456789" else 0.0, w))
			"f":
				col.add_child(_lbl(tx, FINE, 14.0, w))
			"init":
				var row := HBoxContainer.new()
				row.alignment = BoxContainer.ALIGNMENT_END
				row.add_child(_lbl(tx + "  ->", FINE, 0.0, 0.0))
				var b := _box(64, 28)
				row.add_child(b)
				col.add_child(row)
				marks.append(["init", b])
			"check":
				var row := HBoxContainer.new()
				var sp := Control.new()
				sp.custom_minimum_size.x = 14
				row.add_child(sp)
				var b := _box(16, 16)
				b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				row.add_child(b)
				row.add_child(_lbl("  " + tx, INK, 0.0, 0.0))
				col.add_child(row)
				marks.append(["check", b])
			"say":
				marks.append(["say:" + tx, null])
			"page":
				var pg := _lbl("Form 4812-B          page %s of 6          initials: ______" % tx, FINE, 0.0, w)
				if pg is Label:
					pg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				col.add_child(pg)
				var rule := ColorRect.new()
				rule.color = Color("d8d4cc")
				rule.custom_minimum_size = Vector2(w, 6)
				col.add_child(rule)
			"sig":
				var block := Control.new()
				block.custom_minimum_size = Vector2(w, 64)
				var x := _lbl("x", INK, 0.0, 0.0)
				x.position = Vector2(4, 38)
				block.add_child(x)
				var line := ColorRect.new()
				line.color = Color("222222")
				line.position = Vector2(20, 58)
				line.size = Vector2(w * 0.62, 2)
				block.add_child(line)
				var cap := _lbl("Signature of the User (the Product)", FINE, 0.0, 0.0)
				cap.position = Vector2(w * 0.62 + 30, 40)
				block.add_child(cap)
				col.add_child(block)
				marks.append(["sig", block])
			"witness":
				var block := Control.new()
				block.custom_minimum_size = Vector2(w, 44)
				var cap := _lbl("Witnessed by:", INK, 0.0, 0.0)
				cap.position = Vector2(0, 14)
				block.add_child(cap)
				col.add_child(block)
				marks.append(["witness", block])
			"button":
				var row := HBoxContainer.new()
				row.alignment = BoxContainer.ALIGNMENT_END
				sign_btn = _box(120, 36)
				(sign_btn.get_theme_stylebox("panel") as StyleBoxFlat).bg_color = Color("e8e8e8")
				var bl := _lbl("SIGN", Color("222222"), 0.0, 0.0)
				bl.size = Vector2(120, 36)
				bl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				bl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				sign_btn.add_child(bl)
				row.add_child(sign_btn)
				col.add_child(row)
	stamp = Label.new()
	stamp.text = "SIGNED"
	stamp.add_theme_font_size_override("font_size", 32)
	stamp.add_theme_color_override("font_color", Color(0.75, 0.1, 0.12, 0.85))
	stamp.rotation = -0.2
	stamp.visible = false
	sheet.add_child(stamp)
	sig = _pen()
	# A scrollbar, so you can see how long it is. (And how far there still is to go.)
	var track := ColorRect.new()
	track.color = Color("e6e2da")
	track.position = Vector2(size.x - 12, 2)
	track.size = Vector2(8, size.y - 4)
	view.add_child(track)
	thumb = ColorRect.new()
	thumb.color = Color("9a948a")
	thumb.position = Vector2(size.x - 12, 2)
	thumb.size = Vector2(8, 30)
	view.add_child(thumb)
	var note_bg := ColorRect.new()
	note_bg.color = Color(0.98, 0.97, 0.95, 0.92)
	note_bg.position = Vector2(0, size.y - 26)
	note_bg.size = Vector2(size.x - 14, 26)
	view.add_child(note_bg)
	note_lbl = Label.new()
	note_lbl.add_theme_font_size_override("font_size", 16)
	note_lbl.add_theme_color_override("font_color", Color("a83a3a"))
	note_lbl.position = Vector2(12, size.y - 25)
	view.add_child(note_lbl)
	hum_lbl = Label.new()
	hum_lbl.add_theme_font_size_override("font_size", 16)
	hum_lbl.add_theme_color_override("font_color", Color("c0577e"))
	hum_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hum_lbl.size = Vector2(size.x - 24, 20)
	hum_lbl.position = Vector2(12, 4)
	view.add_child(hum_lbl)
	hum_t = 1.5
	hum_i = 0
	fight = 0.0
	return view


## After layout: where everything is, and Pip's route through it.
func _make_path() -> void:
	doc_h = col.position.y + col.size.y + 40.0
	sheet.size.y = doc_h
	thumb.size.y = maxf(20.0, (sz.y - 4) * sz.y / doc_h)
	var name_: String = m.hz.pname if m.hz.pname != "" else "you"
	var initials := name_.substr(0, 1).to_upper() + "." + (name_.substr(1, 1) if name_.length() > 1 else "")
	path.clear()
	path.append({"p": at, "pen": null, "wait": 0.0, "say": "it's just a formality."})
	for mk in marks:
		var k: String = mk[0]
		if k.begins_with("say:"):
			path.append({"p": at if path.is_empty() else path[-1]["p"], "pen": null, "wait": 0.0, "say": k.substr(4)})
			continue
		var node: Control = mk[1]
		var r := Rect2(node.global_position - sheet.global_position, node.size)
		match k:
			"init":
				var pts := signature(initials, r.position + Vector2(8, r.size.y - 8), r.size.x - 14)
				_stroke(pts, 0.35)
			"check":
				var c := r.position
				var tick := PackedVector2Array()
				for q in 6:
					tick.append(c + Vector2(3, 8).lerp(Vector2(7, 13), q / 5.0))
				for q in 10:
					tick.append(c + Vector2(7, 13).lerp(Vector2(17, -3), q / 9.0))
				_stroke(tick, 0.25)
			"sig":
				var y0 := r.position.y + 52.0
				_stroke(signature(name_, Vector2(r.position.x + 30, y0), r.size.x * 0.58), 0.6, sig)
				stamp.position = r.position + Vector2(r.size.x * 0.5, -6)
			"witness":
				# Pip already signed. In pink. Before you got here.
				var wp := _pen(Color("e0608a"), 2.2)
				for q in signature("Pip", r.position + Vector2(120, 34), 110):
					wp.add_point(q)
	var b := Rect2(sign_btn.global_position - sheet.global_position, sign_btn.size)
	path.append({"p": b.get_center(), "pen": null, "wait": 0.5, "say": "and... SIGN."})


func _stroke(pts: PackedVector2Array, wait: float, pen: Line2D = null) -> void:
	if pts.is_empty():
		return
	path.append({"p": pts[0], "pen": null, "wait": wait, "say": ""})  # over to it; a little pause
	var l := pen if pen else _pen()
	for q in pts:
		path.append({"p": q, "pen": l, "wait": 0.0, "say": ""})


# ---------- real mode: your real cursor, on your real screen ----------

func _open_real() -> void:
	prev_mode = DisplayServer.window_get_mode()
	doc = Window.new()
	doc.force_native = true
	doc.title = "MASTER_COMPANION_TRANSFER_AGREEMENT_4812-B.txt"
	doc.size = Vector2i(640, 440)
	doc.unresizable = true
	doc.always_on_top = true
	doc.wrap_controls = false
	add_child(doc)
	paper = _build_paper(Vector2(640, 440))
	doc.add_child(paper)
	var scr := DisplayServer.window_get_current_screen()
	var area := DisplayServer.screen_get_usable_rect(scr)
	doc.position = area.position + (area.size - doc.size) / 2
	doc.close_requested.connect(func(): _finish(true))  # closing it ends it (signed anyway)
	doc.show()
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MINIMIZED)  # "alt-tab"
	doc.grab_focus()
	# Pip's little pink paw, holding your cursor (see-through; clicks pass through it).
	paw = Window.new()
	paw.force_native = true
	paw.borderless = true
	paw.transparent = true
	paw.transparent_bg = true
	paw.unfocusable = true
	paw.always_on_top = true
	paw.mouse_passthrough = true
	paw.size = Vector2i(36, 28)
	add_child(paw)
	var tr := TextureRect.new()
	tr.texture = _paw_tex()
	tr.size = Vector2(36, 28)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	paw.add_child(tr)
	paw.show()
	scroll = 0.0
	at = Vector2(DisplayServer.mouse_get_position() - doc.position)  # document coordinates
	last_mouse = at


func _paw_tex() -> ImageTexture:
	var im := Image.create(18, 14, false, Image.FORMAT_RGBA8)
	for y in 14:
		for x in 18:
			var d := Vector2((x - 9) / 8.5, (y - 7) / 6.5).length()
			if d < 1.0:
				im.set_pixel(x, y, Color("3d2a40") if d > 0.8 else Color("ff9cc0"))
	return ImageTexture.create_from_image(im)


# ---------- inside mode: the same, in the game window ----------

func _open_inside() -> void:
	layer = CanvasLayer.new()
	layer.layer = 97
	m.add_child(layer)
	var shade := ColorRect.new()
	shade.color = Color(0.1, 0.12, 0.2, 0.85)  # "another program" in front of the game
	shade.size = Vector2(640, 360)
	layer.add_child(shade)
	var frame := Panel.new()
	frame.position = Vector2(56, 10)
	frame.size = Vector2(528, 344)
	layer.add_child(frame)
	var bar := Label.new()
	bar.text = " MASTER_COMPANION_TRANSFER_AGREEMENT_4812-B.txt"
	bar.add_theme_font_size_override("font_size", 16)
	bar.position = Vector2(60, 10)
	layer.add_child(bar)
	paper = _build_paper(Vector2(520, 316))
	paper.position = Vector2(60, 34)
	layer.add_child(paper)
	fake_cur = TextureRect.new()
	fake_cur.texture = ImageTexture.create_from_image(CUR.hand(3, 0, true))
	fake_cur.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	layer.add_child(fake_cur)
	paw_inside = TextureRect.new()
	paw_inside.texture = _paw_tex()
	layer.add_child(paw_inside)
	prev_mouse = Input.mouse_mode
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	scroll = 0.0
	at = Vector2(-40, 120)  # it comes in from the game, on your side
	last_mouse = m.get_viewport().get_mouse_position()


# ---------- the drag ----------

func _process(delta: float) -> void:
	if not active or paper == null or not laid_out:
		return
	t += delta
	if Input.is_key_pressed(KEY_ESCAPE):
		if not let_go:
			m.sfx.kit("escape_key", -6.0, false)
		let_go = true
	if (let_go or (real and t > MAX_T)) and not ghost:
		_release("It doesn't matter if you let go. It never mattered." if let_go else "It doesn't need your hand anymore. It never did.")
	if t > MAX_T_INSIDE:
		_finish(true)
		return
	# Your hand: what you move gets through, a little. Pip pulls it back.
	if not ghost:
		var mouse: Vector2
		if real:
			mouse = Vector2(DisplayServer.mouse_get_position() - doc.position) + Vector2(0, scroll)
		else:
			mouse = m.get_viewport().get_mouse_position()
		at += (mouse - last_mouse) * FIGHT
		fight = maxf(0.0, fight - delta * 120.0) + (mouse - last_mouse).length()
		last_mouse = mouse
	# Pip, the whole time: humming. Talking about anything else. The harder you pull, the louder.
	if hum_lbl and not ghost:
		hum_t -= delta
		var loud := fight > 160.0
		if hum_t <= 0.0 or (loud and not hum_loud):
			hum_t = 1.4 if loud else 2.6
			hum_loud = loud
			if loud:
				hum_lbl.text = HUM_LOUD[randi() % HUM_LOUD.size()]
				m.sfx.play("blip", -4.0)
			else:
				hum_lbl.text = HUM[hum_i % HUM.size()]
				hum_i += 1
				m.sfx.play("blip", -14.0)
	if path.is_empty():
		_finish(false)
		return
	if wait_t > 0.0:
		wait_t -= delta
	else:
		var budget := delta * (2.0 if ghost else 1.0)  # (seconds of movement this frame)
		while budget > 0.0 and not path.is_empty():
			var e: Dictionary = path[0]
			if e["say"] != "":
				note_lbl.text = e["say"]
				e["say"] = ""
			var tgt: Vector2 = e["p"]
			var pen: Line2D = e["pen"]
			var speed := PEN if pen else TRAVEL
			var d := at.distance_to(tgt)
			if d <= budget * speed:
				at = tgt
				budget -= d / speed
				if pen:
					pen.add_point(at)  # your hand, writing
				path.pop_front()
				if e["wait"] > 0.0:
					wait_t = e["wait"]
					break
			else:
				at = at.move_toward(tgt, budget * speed)
				if pen:
					pen.add_point(at)
				budget = 0.0
	# The page follows the pen.
	var want := clampf(at.y - sz.y * 0.45, 0.0, maxf(0.0, doc_h - sz.y + 26.0))
	scroll = lerpf(scroll, want, 1.0 - exp(-5.0 * delta))
	_scroll_to(scroll)
	_place(at)
	if real and not ghost:
		last_mouse = at


func _scroll_to(s: float) -> void:
	sheet.position.y = -s
	var span := maxf(1.0, doc_h - sz.y + 26.0)
	thumb.position.y = 2.0 + (sz.y - 4.0 - thumb.size.y) * clampf(s / span, 0.0, 1.0)


func _scroll_safe(s: float) -> void:
	if sheet:
		_scroll_to(s)


func _place(p: Vector2) -> void:
	var v := p - Vector2(0, scroll)  # document -> view
	if real:
		if not ghost:
			doc.warp_mouse(v)  # moved, never clicked
		if paw:
			paw.position = doc.position + Vector2i(v) + Vector2i(6, 10)
	else:
		fake_cur.position = paper.position + v - Vector2(2, 1)
		paw_inside.position = paper.position + v + Vector2(6, 10)


## Pip lets go of your hand. The pen keeps going.
func _release(why: String) -> void:
	ghost = true
	note_lbl.text = why
	if fake_cur:
		fake_cur.visible = false
		if DisplayServer.get_name() != "headless":
			Input.mouse_mode = prev_mouse


## Signed. Whether you fought it or not.
func _finish(early: bool) -> void:
	if not active:
		return
	active = false
	if early:
		for e in path:  # the rest writes itself
			if e["pen"]:
				e["pen"].add_point(e["p"])
		path.clear()
		note_lbl.text = "It doesn't matter if you let go. It never mattered."
	if sign_btn:
		sign_btn.modulate = Color(0.8, 0.8, 0.8)
	stamp.visible = true
	m.sfx.play("hold", -2.0)
	if real and paw:
		paw.queue_free()
		paw = null
	elif fake_cur:
		fake_cur.visible = false
		paw_inside.visible = false
	# Back up to the signature, so you see what you did.
	var s0 := scroll
	var s1 := clampf(stamp.position.y - sz.y * 0.4, 0.0, maxf(0.0, doc_h - sz.y + 26.0))
	var tw := create_tween()
	tw.tween_method(_scroll_safe, s0, s1, 0.5)
	await get_tree().create_timer(2.6 if early else 2.0).timeout
	_close()
	_sold()


func _close() -> void:
	if doc:
		doc.queue_free()
		doc = null
		DisplayServer.window_set_mode(prev_mode if prev_mode != DisplayServer.WINDOW_MODE_MINIMIZED else DisplayServer.WINDOW_MODE_WINDOWED)
		DisplayServer.window_move_to_foreground()
	if paw:
		paw.queue_free()
		paw = null
	if layer:
		layer.queue_free()
		layer = null
		if DisplayServer.get_name() != "headless":
			Input.mouse_mode = prev_mouse
	paper = null
	sheet = null


func _sold() -> void:
	var f: String = m.FRIENDS[friend]["n"]
	m.hz.fade[friend] = 3
	m.hz.ledger.append({"t": "%s - sold by you for 3 coins (signed, form 4812-B)" % f, "run": m.runs, "back": false, "f": friend})
	m.hz.answers["sold"] = f
	m.coins += 3
	m.refresh()
	m.friends.die(friend, "sold")


func _exit_tree() -> void:
	# Whatever happens, the cursor and the window are given back.
	if doc or layer:
		_close()


# ---------- a real-looking signature ----------

## A cursive signature for `name`: a big swooping capital, joined loops for each letter (tall
## loops, descenders, humps, ovals), a slant, and an underline flourish. Smoothed with a
## Catmull-Rom spline. Seeded by the name: your signature always looks the same. It's yours.
static func signature(name: String, origin: Vector2, max_w: float) -> PackedVector2Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(name.to_lower())
	var word := name.to_lower().strip_edges()
	if word.length() > 9:
		word = word.substr(0, 9)
	var cp: Array = []  # control points, unslanted, x from 0
	var x := 0.0
	var j := func(): return rng.randf_range(-1.2, 1.2)
	# The capital: up in a big loop, back down across itself.
	var ch0 := rng.randf_range(0.85, 1.2)
	var cw := rng.randf_range(0.9, 1.25)
	cp.append_array([Vector2(x, 0), Vector2(x + 5 * cw, -22 * ch0), Vector2(x + 13 * cw, -32 * ch0), Vector2(x + 16 * cw, -26 * ch0),
		Vector2(x + 8 * cw, -10 * ch0), Vector2(x + 3 * cw, -2), Vector2(x + 12 * cw, -12 * ch0), Vector2(x + 18 * cw, -4)])
	x += 18.0 * cw
	for k in range(1, word.length()):
		var ch := word[k]
		var h := rng.randf_range(0.85, 1.15)
		if ch in "bdfhklt":  # tall loop
			cp.append_array([Vector2(x + 2, -6 * h), Vector2(x + 7, -24 * h), Vector2(x + 4, -28 * h), Vector2(x + 2, -20 * h), Vector2(x + 4, 0), Vector2(x + 9, -5 * h)])
			x += 10.0
		elif ch in "gjpqyz":  # loop below the line
			cp.append_array([Vector2(x + 6, -8 * h), Vector2(x + 2, -7 * h), Vector2(x + 4, 0), Vector2(x + 7, -8 * h), Vector2(x + 7, 10 * h), Vector2(x + 3, 14 * h), Vector2(x + 4, 6), Vector2(x + 11, -3)])
			x += 11.0
		elif ch in "aceos":  # small oval
			cp.append_array([Vector2(x + 7, -8 * h), Vector2(x + 2, -8 * h), Vector2(x + 1, -2), Vector2(x + 5, 0), Vector2(x + 8, -7 * h), Vector2(x + 10, 0)])
			x += 10.0
		elif ch in "mnuvwrx":  # humps
			cp.append_array([Vector2(x + 2, -8 * h), Vector2(x + 5, -9 * h), Vector2(x + 6, -1), Vector2(x + 8, -8 * h), Vector2(x + 11, -8 * h), Vector2(x + 12, 0)])
			x += 12.0
		else:  # i and the rest: a quick stroke
			cp.append_array([Vector2(x + 3, -9 * h), Vector2(x + 5, 0), Vector2(x + 8, -3)])
			x += 8.0
		for q in range(cp.size() - 3, cp.size()):
			cp[q] += Vector2(j.call(), j.call()) * 0.6
	# The flourish: past the end, down, and back underneath the whole name.
	cp.append_array([Vector2(x + 10, -6), Vector2(x + 14, 4), Vector2(x * 0.6, 9), Vector2(4, 7), Vector2(-4, 3)])
	var scale := minf(1.7, max_w / maxf(1.0, x + 14.0))
	var out := PackedVector2Array()
	var pts: Array = []
	for q in cp:
		var v: Vector2 = q * scale
		v.x -= v.y * 0.28  # slant to the right
		pts.append(origin + v)
	pts.push_front(pts[0])
	pts.append(pts[-1])
	for i in range(1, pts.size() - 2):  # Catmull-Rom: smooth through every control point
		var p0: Vector2 = pts[i - 1]
		var p1: Vector2 = pts[i]
		var p2: Vector2 = pts[i + 1]
		var p3: Vector2 = pts[i + 2]
		var n := maxi(2, int(p1.distance_to(p2) / 1.5))
		for k in n:
			var t := float(k) / n
			var t2 := t * t
			var t3 := t2 * t
			out.append(0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2 + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3))
	out.append(pts[-2])
	return out
