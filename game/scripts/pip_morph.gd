extends Node
## PIP HURTS ITSELF. Not a mask: Pip's own face, one part at a time.
## In the middle of a run (at a quiet moment), or when Pip gets angry, a paw comes up to ONE part
## of its face (an eye, a cheek, the corner of its mouth...) and tears it. Pip screams (a puppy's
## yelp the first time; worse every time after). Underneath: raw, striped muscle; an eye leaves an
## empty socket. By the next time you see it, the older wounds are bandaged, and blood seeps through.
## It never heals. Blood drips from Pip's chin all the time now, faster the more it has done,
## and pools below it, over the bar, down the board. It doesn't dry. It only spreads.
## Then Pip, quietly: "I can't stop. I can't stop." It knows. It doesn't help. It does it anyway.
## Nine parts. When it's done, Pip doesn't look like Pip anymore.
## (The content warning lists self-harm. This stays inside Pip's creature body: nothing a person
## could copy, and the game never says it helps.)
## Never in the false normal (Pip looks like Pip again there, and the blood is gone).

const Scream := preload("res://scripts/scream.gd")
const RealArt := preload("res://scripts/real_art.gd")

## The parts, in the order Pip does them: [name, centre (0..1 of the face), radius, eye?]
const AllYourFault := preload("res://scripts/all_your_fault.gd")
const PipWound := preload("res://scripts/pip_wound.gd")
const FAULT_AT := 5            # the LAST piece, and only then: "It's all your fault."
const PARTS := [
	["left eye", Vector2(0.34, 0.42), 0.13, true],
	["cheek", Vector2(0.27, 0.64), 0.13, false],
	["right eye", Vector2(0.66, 0.42), 0.13, true],
	["forehead", Vector2(0.5, 0.2), 0.16, false],
	["other cheek", Vector2(0.73, 0.62), 0.13, false],
	["mouth", Vector2(0.5, 0.76), 0.16, false],
]
## ONE part per phase of the story (stage 5 to 10), no more. (Stage 10 has no next one: what is left comes there, each after the last has healed.) Whatever sets her off in that phase
## (getting mad, being stared at, being left alone...), it's one, and then it waits for the next.
const FIRST_STAGE := 5
## What Pip says after each one.
const AFTER := [
	"I can't stop it. I can't. I feel it under my skin.",
	"I can't stop. I can't stop.",
	"Don't look at me. I'm fixing it. I'm fixing it.",
	"It doesn't even help. It never helps. I still can't stop.",
	"i can't stop i can't stop i can't stop i can't",
	"...There. Now I don't look like me at all.",
]

var m  # main
## When the sixth piece has healed there is nothing left to take off but all of it. Three more times, at the last stage, it pulls its whole
## face off like a mask, and what was under it is Pip from then on (pip_head.gdshader). The user, 24 December: put them in the game.
const SHEDS := 3
const SHED_ASK := ["It healed too well. It sits too tight. ...I'm taking it off.",
	"I can't stop smiling. I mean I can't. Help me get it off.",
	"There's somebody in here with me. Look. Let me just..."]
const SHED_AFTER := ["There. This one was under it the whole time. It never stops smiling. Isn't that nice?",
	"...Oh. It's empty in here. ...No. It isn't.",
	"That was all of me. The rest is how somebody remembers it."]
var seam: Node2D                # where the face is coming loose
var busy := false
var force := false  # tests: play even with skip_menu
var any_stage := false
var test_hold := -1  # tests: 1 = you hold them, 0 = you don't, -1 = the real mouse
var cut_done := false
var doing := ""
var watching := false
var witnesses := {}
var approaching: TextureRect
var resisting := -1

func _watch() -> void:
	watching = true
	for k in m.friend_icons.size():
		var icon: TextureRect = m.friend_icons[k]
		if m.friends.died(k) or not icon.is_visible_in_tree():
			continue
		var faces := []
		for x in [-1, 0, 1]:
			faces.append(m.A.face_icon(m._fcolor(k), false, k, false, false, Vector2i(x, -1), 0, true))
		witnesses[k] = [Vector2(2, 64), icon.texture, faces, icon.flip_v]
		icon.flip_v = false
		icon.pivot_offset = icon.size * 0.5
		m.friend_hop[k] = 0.0


func _watch_tick() -> void:
	var focus: Vector2 = m.pip_rect.get_global_rect().get_center()
	if is_instance_valid(approaching):
		focus = approaching.get_global_rect().get_center()
	for k in witnesses:
		if k == resisting:
			continue
		var icon: TextureRect = m.friend_icons[k]
		var home: Vector2 = witnesses[k][0]
		var gap := focus - (icon.global_position - icon.position + home + icon.size * 0.5)
		var fear := 1.0 - smoothstep(12.0, 127.0, gap.length())
		var tremor := sin(game_t * 42.0 + k) + 0.45 * sin(game_t * 65.0 - k)
		icon.texture = witnesses[k][2][0 if gap.x < -14 else (2 if gap.x > 14 else 1)]
		icon.position = home + Vector2((tremor * 1.45 - clampf(gap.x / 22.0, -1, 1) * 2.3) * fear, fear * (1.6 + tremor * 0.5))
		icon.rotation = 0.14 * clampf(gap.x / 60.0, -1, 1) + fear * tremor * 0.05


func _release_row() -> void:
	for k in witnesses:
		var icon: TextureRect = m.friend_icons[k]
		icon.position = witnesses[k][0]
		icon.texture = witnesses[k][1]
		icon.flip_v = witnesses[k][3]
		icon.scale = Vector2.ONE
		icon.rotation = 0.0
	witnesses.clear()
	resisting = -1
	approaching = null
	watching = false

var game_t := 0.0  # game time (not the wall clock): pauses and recordings keep in step  # what she's in the middle of (tests watch this)
var staring := false
var pip_orig: Image = null  # Pip's face as it was, before
var phase_faces := {}  # part i -> her whole face at the phase she tore part i


## Her face at the phase she tore part i: the first is the original; after that, each one is the
## stage face she had grown into by then (heal i of 6).
func phase_face(i: int) -> Image:
	if not phase_faces.has(i):
		var im: Image = m.A.pip("happy").get_image()
		im.convert(Image.FORMAT_RGBA8)
		if i > 0:
			var real: Texture2D = RealArt.toward_photo(ImageTexture.create_from_image(im), "happy", i, "phase")
			if real.get_width() > 34:
				im = real.get_image()
				im.resize(34, 34, Image.INTERPOLATE_LANCZOS)  # (what the friends wear: same size as before)
			else:
				stage_face(im, float(i) / PARTS.size())
		phase_faces[i] = im
	return phase_faces[i]
var wrap_at := []  # [run, round] she wrapped it in: the next round, it comes off  # tests: not one-per-phase
var layer: CanvasLayer
var fx: Control
var drops: Array = []  # [pos, vel, size]  (in the air)
var pool: Array = []  # [x, radius]: blobs on the bar under Pip (they merge; they stay)
var runs: Array = []  # [trail, width, speed, touched]: where it spilled over and ran down
var dice_marks := {}  # die index -> [where blood touched it (0..1 of the die), size]: only there
var dice_sub := {}  # die index -> how far up the flood has ever reached on it (0..1 from the bottom)
## The green board. Blood that runs down to its bottom edge stays, and the flood rises. It's
## liquid: a row of columns with springs between them (a wave), so it ripples where something
## lands in it and sloshes when the screen shakes.
const BOARD := Rect2(14, 106, 414, 244)
const COLS := 70
const FLOOD_MAX := 190.0  # (at its worst, up to the middle of the dice)
var wave_h := PackedFloat32Array()
var wave_v := PackedFloat32Array()
var flood_touched := {}
var squish_t := 0.0
var falls: Array = []  # drips going over the board's bottom edge, off the table
var fall_t := 0.0
var drip_players: Array = []
var drip_streams: Array = []
var drip_cool := 0.0
var splats: Array = []  # [where, size, spread so far, spatter]
var chunks: Array = []  # [node, vel, spin, landed time]: the pieces that came off
var hover_t := 0.0
var idle_t := 0.0
const HOW := ["How is it? How do I look?", "Do I look better? I can do better.", "How do I look now? Be honest.",
	"You're looking at it again. How does it look?"]
const IDLE := ["You stopped. ...Is it my face? How do I look?", "You went quiet. Do I look wrong? I can fix it."]
var top_t := 0.0
var shake := 0.0
var voice: AudioStreamPlayer
var cache := {}
var run_t := 0.0
var next_at := 9999.0
var itch_paw: TextureRect
var itch_clock := 0.0
var itch_count := 0
var itch_rest := 0.0
var itch_progress := 0.0
var itch_elapsed := -1.0
var itch_side := 1.0
const ITCH_LINE := "Oh man, it's very itchy!"
var itch_level := 0
var itch_grip := false
var itch_strokes := 1
var itch_wait := 1.0
var itch_wrapped := false
var itch_rng := RandomNumberGenerator.new()
var drip_t := 0.0
var last_t := -999999
var laugh_hits: Array = []  # when each "ha" lands (seconds into the laugh)
var laugh_t := -1.0
var ha_shown := 0
var laugh_faces: Array = []
var squash := 0.0
var zoom := 0.0
var jolt := 0.0


func _ready() -> void:
	layer = CanvasLayer.new()
	layer.layer = 60
	add_child(layer)
	fx = Control.new()
	fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fx.size = Vector2(640, 360)
	layer.add_child(fx)
	fx.draw.connect(_draw_blood)
	voice = AudioStreamPlayer.new()
	add_child(voice)
	for n in ["kit_water_01", "kit_water_02", "kit_water_impact"]:
		var path := "res://audio/ambience/%s.wav" % n
		if ResourceLoader.exists(path):
			drip_streams.append(load(path))
	for k in 4:
		var pl := AudioStreamPlayer.new()
		pl.bus = "Fx"
		add_child(pl)
		drip_players.append(pl)
	wave_h.resize(COLS)
	wave_v.resize(COLS)


func _input(e: InputEvent) -> void:
	if e is InputEventMouseButton or e is InputEventKey:
		idle_t = 0.0  # you're still here


func wrapped() -> bool:
	return bool(m.hz.answers.get("wrapped", false))


## Her whole head, wound round and round with gauze, so it can heal. Gaps where it doesn't
## quite meet; blood coming through where each wound is. part: how far she's got (0..1, top down).
static func wrap_face(im: Image, n: int, part: float) -> void:
	var w := im.get_width()
	var h := im.get_height()
	var turn := h / 9.0  # how wide one turn of the bandage is
	for y in int(h * part):
		for x in w:
			var c := im.get_pixel(x, y)
			if c.a < 0.5:
				continue
			var edge := maxi(2, w / 40)
			if c.get_luminance() < 0.3 and (im.get_pixel(maxi(0, x - edge), y).a < 0.5 or im.get_pixel(mini(w - 1, x + edge), y).a < 0.5 \
					or im.get_pixel(x, maxi(0, y - edge)).a < 0.5 or im.get_pixel(x, mini(h - 1, y + edge)).a < 0.5):
				continue  # her outline stays (only the outline): you can see it's her shape under there
			# Each turn slants a little, the next one overlapping the last: a shadow under its edge.
			var lateral := (x + 0.5) / w - 0.5
			var v := (y + 0.5 + h * (lateral * 0.14 + lateral * lateral * 0.16)) / turn
			var band := fposmod(v, 1.0)
			var k := int(floorf(v))
			var g := Color("efe9dc").darkened(0.06 * float(k % 2) + 0.04 * float((x + y * 3) % 4 == 0))
			g = g.darkened(1.25 * lateral * lateral + 0.12 * pow(float(y) / h, 3.0) + 0.025 * sin(float(x * 2 + k)))
			if band > 0.86:
				g = g.darkened(0.3)  # the edge of the turn above, its shadow
			elif band < 0.08:
				g = g.lightened(0.15)
			# Where it doesn't quite meet, a sliver of what's under.
			if band > 0.93 and (x * 7 + k * 13) % 23 < 4:
				g = c.darkened(0.5)
			for j in mini(n, PARTS.size()):
				var cc: Vector2 = PARTS[j][1] * Vector2(w, h)
				var dd: float = Vector2(x, y).distance_to(cc) / (PARTS[j][2] * w * 1.5)
				if dd < 1.0 and j >= n - 1:
					g = g.lerp(Color("6e0c12"), clampf((1.0 - dd) * 1.3, 0.0, 0.85))
			im.set_pixel(x, y, Color(g.r, g.g, g.b, c.a))


func wounds() -> int:
	return int(m.hz.answers.get("wounds", 0))


## How many of the last three faces it has got to: 1 The Kept Smile, 2 The Hollow, 3 The Portrait. 0: none yet.
func shed() -> int:
	return clampi(int(m.hz.answers.get("shed", 0)), 0, SHEDS)


## A still picture of it, for the scenes that only have a picture (made by tools/last_faces.gd). 0: healed, before the first of them.
static func last_face(which: int, expr: String) -> Texture2D:
	return load("res://assets/pip/last/%s_%s.png" % [["healed", "smile", "hollow", "portrait"][which], expr])


## Is there anything left to take off?
func left() -> bool:
	return wounds() < PARTS.size() or sewn() >= PARTS.size() and shed() < SHEDS


func blood() -> float:
	return float(m.hz.answers.get("blood", 0.0))


## A new run: maybe, somewhere in it, Pip does the next part. A NEW PHASE of the story: right away.
var phase_ask := false


func on_new_run() -> void:
	cancel_wipe()
	if m.touch:
		m.touch.undo()
		m.touch.stop()
	_stop_itch()
	itch_clock = 0.0
	itch_progress = 0.0
	itch_wait = itch_rng.randf_range(0.96, 1.12)
	itch_count = 0
	itch_rest = 0.0
	hover_t = 0.0
	idle_t = 0.0
	itch_wrapped = wrapped()
	run_t = 0.0
	# Recreate this slot's stains from blood and flood, without carrying other slots' particles.
	pool.clear()
	runs.clear()
	splats.clear()
	drops.clear()
	dice_marks.clear()
	dice_sub.clear()
	flood_touched.clear()
	wrap_at = m.hz.answers.get("wrap_at", []).map(func(v): return int(v))
	# A wound nobody is going to close any more (a save from before the last one healed, or a scene that was cut short): it is wrapped now.
	if wounds() > sewn() and not wrapped() and m.hz.answers.get("wrap_due", []).is_empty():
		m.hz.answers["wrap_due"] = [0, 0]
	m.hz.answers["wrap_due"] = m.hz.answers.get("wrap_due", []).map(func(v): return int(v))
	var st: int = m.arc_stage() if m.arc else 0
	var was := int(m.hz.answers.get("morph_stage", 0))
	m.hz.answers["morph_stage"] = st
	phase_ask = st > was and st >= FIRST_STAGE
	# Carry the buildup across short runs in the same story phase.
	if not due():
		next_at = 9999.0
	else:
		if int(m.hz.answers.get("itch_stage", -1)) == st:
			itch_count = int(m.hz.answers.get("itch_count", 0))
			itch_progress = clampf(float(m.hz.answers.get("itch_progress", 0.0)), 0.0, 0.8)
		next_at = 15.0


## Ticked off (poked too much, left on, laughed at...): she takes it out on her face. Any stage
## from 5, any time, as long as there's something left, at most once a minute.
func ticked_off(line: String) -> void:
	if busy or not due() or not _shown() or m.scene():
		return
	tear_next(line)


func sewn() -> int:
	return int(m.hz.answers.get("sewn", 0))


func _shown() -> bool:
	# Returning to file selection leaves the suspended run in play or shop.
	if m.menus and m.menus.title.visible:
		return false
	return m.phase in ["play", "shop"] and not (m.arc and m.arc.false_normal > 0.0) and not m.endings.active and m.pip_home()


# ---------- the face ----------

## Pip's face texture with every wound so far on it (cached).
func wounded(tex: Texture2D, key: String) -> Texture2D:
	var n := wounds()
	if n <= 0 or tex == null:
		return tex
	var ck := "%s|%d|%d|%d" % [key, n, sewn(), int(wrapped())]
	if not cache.has(ck):
		var im := tex.get_image()
		im.convert(Image.FORMAT_RGBA8)
		if sewn() > 0:
			stage_face(im, float(sewn()) / PARTS.size())  # her face at this stage: all of it
		paint(im, n, sewn())
		if wrapped():
			wrap_face(im, n, 1.0)
		cache[ck] = ImageTexture.create_from_image(im)
	return cache[ck]


## The whole face, redrawn for a stage: every bit of skin goes to this stage's skin (her own
## shading kept), the blush fades, and every eye and mouth becomes this stage's eye and mouth. So
## after a heal nothing of the old Pip is left showing round the new part: it's a new Pip.
static func stage_face(im: Image, lv: float) -> void:
	var w := im.get_width()
	var h := im.get_height()
	if w > 34:
		return  # a photograph already: her new face IS the photo. Nothing cartoon painted on it.
	var ref := Color("f2a7bf")
	var skin := ref.lerp(Color("c7a08c"), lv)
	var rng := RandomNumberGenerator.new()
	rng.seed = 991
	for y in h:
		for x in w:
			var c := im.get_pixel(x, y)
			if c.a < 0.5:
				continue
			if c.v < 0.35:
				im.set_pixel(x, y, c.lerp(skin.darkened(0.7), lv * 0.6))  # the outline, warming
				continue
			if c.s < 0.12:
				continue  # the shine: keep (it gets duller below)
			var k := clampf(c.v / ref.v, 0.55, 1.25)  # her shading, on the new skin
			var nc := Color(skin.r * k, skin.g * k, skin.b * k, c.a)
			nc = nc.darkened(rng.randf() * 0.08 * lv)  # pores
			im.set_pixel(x, y, nc)
	for i in PARTS.size():
		paint_part(im, i, 1, 1.0, false, lv)  # every feature, this stage's


## Paint n wounds onto a face image. Not sewn yet: raw. The one she sewed last: stitches. Older:
## bandaged (and older still, the bandage going dark).
static func paint(im: Image, n: int, sewn_n: int) -> void:
	for i in mini(n, PARTS.size()):
		if im.get_width() > 34 and i < sewn_n and sewn_n >= PARTS.size():
			continue
		paint_part(im, i, 0 if i >= sewn_n else 1 if i == sewn_n - 1 else 1 + sewn_n - 1 - i, 1.0, false, float(sewn_n) / PARTS.size())


## One part. grow < 1: it's still happening (smaller, raw, no bandage yet).
## What she sews into the hole for part i, at offset d (texture pixels) from its centre.
## Each piece is the NEXT step towards real, not the end: the first eye is a cartoon eye drawn
## slightly too carefully; the next has an iris, veins, a lid, lashes. Skin goes from almost-Pip
## pink to somebody's. Only the last pieces are the real photographs.
## lv: how far along she is (heals so far / all of them). Every healed part moves with it, so each
## reveal, her whole new face is one step more real: ^ _ ^ ... then semi-real ... then the photo.
static func _new_part(i: int, d: Vector2, rr: float, rng: RandomNumberGenerator, lv_in := -1.0) -> Color:
	var lv := clampf(lv_in if lv_in >= 0.0 else (i + 1.0) / PARTS.size(), 0.0, 1.0)
	var skin := Color("f2a7bf").lerp(Color("c7a08c"), lv).lerp(Color("9c8a86"), lv * (0.2 + 0.12 * sin(d.x * 0.9 + i) * cos(d.y * 0.7)))
	skin = skin.darkened(rng.randf() * 0.1 * lv)  # pores, the more real it gets
	var u := d.x / rr  # -1..1 across the hole
	var v := d.y / rr
	if lv >= 0.95:
		var photo: Image = RealArt.photo_file("pip_eye") if PARTS[i][3] else RealArt.photo_file("pip_mouth") if PARTS[i][0] == "mouth" else null
		if photo:
			var pw := photo.get_width()
			var ph := photo.get_height()
			var pu := u * 0.5 + 0.5
			var pv := v * 0.5 * float(pw) / ph + 0.5
			if pu >= 0.0 and pu < 1.0 and pv >= 0.0 and pv < 1.0:
				var c := photo.get_pixel(int(pu * pw), int(pv * ph))
				if c.a > 0.5:
					return c
		return skin
	if PARTS[i][3]:
		var ev := v / 0.62  # an eye shape: wide, not round
		var e := Vector2(u * 1.05, ev).length()
		if e > 0.85:
			if lv > 0.3 and ev < 0.0 and absf(e - 1.0) < 0.07:
				return skin.darkened(0.35)  # the lid crease
			return skin
		if lv < 0.3:
			# A fixed glass eye. It stays open even when the other eye blinks.
			var iris := Vector2(u * 1.5, ev).length()
			if Vector2(u + 0.15, ev + 0.26).length() < 0.12:
				return Color("fffdf2")
			if iris < 0.28:
				return Color("160f1b")
			if iris < 0.62:
				return Color("583a55").darkened(0.4 * iris)
			return Color("422836") if e > 0.75 else Color("edd9cf")
		if lv < 0.5:
			# Pip's own eye, almost: a black oval... with a second glint, and a hint of an iris.
			if Vector2(u + 0.25, ev + 0.3).length() < 0.2 or Vector2(u - 0.2, ev + 0.1).length() < 0.09:
				return Color.WHITE
			return Color("1a1220").lerp(Color("3a2a50"), clampf(1.0 - Vector2(u, ev).length() * 2.0, 0.0, 1.0))
		# Semi-real: wet white, a ringed iris, a pupil, veins creeping in from the corners.
		var ir := Vector2(u, ev * 0.62).length() / 0.42
		if Vector2(u + 0.14, ev + 0.22).length() < 0.1:
			return Color("fbf6f0")
		if ir < 0.45:
			return Color("080506")
		if ir < 1.0:
			var spoke := 0.5 + 0.5 * sin(atan2(ev, u) * 23.0)
			return Color("5a6b3a").lerp(Color("2f2212"), ir * 0.7 + spoke * 0.2).darkened(0.25 if ir > 0.86 else 0.0)
		var white := Color("ece4dc").darkened(e * 0.25)
		if absf(sin(u * 17.0 + ev * 9.0 + i)) < 0.06 + e * 0.1 and e > 0.45:
			white = white.lerp(Color("b5303a"), 0.7)  # veins
		if lv > 0.6 and ev < -0.55 and fposmod(u * 9.0, 1.0) < 0.3:
			return Color("1a1210")  # lashes
		return white
	if PARTS[i][0] == "mouth" and lv < 0.5:
		return Color("1a1220") if absf(v) < 0.1 and absf(u) < 0.6 else skin  # _
	if PARTS[i][0] == "mouth":
		var lip := absf(v) < 0.42 - u * u * 0.3
		if not lip:
			return skin
		if absf(v) < 0.06:
			return Color("1c0608")
		if lv > 0.85 and absf(v) < 0.14 and fposmod(u * 6.0, 1.0) > 0.12:
			return Color("e3d8c2")  # teeth
		return Color("d06a86").lerp(Color("9c4c56"), lv).darkened(absf(v) * 0.4)
	return skin


## arc (crack only): how much of the way round the split has run, 0..1, outward from angle a0
## in both directions (like paper tearing round a shape from where it was pinched).
static func paint_part(im: Image, i: int, age: int, grow := 1.0, crack := false, lv := -1.0, arc := 1.0, a0 := 0.0) -> void:
	if age == 0 and not crack and grow >= 1.0:
		PipWound.onto(im, i, PARTS[i])  # what is under it
		return
	var w := im.get_width()
	var h := im.get_height()
	var rng := RandomNumberGenerator.new()
	var p: Array = PARTS[i]
	var c: Vector2 = p[1] * Vector2(w, h)
	var r: float = p[2] * w * 1.3 * grow
	rng.seed = 77 + i
	var edge := []
	for v in 12:
		edge.append(rng.randf_range(0.75, 1.15))
	var ang := rng.randf_range(0.0, PI)
	for y in range(int(c.y - r * 1.3), int(c.y + r * 1.3) + 1):
		for x in range(int(c.x - r * 1.3), int(c.x + r * 1.3) + 1):
			if x < 0 or y < 0 or x >= w or y >= h or im.get_pixel(x, y).a < 0.5:
				continue
			var d := Vector2(x, y) - c
			var a := fposmod(atan2(d.y, d.x), TAU) / TAU * 12.0
			var rr: float = lerpf(edge[int(a) % 12], edge[(int(a) + 1) % 12], a - floorf(a)) * r
			var e := d.length() / rr
			if e > 1.0:
				continue
			# Raw muscle: dark red, with fibres running one way, and wet glints.
			var fib := 0.5 + 0.5 * sin((d.x * cos(ang) + d.y * sin(ang)) * 6.0 / maxf(1.0, w / 68.0))
			var col := Color("5e0910").lerp(Color("b02a36"), fib * 0.8)
			if rng.randf() < 0.04:
				col = Color("e8a8a8")
			if e > 0.82:
				col = Color("33040a")  # the torn edge
			if p[3] and e < 0.5:
				col = Color("0d0103")  # the socket
			if crack:
				# Not off yet: the skin is still there. Just a split, running round it, opening.
				var da := absf(wrapf(atan2(d.y, d.x) - a0, -PI, PI))
				if da > arc * PI:
					continue
				# Thick where it started (it's been pulled open there), thin at the running end.
				var open_k := 1.0 - da / maxf(0.01, arc * PI)
				if e > 0.9 - open_k * 0.16:
					im.set_pixel(x, y, Color("1a0206") if e > 0.95 - open_k * 0.08 else Color("6a0a14").lerp(Color("a01828"), rng.randf() * 0.4))
				continue
			if age >= 1:
				# Healed. The new part is just THERE: no seam, no blood, like it always was. The
				# next step of her, sitting in her face as if it grew there. (That's the wrong part.)
				col = _new_part(i, d, rr, rng, lv)
				if e > 0.8:
					col = im.get_pixel(x, y).lerp(col, (1.0 - e) / 0.2)  # it blends in
			im.set_pixel(x, y, col)
	if crack or age >= 1:
		return  # (healed: nothing runs from it)
	# Drips: from the bottom of every wound, down over the face.
	for k in 2 + age % 2:
		var x0 := int(c.x + rng.randf_range(-r * 0.5, r * 0.5))
		var ln := int(rng.randf_range(0.15, 0.4) * h)
		for y in range(int(c.y + r * 0.6), mini(h, int(c.y + r * 0.6) + ln)):
			if x0 >= 0 and x0 < w and im.get_pixel(x0, y).a > 0.5:
				var fade := 1.0 - float(y - c.y) / (ln + r)
				im.set_pixel(x0, y, im.get_pixel(x0, y).lerp(Color("6a0a12"), clampf(fade, 0.3, 0.9)))
				if w > 90 and x0 + 1 < w:
					im.set_pixel(x0 + 1, y, im.get_pixel(x0 + 1, y).lerp(Color("6a0a12"), clampf(fade, 0.2, 0.7)))


# ---------- the act ----------

const ASK_PHASE := "I can't wait. I can't. It has to come off. Now. Now now now."
const ASK := ["My face? You want to see my face?", "My face? You keep looking at my face.",
	"My face. ...Okay. Watch.", "Is it my face? Is that what you want?", "My face? I can do my face."]


## Is a part due (the story says so)? / Will Pip do one if you poke it?
func due() -> bool:
	if any_stage:
		return left() and not wrapped() and m.hz.answers.get("wrap_due", []).is_empty()
	if m.clock.enabled and (m.phase!="play" or m.flashes.calm or not m.hz.answers.get("group_photo",false) or not m.hz.meta.has("admitted") or m.clock.data(m.hz.answers,m.legacy_story()).gap>0):
		return false
	if wrapped() or not m.hz.answers.get("wrap_due", []).is_empty():
		return false  # it's healing (or about to be)
	if m.flashes.calm:
		return false  # a calm run stays calm, with or without the story clock
	var st: int = m.arc_stage() if m.arc else 0
	if m.clock.enabled:
		return m.clock.ready(m) and not m.busy and m.clock.face_due(m.hz.answers,st)
	return st >= FIRST_STAGE and st <= 10 and (int(m.hz.answers.get("rip_stage", 0)) < st or st == 10) and left()


func can_offer() -> bool:
	var st: int = m.arc_stage() if m.arc else 0
	return not busy and m.phase == "play" and _shown() and due() and not m.scene() and (any_stage or Time.get_ticks_msec() - last_t > 90000)


## Pip does the next part. line: what it screams (empty = its own scream). ask: "How do I look?"
## first. The order, every time: it asks; then the
## skin of the next part splits all the way round, a paw takes hold, and pulls it off, slowly,
## where you can see it. The piece falls. Then the scream, the blood, the line.
## F9: whatever comes next in what happens to its face, now: a piece comes off, it is wrapped, it is unwrapped, and at last the whole face.
func next_step(to_last := false) -> void:
	if busy or not m.pip_home():
		return
	if to_last:
		m.hz.answers.merge({"wounds": PARTS.size(), "sewn": PARTS.size(), "wrapped": false, "wrap_due": [], "shed": shed() % SHEDS}, true)
		m._rebuild_faces()
	if wrapped():
		await _unwrap()
	elif sewn() < wounds():
		m.hz.answers["wrap_due"] = []
		busy = true
		await _wrap_up()
		busy = false
	else:
		any_stage = true
		tear_next()
		any_stage = false


func tear_next(line := "", ask := false, ask_line := "") -> void:
	var i := wounds()
	if busy or not due():
		return  # one per phase. she's done this phase.
	busy = true
	last_t = Time.get_ticks_msec()
	if i >= PARTS.size():
		await _shed()
		return
	if sewn() < i:
		# The last one is still open. It has to heal first, under the bandage; this waits. (There is no sewing any more: the user, 24 December.)
		await _wrap_up()
		busy = false
		return
	var previous_pitch: float = m.sfx.pitch_mul
	m.sfx.pitch_mul = 0.32
	var fault: CanvasLayer = null
	if i == FAULT_AT:
		fault = AllYourFault.new()
		fault.m = m
		add_child(fault)
	_watch()
	var change_stage:int=m.arc_stage() if m.arc else 0
	if ask:
		m.say(ask_line if ask_line != "" else (ASK_PHASE if phase_ask else ASK[i % ASK.size()]), "happy")
		await get_tree().create_timer(clampf(m.bubble_lbl.text.length() / maxf(m.text_speed, 1.0) + 0.18, 0.75, 1.65)).timeout
	var pr: TextureRect = m.pip_rect
	var base := pr.global_position
	var sz := pr.size
	var part: Array = PARTS[i]
	var spot: Vector2 = base + part[1] * sz
	var agony := clampf(i / float(PARTS.size() - 1), 0.0, 1.0)
	var rec := Scream.recorded(agony)
	voice.stream = rec if rec else Scream.make(agony)
	voice.volume_db = lerpf(-6.0, 0.0, agony)
	# The piece that will come off: HER, as she is this phase (this phase's face). It's the same
	# piece the friend ends up wearing: so the friends carry every face she's had.
	var cur := pr.texture.get_image()
	var src: Image = cur.duplicate()
	src.convert(Image.FORMAT_RGBA8)
	var tw_ := src.get_width()
	var c: Vector2 = part[1] * Vector2(tw_, src.get_height())
	var r: float = part[2] * tw_ * 1.3
	var box := Rect2i(int(c.x - r), int(c.y - r), int(r * 2) + 1, int(r * 2) + 1).intersection(Rect2i(0, 0, tw_, src.get_height()))
	var piece := Image.create_empty(box.size.x, box.size.y, false, Image.FORMAT_RGBA8)
	for y in box.size.y:
		for x in box.size.x:
			var q := Vector2(box.position.x + x, box.position.y + y)
			var angle := (q - c).angle()
			var e := q.distance_to(c) / (r * (0.94 + 0.043 * sin(7.0 * angle) + 0.022 * cos(13.0 * angle)))
			if e < 1.0:
				var col := src.get_pixelv(Vector2i(q))
				if e > 0.82:
					col = col.darkened(0.32 * smoothstep(0.82, 1.0, e))
				piece.set_pixel(x, y, col)
	var k_px := sz.x / tw_  # texture pixels -> screen
	# It shudders.
	var px := pr.position.x
	for k in 6:
		pr.position.x = px + randf_range(-1.5, 1.5)
		await get_tree().create_timer(0.05).timeout
	pr.position.x = px
	if not ask:
		await _beat(0.65)
	var paw := TextureRect.new()
	var hand_level := _hand_phase()
	_fit_paw(paw, 1.0, false, hand_level)
	layer.add_child(paw)
	paw.position = base + Vector2(sz.x * 0.5, sz.y + 24)
	_limb(paw)
	var rest := paw.position
	var cheek := base + sz * Vector2(0.71, 0.59) - paw.pivot_offset
	m.say(ITCH_LINE, "worried")
	var rub := paw.create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	rub.tween_property(paw, "position", cheek, 0.33)
	paw.set_meta("pose", "scratch")          # fingertips. The fist comes when there is something to hold
	for pass_id in 3:
		if pass_id == 2:
			rub.tween_callback(func(): m.say("It feels like my face is on fire!", "worried"))
		for stroke in 2 + pass_id:
			rub.tween_property(paw, "position", cheek + Vector2(-3, -4), 0.15 - pass_id * 0.025)
			rub.tween_callback(m.sfx.scratch.bind(false, true))
			rub.tween_property(paw, "position", cheek + Vector2(1, 3), 0.13 - pass_id * 0.02)
			rub.parallel().tween_method(func(v): paw.set_meta("flex", v), 0.0, 0.42 + 0.10 * pass_id, 0.13 - pass_id * 0.02)
			rub.tween_callback(func(): paw.set_meta("flex", 0.08))
		rub.tween_interval(0.32)
	rub.tween_property(paw, "position", rest, 0.36)
	await rub.finished
	m.sfx.kit("air_whoosh", -12.0, false)
	# Like paper. It's pinched at one edge (the side it'll be pulled to), the split runs round from
	# there both ways, and then it's peeled back over the last bit still holding, like a page.
	var dir := Vector2(-1.0 if part[1].x < 0.5 else 1.0, -0.35).normalized()
	var a0 := atan2(dir.y, dir.x)
	var rim := r * k_px * 0.92
	var pinch := spot + dir * rim  # where the paw takes hold (screen)
	var hinge := spot - dir * rim  # the last bit to let go
	_change_pose(paw, dir.x, true, hand_level)
	var tw := paw.create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(paw, "position", pinch - paw.pivot_offset + Vector2(dir.x * 6, 4), 0.48)
	tw.tween_interval(0.15)
	tw.tween_property(paw, "position", pinch - paw.pivot_offset, 0.23)
	if tw.is_running() and is_instance_valid(paw):
		await tw.finished
	elif not tw.is_running():
		# Tween already finished - don't hang waiting on it
		pass
	if not is_instance_valid(paw):
		_release_row()
		if fault:fault.queue_free()
		m.sfx.pitch_mul = previous_pitch
		busy = false
		return
	# Pinch: a little press in, then a tug.
	paw.create_tween().tween_property(paw, "position", paw.position - dir * 1.5, 0.18).set_trans(Tween.TRANS_SINE)
	m.sfx.play("flesh", -20.0)
	await get_tree().create_timer(0.35).timeout
	# The split runs round. Not smoothly: it catches, then goes.
	var before_img := pr.texture.get_image()
	before_img.convert(Image.FORMAT_RGBA8)
	var runs_to := [0.12, 0.2, 0.33, 0.4, 0.55, 0.62, 0.74, 0.85]
	for step in runs_to.size():
		var im2: Image = before_img.duplicate()
		paint_part(im2, i, 0, 1.0, true, -1.0, runs_to[step], a0)
		pr.texture = ImageTexture.create_from_image(im2)
		paw.create_tween().tween_property(paw, "position", pinch - paw.pivot_offset + dir * (0.55 + sin(PI * step / 7.0) * 2.2), 0.13).set_trans(Tween.TRANS_SINE)
		m.sfx.play("paper_tick", -8.0 + step * 0.5)
		if step % 2 == 1:
			drops.append([spot + Vector2(randf_range(-r, r) * k_px, r * k_px * 0.8), Vector2(randf_range(-6, 6), 0.0), randf_range(0.5, 0.9)])
		if step == 3:
			m.say(["Mm.", "Hnn.", "...mm. mm."].pick_random(), "worried")
			pr.texture = ImageTexture.create_from_image(im2)
		await get_tree().create_timer(0.45 if step == 3 else 0.14).timeout  # runs, catches
	await _beat(0.9)  # (it's ready to come off)
	# Now: under it, the wound. Over it, the piece, still held at the hinge, in the paw's pinch...
	m.hz.answers["rip_stage"] = change_stage
	m.hz.answers["wounds"] = i + 1
	m.spiral.signal_change("face")
	m._rebuild_faces()
	var front := ImageTexture.create_from_image(piece)
	var under: Image = piece.duplicate()  # its back: the underside of skin. pale, wet, red-flecked
	for y in under.get_height():
		for x in under.get_width():
			var uc := under.get_pixel(x, y)
			if uc.a > 0.5:
				under.set_pixel(x, y, Color("e7c2c0").lerp(Color("9a2230"), 0.25 + 0.5 * randf() * randf()))
	var back := ImageTexture.create_from_image(under)
	# The rig: folding along the line from the hinge to the pinch, exactly like a page turning.
	var rig := Node2D.new()
	rig.position = hinge
	rig.rotation = a0
	layer.add_child(rig)
	var leaf := TextureRect.new()
	leaf.texture = front
	leaf.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	leaf.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	leaf.stretch_mode = TextureRect.STRETCH_SCALE
	leaf.size = Vector2(box.size) * k_px
	leaf.rotation = -a0
	leaf.position = (base + Vector2(box.position) * k_px - hinge).rotated(-a0)
	rig.add_child(leaf)
	layer.move_child(fx, -1)
	layer.move_child(paw, -1)
	var peel := AudioStreamPlayer.new()
	peel.stream = m.sfx.streams["paper_peel"]
	peel.volume_db = -6.0
	peel.bus = "Fx"
	add_child(peel)
	peel.play()
	var fold := 1.0
	var tt := 0.0
	while fold > -0.6:
		var dt := get_process_delta_time()
		tt += dt
		# it goes in lurches: catch, give, catch
		var speed := 1.42 - 1.31 * exp(-pow((tt - 0.59) / 0.14, 2.0))
		fold = maxf(-0.6, fold - dt * speed)
		rig.scale = Vector2(fold if absf(fold) > 0.04 else 0.04 * signf(fold + 0.0001), 1.0 + (1.0 - absf(fold)) * 0.06)
		leaf.texture = front if fold > 0.0 else back
		var corner: Vector2 = rig.transform * (pinch - hinge).rotated(-a0)
		paw.position = corner - paw.pivot_offset
		if randf() < dt * 4.0:
			drops.append([spot + Vector2(randf_range(-r, r) * k_px, 0), Vector2(randf_range(-10, 10), randf_range(-10, 0)), randf_range(0.5, 1.0)])
		await get_tree().process_frame
	peel.stop()
	peel.queue_free()
	# The hinge goes: one sharp rip, and it's free, in the paw.
	m.sfx.play("paper_snap", 0.0)
	var flap := TextureRect.new()
	flap.texture = back
	flap.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	flap.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	flap.stretch_mode = TextureRect.STRETCH_SCALE
	flap.size = Vector2(box.size) * k_px * Vector2(0.62, 1.0)
	flap.pivot_offset = flap.size * Vector2(0.5, 0.13)
	flap.position = paw.position + paw.pivot_offset - flap.pivot_offset
	flap.rotation = dir.x * 0.25
	layer.add_child(flap)
	rig.queue_free()
	layer.move_child(fx, -1)
	layer.move_child(paw, -1)
	# Off.
	m.sfx.play("flesh", 0.0)
	if fault:
		fault.muffle(voice)
	voice.play()
	_scream_text(line, agony)
	for k in 18 + i * 3:
		drops.append([spot + Vector2(randf_range(-4, 4), randf_range(-3, 3)), Vector2(randf_range(-60, 60), randf_range(-80, 10)), randf_range(0.8, 2.2)])
	m.hz.answers["blood"] = minf(1.0, blood() + 0.05)
	m.hz.answers["flood"] = minf(1.0, flood() + 0.025 * (1 + i / 3))  # more each time; it runs down
	shake = 0.3
	if fault:
		await get_tree().create_timer(AllYourFault.SCREAM).timeout
		fault.play(voice)
		await fault.over
		fault.queue_free()
	# She doesn't throw it away. It's still good. It's still HER. The paw carries it, dripping,
	# down to one of her friends, presses it onto their face, and sews it on. Round and round.
	# The row follows the paw until the selected friend takes over their own motion.
	var fi := _friend_for(i)
	if fi < 0:
		chunks.append([flap, dir * 50.0 + Vector2(0, -40), dir.x * 3.0, 0.0])
		paw.queue_free()
	else:
		await get_tree().create_timer(1.2 if fault else voice.stream.get_length() + 0.35).timeout
		m.say("Oh my. Such beautiful skin. What a waste to throw it away.", "normal")
		await get_tree().create_timer(3.1).timeout
		m.say("You know what? I'll give it to my closest friends.", "happy")
		await get_tree().create_timer(2.9).timeout
		await _beat(1.0)
		# She decides. Holding it up, dripping, she goes along the row and looks at each of them.
		approaching = flap
		var fsz: Vector2 = flap.size * (ic_size() / sz.x) * 1.25
		var looks := ["Hm.", "Not you.", "...", "Hmm. Maybe.", "No."]
		var row := []
		for k in 5:
			if not m.friends.died(k) and m.friend_icons[k].is_visible_in_tree():
				row.append(k)
		for k in row:
			var ick: TextureRect = m.friend_icons[k]
			var over: Vector2 = ick.global_position + Vector2(ick.size.x * 0.5, -10.0)
			var hov := flap.create_tween()
			hov.tween_property(flap, "position", over - flap.size * 0.5 * flap.scale, 0.5).set_trans(Tween.TRANS_SINE)
			hov.parallel().tween_property(paw, "position", over - paw.pivot_offset + flap.pivot_offset - flap.size * 0.5, 0.5).set_trans(Tween.TRANS_SINE)
			if hov.is_running() and is_instance_valid(flap) and is_instance_valid(paw):
				await hov.finished  # (never wait on one that already ended: it hangs forever)
			elif not hov.is_running():
				# Tween already finished - don't hang waiting on it
				pass
			if k != fi:
				m.say(looks[(k + i) % looks.size()], "normal")
			drops.append([flap.position + flap.size * 0.5, Vector2.ZERO, 0.8])
			doing = "deciding"
			await get_tree().create_timer(randf_range(0.38, 0.69)).timeout
			doing = ""
		await _beat(1.3)
		m.say("...%s." % m.FRIENDS[fi]["n"], "happy")  # that one
		await get_tree().create_timer(0.7).timeout
		var ic: TextureRect = m.friend_icons[fi]
		resisting = fi
		ic.position = witnesses[fi][0]
		ic.rotation = 0.0
		var target: Vector2 = ic.global_position + part[1] * ic.size
		var go := flap.create_tween()
		go.tween_property(flap, "position", target - fsz * 0.5, 1.1).set_trans(Tween.TRANS_SINE)
		go.parallel().tween_property(flap, "size", fsz, 1.1)
		go.parallel().tween_property(flap, "scale", Vector2.ONE, 1.1)
		go.parallel().tween_property(flap, "rotation", 0.0, 1.1)
		go.parallel().tween_property(paw, "position", target - paw.pivot_offset + flap.pivot_offset - fsz * 0.5, 1.1).set_trans(Tween.TRANS_SINE)
		for k in 5:  # it drips the whole way
			drops.append([flap.position + flap.size * 0.5, Vector2(0, 0), randf_range(0.6, 1.0)])
			await get_tree().create_timer(0.22).timeout
		if go.is_running() and is_instance_valid(paw):
			await go.finished
		elif not go.is_running():
			# Tween already finished - don't hang waiting on it
			pass
		# They won't hold still. They pull away, whimpering. She needs a hand. Yours.
		var held := await _struggle(fi, ic, target, fsz, paw)
		if not held:
			flap.visible = true
			await _bad_friend(fi, [flap, paw])
	_release_row()
	var was_cut := cut_done
	if fi >= 0:
		cut_done = false
		var skin: Dictionary = m.hz.answers.get("friend_skin", {})
		var mine: Array = skin.get(str(fi), [])
		mine.append(i)
		skin[str(fi)] = mine
		m.hz.answers["friend_skin"] = skin
		m.spiral.signal_change("friend")
		if is_instance_valid(flap):
			flap.queue_free()
		if is_instance_valid(paw):
			paw.queue_free()
		m._rebuild_faces()
	var until: float = game_t + float(5000) / 1000.0
	while voice.playing and game_t < until:
		await get_tree().process_frame
	await get_tree().create_timer(1.0).timeout
	if i >= 2:
		await _beat(1.4)
		await laugh()  # and then it laughs. it can't stop that either.
	if fi >= 0 and not was_cut:
		var who: String = m.FRIENDS[fi]["n"]
		m.say(["There. %s can keep it. Now there's still some of me, even if I go." % who,
			"%s looks like me now. A little. Don't you, %s?" % [who, who],
			"It's okay. %s doesn't mind. %s never minds anything anymore." % [who, who],
			"See? If you can't find me, look at %s. I'll be there." % who,
			"Now everyone has a piece. Everyone's a little bit me. Isn't that nice?",
			"...That's the last of my face. It's all on them now. All of it."][mini(i, 5)], "normal")
		await get_tree().create_timer(3.4).timeout
	m.say(AFTER[i], "normal" if i < 4 else "happy")
	if i == PARTS.size() - 1:
		await get_tree().create_timer(3.5).timeout
		await _everyone_gets_all()
	# (The last one too. It used to stay open for good, and with it his whole face: the user, 24 December.)
	# Now it has to heal. She bandages her whole head, round and round, and stays like that
	# for the rest of the round. Under there, the new piece goes in. Next round: the reveal.
	# When this round is over, she wraps it. (Not now: she plays the rest of it like this.)
	m.hz.answers["wrap_due"] = [m.runs, m.round_n]
	m.sfx.pitch_mul = previous_pitch
	m._save()
	busy = false


## The end of it: one piece each isn't fair. Everyone should have ALL of her. Black. A wet sound.
## Light: one of them is wearing her whole old face. Black. The next. Until they all are, and
## there are five of her looking at you, and one thing in the corner that isn't her anymore.
func _everyone_gets_all() -> void:
	m.say("...Wait. That's not fair. One piece each? Everyone should get ALL of me.", "happy")
	await get_tree().create_timer(3.4).timeout
	await _beat(1.4)
	var full: Array = m.hz.answers.get("friend_full", [])
	var black := ColorRect.new()
	black.color = Color.BLACK
	black.size = Vector2(640, 360)
	black.mouse_filter = Control.MOUSE_FILTER_STOP
	for k in 5:
		if m.friends.died(k) or full.has(k):
			continue
		layer.add_child(black)
		m.sfx.play("flesh", -6.0)
		await get_tree().create_timer(0.5).timeout
		m.sfx.play("squish", -8.0)
		full.append(k)
		m.hz.answers["friend_full"] = full
		m._rebuild_faces()
		await get_tree().create_timer(0.3).timeout
		layer.remove_child(black)
		await get_tree().create_timer(0.9).timeout  # (look at them)
	black.queue_free()
	await _beat(1.6)
	m.say("There. Now there's a whole me on everyone. ...So which one of us is Pip?", "happy")


## The whole face. It feels along the edge for where it begins, takes hold at the temple, and it comes away: the eyes stay where they are and
## look out through the holes until it is off. What is underneath was there all the time.
func _shed() -> void:
	var k := shed()
	var was_pitch: float = m.sfx.pitch_mul
	m.sfx.pitch_mul = 0.32
	_watch()
	m.say(SHED_ASK[k], "happy" if k < 2 else "worried")
	await get_tree().create_timer(2.8).timeout
	var pr: TextureRect = m.pip_rect
	var base := pr.global_position
	var sz := pr.size
	var mid := base + sz * 0.5
	var rim := sz.x * 0.45
	var a0 := PI + 0.62                   # the temple on the outside: so it comes away towards the table, where it can be seen
	var paw := TextureRect.new()
	var hand_level := _hand_phase()
	_fit_paw(paw, -1.0, false, hand_level)
	layer.add_child(paw)
	paw.position = base + Vector2(sz.x * 0.10, sz.y + 40)
	_limb(paw)
	paw.set_meta("pose", "scratch")
	var rest := paw.position
	var feel := paw.create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var along := func(a: float) -> Vector2: return mid + Vector2(cos(a), sin(a)) * rim - paw.pivot_offset
	feel.tween_property(paw, "position", along.call(PI - 1.05), 0.55)
	var from := PI - 1.05
	for to in [PI - 0.62, PI - 0.78, PI - 0.22, PI + 0.18, PI + 0.05, a0]:
		feel.tween_method(func(a): paw.position = along.call(a), from, to, 0.10 + absf(to - from) * 0.75)
		feel.parallel().tween_method(func(v): paw.set_meta("flex", v), 0.10, 0.40, 0.10 + absf(to - from) * 0.75)
		feel.tween_callback(m.sfx.scratch.bind(false, true))
		feel.tween_interval(randf_range(0.10, 0.26))
		from = to
	await feel.finished
	paw.set_meta("flex", 0.0)
	await _beat(0.8)
	_change_pose(paw, -1.0, true, hand_level)
	var dir := Vector2(cos(a0), sin(a0))
	var pinch := mid + dir * rim
	var hinge := mid - dir * rim
	paw.position = pinch - paw.pivot_offset
	m.sfx.play("flesh", -14.0)
	# The edge lets go all the way round, in jerks.
	seam = Node2D.new()
	layer.add_child(seam)
	layer.move_child(seam, paw.get_index())
	var gone := [0.0]
	var rough := []
	for q in 44: rough.append(randf_range(-0.8, 0.8))
	seam.draw.connect(func():
		for side in [-1.0, 1.0]:
			var line := PackedVector2Array()
			for q in 22:
				var u: float = q / 21.0 * gone[0]
				var a: float = a0 + side * u * PI
				line.append(mid + Vector2(cos(a), sin(a)) * (rim + rough[q + (22 if side > 0.0 else 0)]))
				if q > 0:
					var open: float = 1.0 - float(q) / 22.0
					seam.draw_line(line[q - 1], line[q], Color("1a0206"), 0.7 + 1.6 * open * gone[0], true)
					if k < 2: seam.draw_line(line[q - 1], line[q], Color("7a1020", 0.7), 0.4 + 0.5 * open, true))
	for step in [0.14, 0.22, 0.41, 0.47, 0.66, 0.74, 0.93]:
		gone[0] = step
		seam.queue_redraw()
		m.sfx.play("paper_tick", -5.0 + step * 4.0)
		paw.create_tween().tween_property(paw, "position", pinch - paw.pivot_offset + dir * (0.6 + step * 2.2), 0.12).set_trans(Tween.TRANS_SINE)
		if k < 2: drops.append([mid + Vector2(randf_range(-rim, rim) * 0.8, rim * 0.8), Vector2(randf_range(-6, 6), 0.0), randf_range(0.5, 1.0)])
		await get_tree().create_timer(0.42 if step in [0.22, 0.47, 0.74] else 0.13).timeout
	await _beat(1.1)
	# What comes off: the face as it is, with holes where the eyes looked through. Its back is what it looked like from inside.
	var front: Image = pr.texture.get_image().duplicate()
	front.convert(Image.FORMAT_RGBA8)
	var n := front.get_width()
	var back: Image = front.duplicate()
	for y in n:
		for x in n:
			var c := front.get_pixel(x, y)
			if c.a < 0.5: continue
			var hole := false
			for e in [Vector2(0.33, 0.45), Vector2(0.67, 0.45)]:
				hole = hole or ((Vector2(x + 0.5, y + 0.5) / n - e) / Vector2(0.095, 0.070)).length() < 1.0 + 0.10 * sin(x * 1.7 + y)
			if hole:
				front.set_pixel(x, y, Color(0, 0, 0, 0))
				back.set_pixel(x, y, Color(0, 0, 0, 0))
				continue
			var wet := Color("e7c2c0").lerp(Color("9a2230"), 0.22 + 0.5 * randf() * randf()) if k < 2 else Color("2c1c28").lerp(Color("55384a"), randf() * 0.5)
			back.set_pixel(x, y, wet.darkened(0.25 * Vector2(x - n * 0.5, y - n * 0.5).length() / (n * 0.5)))
	var out := ImageTexture.create_from_image(front)
	var inside := ImageTexture.create_from_image(back)
	m.hz.answers["shed"] = k + 1
	m.hz.answers["rip_stage"] = m.arc_stage() if m.arc else 10
	m.spiral.signal_change("face")
	m._rebuild_faces()
	seam.queue_free()
	var rig := Node2D.new()
	rig.position = hinge
	rig.rotation = a0
	layer.add_child(rig)
	var leaf := TextureRect.new()
	leaf.texture = out
	leaf.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	leaf.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	leaf.size = sz
	leaf.rotation = -a0
	leaf.position = (base - hinge).rotated(-a0)
	rig.add_child(leaf)
	layer.move_child(fx, -1)
	layer.move_child(paw, -1)
	var peel := AudioStreamPlayer.new()
	peel.stream = m.sfx.streams["paper_peel"]
	peel.volume_db = -3.0
	peel.pitch_scale = 0.72
	peel.bus = "Fx"
	add_child(peel)
	peel.play()
	var fold := 1.0
	var tt := 0.0
	while fold > -0.72:
		var dt := get_process_delta_time()
		tt += dt
		# It holds twice: at the cheek, and at the mouth
		var speed := 0.74 - 0.68 * exp(-pow((tt - 0.75) / 0.20, 2.0)) - 0.70 * exp(-pow((tt - 1.75) / 0.26, 2.0))
		fold = maxf(-0.72, fold - dt * speed)
		rig.scale = Vector2(fold if absf(fold) > 0.04 else 0.04 * signf(fold + 0.0001), 1.0 + (1.0 - absf(fold)) * 0.05)
		leaf.texture = out if fold > 0.0 else inside
		paw.position = rig.transform * (pinch - hinge).rotated(-a0) - paw.pivot_offset
		if k < 2 and randf() < dt * 9.0:
			drops.append([hinge.lerp(pinch, clampf(fold, 0.0, 1.0)) + Vector2(randf_range(-8, 8), randf_range(-14, 14)), Vector2(randf_range(-10, 10), 0), randf_range(0.5, 1.2)])
		if not peel.playing and fold > -0.3: peel.play()
		await get_tree().process_frame
	peel.queue_free()
	m.sfx.play("paper_snap", 0.0)
	m.sfx.play("flesh", 0.0)
	rig.queue_free()
	var flap := TextureRect.new()
	flap.texture = out
	flap.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	flap.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	flap.size = sz * Vector2(0.80, 0.94)
	flap.pivot_offset = flap.size * Vector2(0.20, 0.12)
	flap.position = paw.position + paw.pivot_offset - flap.pivot_offset
	flap.rotation = -0.55
	layer.add_child(flap)
	layer.move_child(paw, -1)
	shake = 0.3
	if k < 2:
		m.hz.answers["blood"] = minf(1.0, blood() + 0.08)
		m.hz.answers["flood"] = minf(1.0, flood() + 0.05)
		for q in 26: drops.append([mid + Vector2(randf_range(-rim, rim), randf_range(-rim, rim)) * 0.8, Vector2(randf_range(-50, 50), randf_range(-70, 10)), randf_range(0.8, 2.0)])
	# It swings from his hand.
	var hang := flap.create_tween().set_trans(Tween.TRANS_SINE)
	for r in [0.28, -0.20, 0.12, -0.05]: hang.tween_property(flap, "rotation", r, 0.26)
	if k == 1:
		await _beat(2.2)                                   # nothing. Not a sound. Then something in there moves its eyes
	else:
		var rec := Scream.recorded(1.0)
		voice.stream = rec if rec else Scream.make(1.0)
		voice.volume_db = 0.0
		voice.play()
		_scream_text("", 1.0)
		if k == 0:                                         # it screams, and it smiles. This one can't do anything else
			m.pip_expr = "happy"
			pr.texture = m.pip_tex["happy"]
		await get_tree().create_timer(voice.stream.get_length() + 0.3).timeout
	# And he lets it drop. It lies there, face up.
	if is_instance_valid(flap):
		hang.kill()
		chunks.append([flap, Vector2(16, -40), 0.35, 0.0])
	_change_pose(paw, -1.0, false, hand_level)
	paw.create_tween().tween_property(paw, "position", rest, 0.7).set_trans(Tween.TRANS_SINE)
	await get_tree().create_timer(1.3).timeout
	if is_instance_valid(paw): paw.queue_free()
	_release_row()
	if k == 2:
		await _beat(1.2)
		await laugh()
	m.say(SHED_AFTER[k], ["happy", "blank", "sad"][k])
	m.hz.answers["face_rest"] = int(m.hz.answers.get("m013", {}).get("clears", 0))
	m.sfx.pitch_mul = was_pitch
	m._save()
	busy = false


func _wrap_round() -> void:
	busy = true
	await get_tree().create_timer(1.2).timeout
	await _beat(1.0)
	await _wrap_up()
	busy = false


## For one round, it heals: she winds bandage round and round her whole head, top to bottom.
func _wrap_up() -> void:
	m.say(["It has to heal. Don't look till it's healed.", "Wrap it up. One round. Then you can see.", "Shh. It's healing. Play without me looking."][sewn() % 3], "normal")
	var src: Image = m.pip_rect.texture.get_image()
	src.convert(Image.FORMAT_RGBA8)
	wrap_face(src, wounds(), 1.0)
	await _wind(m.pip_rect, ImageTexture.create_from_image(src), false)
	m.hz.answers["wrapped"] = true
	wrap_at = [m.runs, m.round_n]
	m.hz.answers["wrap_at"] = wrap_at
	m.spiral.signal_change("wrap")
	m._save()
	m._rebuild_faces()


## The next round: off it comes. Look. How does it look?
## ...and it's a SHOW. Clunk: a light from above, on her; the rest goes black. Every other sound
## stops. What's left echoes in a huge empty room: the bandage coming off, her voice, and then
## applause. Not much of it. A few pairs of hands, too slow. Then the lights, and it's a game again.
func _unwrap() -> void:
	busy = true
	var lit := _spotlight()
	var prev := _show_audio(true)
	m.sfx.play("slam", -8.0)  # the lamp
	var tw := lit.create_tween()
	tw.tween_method(func(v): lit.material.set_shader_parameter("a", v), 0.0, 0.93, 0.12)
	await get_tree().create_timer(1.6).timeout  # (just the light. nothing.)
	# The unrolling: the bandage comes off from the bottom up, turn by turn. Under it, the new face.
	var pr: TextureRect = m.pip_rect
	var wrapped_tex: Texture2D = pr.texture
	m.hz.answers["wrapped"] = false
	m.hz.answers["sewn"] = wounds()
	m.hz.answers["face_rest"] = int(m.hz.answers.get("m013", {}).get("clears", 0))
	m.spiral.signal_change("heal")
	m._save()  # (it went in while she was wrapped. here it is.)
	m._rebuild_faces()  # pr now shows the healed face; the bandage is drawn over it, and peeled
	await _unroll(pr, wrapped_tex)
	m.sfx.play("squish", -12.0)
	await get_tree().create_timer(0.9).timeout
	var line: String = ["...Okay. You can look now. How do I look?", "It healed. It healed into this. Do you like it?", "Ta-da. ...Is it better? Say it's better."][sewn() % 3]
	lit.set_meta("line", line)
	lit.get_node("Line").queue_redraw()
	var stars := _stars(lit, pr)
	m.sfx.kit("unlock", -15.0, false)
	for k in mini(18, line.length() / 2):
		m.sfx.play("blip", -6.0)
		await get_tree().create_timer(0.07).timeout
	await get_tree().create_timer(3.2).timeout
	var sf := stars.create_tween()
	sf.tween_property(stars, "modulate:a", 0.0, 0.6)
	if sf.is_running() and is_instance_valid(stars):
		await sf.finished
	elif not sf.is_running():
		# Tween already finished - don't hang waiting on it
		pass
	stars.queue_free()
	var out := lit.create_tween()
	out.tween_method(func(v): lit.material.set_shader_parameter("a", v), 0.93, 0.0, 0.5)
	if out.is_running() and is_instance_valid(lit):
		await out.finished  # (never wait on one that already ended: it hangs forever)
	elif not out.is_running():
		# Tween already finished - don't hang waiting on it
		pass
	lit.queue_free()
	_show_audio(false, prev)
	# (She said it already, in the light. Now just the after.)
	m.say(["...Well?", "It sparkled. Did you see it sparkle?", "...You didn't say it."][sewn() % 3], "happy")
	busy = false


## Wind and unwind precisely the same nine overlapping turns. The moving edge
## follows the painted curvature. The base expression stays underneath throughout.
func _unroll(pr: TextureRect, wrapped_tex: Texture2D) -> void:
	await _wind(pr, wrapped_tex, true)


func _wind(pr: TextureRect, tex: Texture2D, reverse: bool) -> void:
	var over := TextureRect.new()
	over.texture = tex
	over.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	over.size = pr.size
	over.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shader := Shader.new()
	shader.code = """shader_type canvas_item;
uniform float cut;
void fragment(){
	float x = UV.x - 0.5;
	float v = UV.y + x * 0.14 + x * x * 0.16;
	float front = cut - v;
	vec4 cloth = texture(TEXTURE, UV);
	cloth.a *= smoothstep(-0.004, 0.004, front);
	cloth.rgb *= 1.0 - 0.22 * (1.0 - smoothstep(0.0, 0.019, front));
	COLOR = cloth;
}"""
	var mat := ShaderMaterial.new()
	mat.shader = shader
	over.material = mat
	pr.add_child(over)
	var start := 1.12 if reverse else -0.12
	var finish := -0.12 if reverse else 1.12
	mat.set_shader_parameter("cut", start)
	var tw := over.create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_method(func(value: float): mat.set_shader_parameter("cut", value), start, finish, 3.8 if reverse else 2.75)
	for delay in [0.25, 1.23, 2.1]:
		tw.parallel().tween_callback(func(): m.sfx.kit("paper_open", -19.0, false)).set_delay(delay)
	await tw.finished
	if not reverse:
		pr.texture = tex
	over.queue_free()


## Stars: twinkling all round her, in the light. Little four-pointed sparkles that circle slowly,
## each blinking on its own beat, bigger and smaller. (It's a show.)
func _stars(lit: Control, pr: TextureRect) -> Control:
	var c := Control.new()
	c.size = Vector2(640, 360)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lit.add_child(c)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7 + sewn()
	var st := []
	for k in 14:
		st.append({"a": TAU * k / 14.0 + rng.randf_range(-0.2, 0.2), "r": rng.randf_range(0.62, 1.05),
			"sz": rng.randf_range(5.0, 10.0), "ph": rng.randf() * TAU, "sp": rng.randf_range(2.0, 4.5),
			"col": [Color("fff3b0"), Color("ffffff"), Color("ffd6f0"), Color("c8f0ff")][k % 4]})
	c.set_meta("t", 0.0)
	c.draw.connect(func():
		var t: float = c.get_meta("t")
		var ctr: Vector2 = pr.global_position + pr.size * 0.5 - c.global_position
		var R: float = pr.size.x * 0.95
		for s0 in st:
			var a: float = s0["a"] + t * 0.35
			var p := ctr + Vector2(cos(a), sin(a) * 0.85) * R * float(s0["r"])
			var tw := 0.5 + 0.5 * sin(t * float(s0["sp"]) + float(s0["ph"]))
			var z: float = float(s0["sz"]) * (0.35 + tw * 0.9) * clampf(t * 2.0, 0.0, 1.0)
			var col: Color = s0["col"]
			c.draw_circle(p, z * 1.4, Color(col.r, col.g, col.b, 0.12 * tw))
			var star := PackedVector2Array()
			for k2 in 8:
				var rr := z if k2 % 2 == 0 else z * 0.22
				var aa := TAU * k2 / 8.0 + t * 0.6
				star.append(p + Vector2(cos(aa), sin(aa)) * rr)
			c.draw_colored_polygon(star, Color(col.r, col.g, col.b, 0.55 + 0.45 * tw)))
	var tw2 := c.create_tween()
	tw2.tween_method(func(v: float): c.set_meta("t", v); c.queue_redraw(), 0.0, 6.0, 6.0)
	return c


## The spotlight: black, except a cone of light from the top onto Pip. Her line, in it, echoing.
func _spotlight() -> ColorRect:
	var lit := ColorRect.new()
	lit.size = Vector2(640, 360)
	lit.mouse_filter = Control.MOUSE_FILTER_STOP  # (nothing else to do now. watch.)
	var sh := Shader.new()
	sh.code = """shader_type canvas_item;
uniform vec2 c = vec2(46.0, 46.0);
uniform float r = 40.0;
uniform float a = 0.0;
void fragment() {
	vec2 p = UV * vec2(640.0, 360.0);
	float halfw = mix(r * 0.3, r * 1.05, clamp(p.y / c.y, 0.0, 1.0));
	float cone = smoothstep(halfw, halfw * 0.75, abs(p.x - c.x)) * smoothstep(c.y + r * 0.9, c.y + r * 0.5, p.y);
	float pool = smoothstep(r * 1.25, r * 0.85, length((p - c) * vec2(1.0, 1.25)));
	float light = max(cone * 0.75, pool);
	float dust = fract(sin(dot(floor(p / 2.0), vec2(12.9898, 78.233)) + TIME) * 43758.5) * 0.06 * cone;
	COLOR = vec4(vec3(1.0, 0.95, 0.8) * light * 0.12 + dust, a * (1.0 - light * 0.97));
}"""
	var mat := ShaderMaterial.new()
	mat.shader = sh
	var pr: TextureRect = m.pip_rect
	mat.set_shader_parameter("c", pr.global_position + pr.size * 0.5)
	mat.set_shader_parameter("r", pr.size.x * 0.75)
	lit.material = mat
	layer.add_child(lit)  # over the blood too: in the dark you can't see it
	var txt := Control.new()  # her line goes on its own layer (the light's shader would hide it)
	txt.size = Vector2(640, 360)
	txt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	txt.name = "Line"
	lit.add_child(txt)
	txt.draw.connect(_spot_text.bind(lit, txt))
	return lit


func _spot_text(lit: ColorRect, txt: Control) -> void:
	if not lit.has_meta("line"):
		return
	var f: Font = m.bubble_lbl.get_theme_font("font")  # her own font, the bubble's
	var line: String = lit.get_meta("line")
	for k in range(4, -1, -1):  # it echoes: fainter copies, drifting away
		var col := Color(0.95, 0.9, 0.85, 0.9 if k == 0 else 0.22 / k)
		txt.draw_string(f, Vector2(140 + k * 9, 200 + k * 5), line, HORIZONTAL_ALIGNMENT_LEFT, 460, 16, col)


## Everything off except "Show": a vast room with long echoes. Returns what to put back.
func _show_audio(on: bool, prev := {}) -> Dictionary:
	var sb := AudioServer.get_bus_index("Show")
	if sb == -1:
		AudioServer.add_bus()
		sb = AudioServer.bus_count - 1
		AudioServer.set_bus_name(sb, "Show")
		var verb := AudioEffectReverb.new()
		verb.room_size = 0.95
		verb.damping = 0.2
		verb.wet = 0.55
		verb.dry = 0.8
		verb.predelay_msec = 90.0
		AudioServer.add_bus_effect(sb, verb)
		var echo := AudioEffectDelay.new()
		echo.tap1_delay_ms = 420.0
		echo.tap1_level_db = -7.0
		echo.tap2_delay_ms = 860.0
		echo.tap2_level_db = -12.0
		echo.feedback_active = true
		echo.feedback_delay_ms = 1300.0
		echo.feedback_level_db = -14.0
		AudioServer.add_bus_effect(sb, echo)
	var out := {}
	for b in ["Music", "Room"]:
		var i := AudioServer.get_bus_index(b)
		if i != -1:
			if on:
				out[b] = AudioServer.is_bus_mute(i)
				AudioServer.set_bus_mute(i, true)
			else:
				AudioServer.set_bus_mute(i, bool(prev.get(b, false)))
	for b in ["Fx", "Voice"]:
		var i := AudioServer.get_bus_index(b)
		if i != -1:
			if on:
				out["send_" + b] = AudioServer.get_bus_send(i)
				AudioServer.set_bus_send(i, "Show")
			else:
				AudioServer.set_bus_send(i, prev.get("send_" + b, "Master"))
	return out


## A few people clapping in an empty hall. Not in time with each other. It thins out, and the
## last one keeps going a little too long.
## A beat. Everything stops for it: the song sags and dies like a tape pulled out of the
## machine, Pip freezes, nothing moves... then it comes back. Bent. A bit more every time.
func _beat(hold := 1.1) -> void:
	var s = m.sfx
	var pr: TextureRect = m.pip_rect
	var beat_pitch: float = s.pitch_mul
	var tw := create_tween()
	tw.tween_property(s, "pitch_mul", 0.25, 0.45).set_ease(Tween.EASE_IN)
	if tw.is_running():
		await tw.finished  # (never wait on one that already ended: it hangs forever)
	elif not tw.is_running():
		# Tween already finished - don't hang waiting on it
		pass
	s.music.stream_paused = true
	var froze := pr.position
	var until: float = game_t + float(int(hold * 1000.0)) / 1000.0
	while game_t < until:
		pr.position = froze  # (not even breathing)
		await get_tree().process_frame
	m.hz.answers["warp"] = minf(1.0, float(m.hz.answers.get("warp", 0.0)) + 0.04)
	s.warp = float(m.hz.answers["warp"])
	s.music.stream_paused = s.music_vol <= 0.001
	if beat_pitch < 0.5:
		s.pitch_mul = beat_pitch
		return
	var back := create_tween()
	back.tween_property(s, "pitch_mul", 1.0, 0.6).set_ease(Tween.EASE_OUT)
	if back.is_running():
		await back.finished  # (never wait on one that already ended: it hangs forever)
	elif not back.is_running():
		# Tween already finished - don't hang waiting on it
		pass


## Hysterical laughter. Every "ha" jolts the whole screen.
func laugh() -> void:
	var made: Array = Scream.laugh(1000 + wounds() * 17, clampf(wounds() / 9.0, 0.0, 1.0))
	voice.stream = made[0]
	voice.volume_db = 0.0
	laugh_hits = made[1].duplicate()
	ha_shown = 0
	laugh_faces = [_laugh_face(0.75), _laugh_face(1.0)]
	m.pip_rect.pivot_offset = m.pip_rect.size * Vector2(0.5, 0.9)
	laugh_t = 0.0
	voice.play()
	# Not one voice. A second one laughs with her, a hair out of step and out of tune; and a low
	# one under both, like something much bigger laughing from inside her.
	for spec in [[1.035, 0.06, -5.0], [0.5, 0.0, -7.0]]:
		var dbl := AudioStreamPlayer.new()
		add_child(dbl)
		dbl.stream = made[0]
		dbl.pitch_scale = spec[0]
		dbl.volume_db = spec[2]
		dbl.bus = voice.bus
		get_tree().create_timer(0.01 + spec[1]).timeout.connect(dbl.play)
		dbl.finished.connect(dbl.queue_free)
	m.bubble_lbl.add_theme_color_override("font_color", Color("b3122a"))
	# ...and under it, a scream that comes up through the laugh. The laugh doesn't stop for it.
	var under := AudioStreamPlayer.new()
	add_child(under)
	var ag := clampf(wounds() / 9.0, 0.0, 1.0)
	under.stream = Scream.make(ag, 300 + wounds(), maxf(0.0, ag - 0.5) * 2.0)
	under.volume_db = -9.0
	get_tree().create_timer(voice.stream.get_length() * 0.3).timeout.connect(under.play)
	under.finished.connect(under.queue_free)
	m.say("HA", "happy")
	var until: float = game_t + float(int(voice.stream.get_length() * 1000.0) + 300) / 1000.0
	while game_t < until:
		await get_tree().process_frame
	laugh_t = -1.0
	get_viewport().global_canvas_transform = Transform2D()
	m.pip_rect.scale = Vector2.ONE
	m.pip_rect.rotation = 0.0
	m._rebuild_faces()
	m.bubble_lbl.remove_theme_color_override("font_color")


## The grin opens from the same two corners. Keep her current eyes fixed.
func _laugh_face(open: float) -> ImageTexture:
	var im: Image = m.pip_tex["normal"].get_image()
	im.convert(Image.FORMAT_RGBA8)
	var w := im.get_width()
	var h := im.get_height()
	for x in range(int(w * 0.22), int(w * 0.78)):
		var u := (float(x) / w - 0.5) / 0.28
		var span := maxf(0.0, 1.0 - u * u)
		var top := (0.585 + span * 0.084 + 0.018 * u + 0.006 * sin(13 * u)) * h
		var depth := (0.009 + span * (0.04 + 0.118 * open)) * h
		for y in range(int(top), ceili(top + depth)):
			if im.get_pixel(x, y).a < 0.5:
				continue
			var f := (y - top) / depth
			var col := Color("10060e")
			if f < 0.055 or f > 0.9:
				col = Color("54162a")
			elif f > 0.65:
				col = col.lerp(Color("481021"), (f - 0.65) * 2.8)
			im.set_pixel(x, y, col)
	return ImageTexture.create_from_image(im)


func _scream_text(line: String, agony: float) -> void:
	var red := Color("e0607a").lerp(Color("7a0010"), agony)
	m.bubble_lbl.add_theme_color_override("font_color", red)
	if line == "":
		if agony < 0.2:
			line = "Ow! Owie! Ow ow ow!"
		elif agony < 0.6:
			line = "AAAAAAAAAAAAA- AAAAAAAAAAAAAAAAAAAAAAAAA"
		else:
			line = "AAAAAAAAAGH- GHHHHH. AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA. h- hhh. hhhh."
	m.say(line, "worried")
	get_tree().create_timer(voice.stream.get_length() + 0.3).timeout.connect(_uncolor)


func _uncolor() -> void:
	m.bubble_lbl.remove_theme_color_override("font_color")


# Only active table time counts. Progress speeds up the habit gradually.
func _itch_gap() -> float:
	var pressure := maxf(0.0, m.round_n - 1) * 0.105 + itch_clock / 480.0
	pressure += 0.12 * maxf(0, m.arc_stage() - 1) + 0.16 * mini(2, wounds())
	if due():
		return 15.0 + 25.0 * exp(-pressure)
	return 34.0 + 65.0 * exp(-pressure)


func _itch_line() -> String:
	if itch_wrapped:
		return "It's still itchy under here." if itch_count % 2 else "I can't reach it through this thing."
	if itch_count == 1:
		return ITCH_LINE
	if itch_count == 2:
		return "That same spot again. I can't concentrate."
	return ["It won't stop. Just give me a second.", "I KNOW it's my turn. I'm trying.", "Please. Just one quiet minute."][itch_count % 3]


func _built_up() -> bool:
	return itch_count >= 2 and itch_elapsed < 0.0 and itch_rest <= 0.0 and not m.busy


func _stop_itch() -> void:
	itch_elapsed = -1.0
	if is_instance_valid(itch_paw):
		itch_paw.hide()


func _itch_tick(dt: float) -> void:
	if m.touch and not m.touch.now.is_empty():
		_stop_itch()
		return
	if busy or m.busy or m.phase != "play" or not _shown() or m.scene() or m.staring or not m.pip_rect.is_visible_in_tree():
		if itch_elapsed >= 0.0:
			_stop_itch()
			itch_progress = 0.0
		return
	itch_clock += dt
	itch_rest = maxf(0.0, itch_rest - dt)
	if itch_wrapped != wrapped():
		_stop_itch()
		itch_wrapped = wrapped()
		itch_progress = 0.0
		itch_wait = 1.0
	if itch_elapsed < 0.0:
		itch_progress += dt / _itch_gap()
		if next_at < 9999.0:
			m.hz.answers["itch_stage"] = m.arc_stage()
			m.hz.answers["itch_progress"] = itch_progress
			m.hz.answers["itch_count"] = itch_count
		if itch_progress < itch_wait:
			return
		if not itch_paw:
			itch_paw = TextureRect.new()
			itch_paw.mouse_filter = Control.MOUSE_FILTER_IGNORE
			itch_paw.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			m.pip_rect.add_child(itch_paw)
			_limb(itch_paw)
		itch_side = 1.0 if itch_rng.randf() < 0.63 else -1.0
		itch_level = _hand_phase()
		itch_grip = false
		_fit_paw(itch_paw, itch_side, false, itch_level)
		itch_count += 1
		itch_strokes = 2 if itch_wrapped else mini(4, 1 + itch_count)
		itch_rest = 13.0
		itch_elapsed = 0.0
		itch_progress = 0.0
		itch_wait = itch_rng.randf_range(0.92, 1.08)
		if next_at < 9999.0:
			m.hz.answers["itch_progress"] = 0.0
			m.hz.answers["itch_count"] = itch_count
		itch_paw.show()
		m.say(_itch_line(), "worried")
	itch_elapsed += dt
	var t := itch_elapsed
	var stroke := 0.54
	var contact := 2.34 if itch_wrapped else itch_strokes * stroke
	var reach := smoothstep(0.0, 0.38, t) - smoothstep(contact + 0.62, contact + 1.04, t)
	var local := clampf(t - 0.44, 0.0, contact)
	var offset := Vector2.ZERO
	# Nobody scratches with a fist: the fingertips do it, harder every time. Only the gauze is taken hold of.
	var grip := itch_wrapped and t >= 0.39 and t < contact + 0.55
	if grip != itch_grip or itch_level != _hand_phase():
		itch_level = _hand_phase()
		itch_grip = grip
		_fit_paw(itch_paw, itch_side, grip, itch_level)
	# Trigger on contact, once per stroke even when frames straddle the cue.
	for j in itch_strokes:
		var cue := 0.44 + (j * 1.38 if itch_wrapped else j * stroke)
		if t - dt < cue and t >= cue:
			m.sfx.scratch(itch_wrapped)
	if itch_wrapped:
		# The first tug stops short. Lift off the gauze, hesitate, then try again.
		local *= 0.5
		var tug := smoothstep(0.0, 0.12, local) - smoothstep(0.27, 0.34, local)
		tug += smoothstep(0.69, 0.81, local) - smoothstep(1.03, 1.14, local)
		var lift := smoothstep(0.3, 0.42, local) - smoothstep(0.51, 0.68, local)
		offset = Vector2(itch_side * lift * 5.0, -tug * (1.6 + 0.34 * sin(local * 48.0)) + lift * 3.0)
		itch_paw.rotation = itch_side * (0.32 * tug - 0.26 * lift)
	else:
		var wave := -cos(TAU * local / stroke) * smoothstep(0.0, 0.1, t - 0.34) * (1.0 - smoothstep(contact - 0.08, contact, local))
		offset = Vector2(itch_side * wave * 1.8, wave * 4.8)
		itch_paw.rotation = itch_side * wave * 0.16
		itch_paw.set_meta("flex", (0.40 + 0.08 * floorf(local / stroke)) * smoothstep(-0.6, 0.8, wave))
	itch_paw.set_meta("pose", "scratch")
	# Roll the wrist toward the cheek.
	itch_paw.rotation += itch_side * (0.82 if grip else -0.68) * reach
	# From behind Pip, out past the edge, and up to the cheek (pip_touch._swing, in Pip's own space).
	var out := Vector2(34 + itch_side * 66, 52)
	var at := Vector2(34 + itch_side * 9, 42).lerp(out, reach).lerp(out.lerp(Vector2(34 + itch_side * 15, 39), reach), reach)
	itch_paw.show_behind_parent = reach < 0.5
	itch_paw.position = at + offset - itch_paw.pivot_offset
	itch_paw.scale = Vector2.ONE
	itch_paw.modulate.a = 1.0
	if t >= contact + 1.04:
		_stop_itch()


# ---------- the blood ----------

func _process(delta: float) -> void:
	game_t += delta
	if watching:
		_watch_tick()
	if not m or not m.hz:
		return
	_limbs(delta)
	var shown := _shown()
	if is_instance_valid(wipe):
		fx.queue_redraw()
		return
	# Mid-run: when it's time, and it's quiet.
	_itch_tick(delta)
	if shown and m.phase == "play" and not busy and (not m.skip_menu or force):
		run_t += delta
		if next_at >= 9999.0 and due():
			next_at = run_t + 3.0
		if due() and run_t >= next_at and _built_up():
			if m.flashes.can_beat() and not m.scene():
				next_at = 9999.0
				tear_next("", phase_ask)
				phase_ask = false
			else:
				next_at = run_t + 3.0
	# Looking at her face (the mouse resting on it), or leaving her alone a long time: she asks.
	if shown and m.phase == "play" and not busy and (not m.skip_menu or force):
		var mp := fx.get_global_mouse_position()
		hover_t = hover_t + delta if m.pip_rect.get_global_rect().has_point(mp) else 0.0
		idle_t += delta
		if hover_t > 2.0 and _built_up() and can_offer():
			hover_t = 0.0
			tear_next("", true, HOW.pick_random())
		elif idle_t > 50.0 and _built_up() and can_offer():
			idle_t = 0.0
			tear_next("", true, IDLE.pick_random())
	# The round she did it in is over: she wraps her head, and stays wrapped all the next round.
	var wd: Array = m.hz.answers.get("wrap_due", [])
	if not wd.is_empty() and not busy and shown and m.phase == "play" and wd != [m.runs, m.round_n] and not m.scene():
		m.hz.answers["wrap_due"] = []
		_wrap_round()
	# That round over too: off it comes. The reveal.
	elif wrapped() and not busy and shown and m.phase == "play" and (wrap_at.is_empty() or wrap_at != [m.runs, m.round_n]) and not m.scene():
		_unwrap()
	# It drips. All the time now. Faster the more it has done.
	var n := wounds() - sewn()  # only what's still open bleeds
	if shown and n > 0 and not busy:
		drip_t -= delta
		if drip_t <= 0.0:
			drip_t = randf_range(2.4, 4.5) / (0.6 + n * 0.35)
			var chin: Vector2 = m.pip_rect.global_position + Vector2(m.pip_rect.size.x * randf_range(0.4, 0.6), m.pip_rect.size.y * 0.93)
			drops.append([chin, Vector2(randf_range(-4, 4), 0.0), randf_range(0.9, 1.6)])
	_physics_blood(delta)
	_flood(delta)
	m.sfx.warp = 0.0 if (m.arc and m.arc.false_normal > 0.0) else float(m.hz.answers.get("warp", 0.0))
	# The pieces that came off: they fall, they land, they stay a while.
	for ch in chunks:
		var node: Control = ch[0]
		if not is_instance_valid(node):
			ch[3] = 999.0
			continue
		if ch[3] <= 0.0:
			ch[1].y += 520.0 * delta
			node.position += ch[1] * delta
			node.rotation += ch[2] * delta
			var bottom := node.position.y + node.size.y * 0.7
			var ground := _floor() if node.position.x < m.pip_rect.global_position.x + 70.0 and bottom < _floor() + 8.0 else _surface(node.position.x + node.size.x * 0.5)
			if bottom >= ground and ch[1].y > 0.0:
				ch[3] = 0.001  # landed: a wet slap
				m.sfx.play("squish", -8.0)
				_kick(node.position.x + node.size.x * 0.5, 6.0)
				for k in 5:
					drops.append([node.position + node.size * 0.5, Vector2(randf_range(-40, 40), randf_range(-60, -20)), randf_range(0.4, 0.9), true])
		else:
			ch[3] += delta
			if ch[3] > 25.0:
				node.modulate.a = maxf(0.0, node.modulate.a - delta * 0.3)
	for ch in chunks:
		if ch[3] > 28.0 and is_instance_valid(ch[0]):
			ch[0].queue_free()
	chunks = chunks.filter(func(ch): return ch[3] <= 28.0)
	# The laugh: a jolt on every "ha", harder as it goes; the WHOLE screen (every layer) shakes.
	if laugh_t >= 0.0:
		laugh_t += delta
		while not laugh_hits.is_empty() and laugh_hits[0] <= laugh_t:
			laugh_hits.pop_front()
			jolt = 4.0 + minf(8.0, laugh_t * 1.6)
			ha_shown += 1
			m.pip_rect.texture = laugh_faces[ha_shown % 2]  # mouth wide open. wider.
			squash = 1.0
			zoom = 0.035 + minf(0.05, laugh_t * 0.006)  # every "HA" punches in
			m.bubble_lbl.text = m.bubble_lbl.text + (" HA" if ha_shown % 7 != 0 else "\nHA") if m.bubble_lbl.text.length() < 260 else m.bubble_lbl.text
		jolt = maxf(0.0, jolt - delta * 30.0)
		if jolt > 2.5:
			_kick(randf_range(BOARD.position.x, BOARD.end.x), jolt * 0.6)  # it sloshes
		var amp := jolt + 0.8
		zoom = maxf(0.0, zoom - delta * 0.25)
		# Her body: thrown back on every HA, squashed, rocking side to side; it doesn't settle.
		squash = maxf(0.0, squash - delta * 7.0)
		var pr: TextureRect = m.pip_rect
		pr.scale = Vector2(1.0 + squash * 0.1, 1.0 - squash * 0.12)
		pr.rotation = sin(laugh_t * 9.0) * 0.08 + (squash * -0.12 if ha_shown % 2 == 0 else squash * 0.12)
		var sc := 1.0 + zoom
		var piv := Vector2(46, 46)  # it pushes in on HER
		var off := piv - piv * sc + Vector2(randf_range(-amp, amp), randf_range(-amp, amp))
		get_viewport().global_canvas_transform = Transform2D(randf_range(-0.005, 0.005) * jolt, Vector2(sc, sc), 0.0, off)
	if shake > 0.0:
		shake -= delta
		m.stage.position = Vector2(randf_range(-2, 2), randf_range(-2, 2)) if shake > 0.0 else Vector2.ZERO
	fx.visible = shown
	fx.queue_redraw()


## Where the blood lands: the wooden rim of the board, below Pip and her glow bar. (Fixed: Pip
## bobs; the table doesn't.)
func _floor() -> float:
	return BOARD.position.y - 6.0


## Real-ish blood: drops fall under gravity, stretch as they fall, burst into droplets when they
## land. Where they land, the pool grows (blobs that merge). Where it's deep enough, it spills
## over and runs down: slow, thick, slowing more, stopping, leaving a trail with a bead at the end.
func _physics_blood(delta: float) -> void:
	var fy := _floor()
	if pool.is_empty() and blood() > 0.0 and wounds() > 0:
		_seed_pool(fy)
	for d in drops:
		d[1].y += 520.0 * delta
		d[1].x *= 1.0 - 1.5 * delta
		d[0] += d[1] * delta
		if d[0].y >= fy and d[1].y > 0.0:
			d[2] = -absf(d[2])  # landed
			_land(d[0].x, absf(d[2]), d[1].y, fy, d.size() > 3)
		else:
			for part in _parts():  # it landed on something on the way down
				if part[2] >= 0 and part[1].has_point(d[0]) and d[1].y > 0.0:
					_mark(part[2], part[1], d[0], absf(d[2]) * 1.4, randi())
					d[2] = -1.0
	drops = drops.filter(func(d): return d[2] > 0.0)
	# Over the bottom edge of the board, off the table: drips gather, let go, fall away.
	if flood() > 0.02:
		fall_t -= delta * flood()
		if fall_t <= 0.0:
			fall_t = randf_range(0.6, 1.6)
			falls.append([Vector2(randf_range(BOARD.position.x + 4, BOARD.end.x - 4), BOARD.end.y + 6.0), Vector2(0, 5.0), randf_range(0.9, 1.6)])
	for f in falls:
		f[1].y += 520.0 * delta
		f[0] += f[1] * delta
		if f[0].y > 368.0:
			f[2] = -1.0
			_drip_sound(-24.0)
	falls = falls.filter(func(f): return f[2] > 0.0)
	for sp in splats:  # it spreads out fast, then stops
		sp[2] = minf(sp[1], sp[2] + delta * 25.0)
	for r in runs:
		if r[2] <= 0.0:
			continue
		var tr: PackedVector2Array = r[0]
		var p: Vector2 = tr[tr.size() - 1]
		r[2] = maxf(0.0, r[2] * (1.0 - lerpf(0.55, 0.1, blood()) * delta) + randf_range(-3.0, 1.2) * delta * 6.0)  # thick: it slows
		if p.y > BOARD.position.y - 2.0 and p.x > BOARD.position.x and p.x < BOARD.end.x:
			r[2] = maxf(r[2], 7.0 + r[1] * 2.0)  # on the green it doesn't stop: down, all the way
		if r[2] < 1.5 or tr.size() > 420 or p.y > 362.0:
			r[2] = 0.0  # it stops
			continue
		var np := p + Vector2(randf_range(-0.25, 0.25), r[2] * delta)
		if np.distance_to(p) >= 1.0:
			tr.append(np)
			r[0] = tr
			_touch(r, np)
			if tr.size() % 2 == 0:
				for part in _parts():
					if part[2] >= 0 and part[1].has_point(np):
						_mark(part[2], part[1], np, r[1] * 0.7, int(tr[0].x * 131.0 + tr[0].y * 7.0))  # where it ran over the die: there, only
			if np.x > BOARD.position.x and np.x < BOARD.end.x and np.y >= minf(_surface(np.x), BOARD.end.y) - 0.5:
				# It reached the bottom, or the flood. It's part of it now; some goes over the edge.
				r[2] = 0.0
				m.hz.answers["flood"] = minf(1.0, flood() + 0.0035 * r[1])
				_kick(np.x, 2.5)
				_drip_sound(-20.0)
				if flood() < 0.05 or randf() < 0.4:
					falls.append([Vector2(np.x, BOARD.end.y + 6.0), Vector2(0, 10.0), r[1] * 0.9])
	squish_t -= delta
	drip_cool -= delta


func _add_run(at: Vector2, wdt: float, speed: float) -> void:
	runs.append([PackedVector2Array([at]), wdt, speed, {}])


## The things on the screen blood can reach.
func _parts() -> Array:
	var out := []
	for i in m.die_rects.size():
		var d: TextureRect = m.die_rects[i]
		if d.is_visible_in_tree():
			out.append(["die%d" % i, d.get_global_rect(), i])
	for btn in m.stage.find_children("*", "BaseButton", true, false):
		if btn.is_visible_in_tree():
			out.append([str(btn.get_instance_id()), btn.get_global_rect(), -1])
	if m.bubble_lbl.is_visible_in_tree():
		out.append(["bubble", m.bubble_lbl.get_parent().get_global_rect(), -1])
	return out


## The run reached something new: a squelch. If it's a die, it gets on the die.
func _touch(r: Array, at: Vector2) -> void:
	for part in _parts():
		if part[1].has_point(at) and not r[3].has(part[0]):
			r[3][part[0]] = true
			if squish_t <= 0.0:
				squish_t = 0.3
				m.sfx.play("squish", -13.0 + randf_range(-2.0, 2.0))
			r[2] *= 0.7  # it soaks in a little; it keeps going


func _land(x: float, rad: float, speed: float, fy: float, is_splash: bool) -> void:
	# It lands. Every drop makes the pool a little bigger. It doesn't dry.
	m.hz.answers["blood"] = minf(1.0, blood() + 0.002 * rad)
	_drip_sound(-18.0 if speed > 120.0 else -24.0)
	if not is_splash and speed > 120.0 and splats.size() < 120:
		var spat := []
		for k in randi_range(3, 7):
			var ang := randf_range(-PI, 0.0) if randf() < 0.7 else randf_range(0.0, PI)
			spat.append([Vector2(cos(ang), sin(ang)), randf_range(3.0, 4.0 + speed * 0.03), randf_range(0.5, 1.0)])
		splats.append([Vector2(x, fy + randf_range(-0.5, 1.0)), rad * randf_range(1.2, 1.8), 0.2, spat])
	if not is_splash and speed > 120.0:
		for k in randi_range(2, 4):  # it splashes
			drops.append([Vector2(x, fy - 1.0), Vector2(randf_range(-45, 45), randf_range(-75, -25)), randf_range(0.35, 0.8), true])
	var hit := -1
	for i in pool.size():
		if absf(pool[i][0] - x) < pool[i][1] * 1.1:
			hit = i
			break
	if hit >= 0:
		var b: Array = pool[hit]
		b[1] = minf(14.0, sqrt(b[1] * b[1] + rad * rad * 0.9))
		b[0] = lerpf(b[0], x, 0.08)
		if b[1] > 7.0 and runs.size() < 120 and randf() < 0.02 * b[1]:  # it's built up: now it goes over
			_add_run(Vector2(b[0] + randf_range(-b[1], b[1]) * 0.7, fy + b[1] * 0.3), randf_range(0.8, 1.7), randf_range(18.0, 34.0))
	elif pool.size() < 90:
		pool.append([x, rad * 1.2])


## Coming back to it: the pool is already there, as big as it was. (It's kept as one number.)
func _seed_pool(fy: float) -> void:
	var b := blood()
	var cx: float = m.pip_rect.global_position.x + m.pip_rect.size.x * 0.5
	var rng := RandomNumberGenerator.new()
	rng.seed = 4812
	var wdt := 8.0 + b * 110.0
	for k in int(4 + b * 40):
		pool.append([cx + rng.randf_range(-0.5, 0.5) * wdt, rng.randf_range(2.0, 4.0 + b * 7.0)])
	for k in int(b * 14):
		var x := cx + rng.randf_range(-0.45, 0.45) * wdt
		var tr := PackedVector2Array([Vector2(x, fy + 2.0)])
		var ln := rng.randf_range(12.0, 40.0 + b * 160.0)
		var p := Vector2(x, fy + 2.0)
		while p.y < fy + ln:
			p += Vector2(rng.randf_range(-0.25, 0.25), 1.0)
			tr.append(p)
		runs.append([tr, rng.randf_range(0.8, 1.7), 0.0, {}])
	# Where those ran over the dice, the dice are marked.
	var ps := _parts()
	for r in runs:
		var tr: PackedVector2Array = r[0]
		for q in range(0, tr.size(), 2):
			for part in ps:
				if part[2] >= 0 and part[1].has_point(tr[q]):
					_mark(part[2], part[1], tr[q], r[1] * 0.7, int(tr[0].x * 131.0 + tr[0].y * 7.0))


## A drip: the kit's water sounds, slowed right down: thick, heavy, close.
func _drip_sound(vol: float) -> void:
	if drip_streams.is_empty() or drip_cool > 0.0:
		return
	drip_cool = 0.09
	for pl in drip_players:
		if not pl.playing:
			pl.stream = drip_streams.pick_random()
			pl.pitch_scale = randf_range(0.42, 0.62)
			pl.volume_db = vol + randf_range(-3.0, 2.0)
			pl.play()
			return


## She sews it on while they fight it. The needle keeps going: when they jerk away, the stitch
## tears out again and they squeal; it only goes in while they're still. She can't hold them and
## sew. So she asks you: press and hold on them. Held, the stitches go in one after another, the
## thread pulling tight. Wander off (the mouse away from them too long) or never help, and that's
## a no.
func _struggle(fi: int, ic: TextureRect, target: Vector2, fsz: Vector2, paw: Control) -> bool:
	var who: String = m.FRIENDS[fi]["n"]
	var hp: float = ic.position.x
	var squeak := AudioStreamPlayer.new()
	squeak.stream = Scream.make(0.0, 900 + fi)
	squeak.volume_db = -15.0
	add_child(squeak)
	var needle := Line2D.new()
	needle.width = 1.0
	needle.default_color = Color("d8d8e0")
	needle.points = PackedVector2Array([Vector2.ZERO, Vector2(5, -3)])
	var thread := Line2D.new()
	thread.width = 1.0
	thread.default_color = Color("140a10")
	layer.add_child(thread)
	layer.add_child(needle)
	var asked := false
	var stitches := 0
	var hold := 0.0
	var away := 0.0
	var t := 0.0
	var jab := 0.0
	var ok := false
	var pts := PackedVector2Array()
	var thrash := 0.0
	var flinch := 0.0
	var ask_end := INF  # when she's finished asking (you get time to read it, THEN it counts)
	var ever_held := false
	# They fight it. A face screaming, mouth wide; they scream, words; they shove her paw away.
	var calm_tex: Texture2D = ic.texture
	var scream_tex := _scream_icon(fi)
	var shove_t := 0.9
	var yell_t := 0.0
	var protest: String = ["Pip, stop! I want my own face!", "Stop! You promised!", "I said STOP, Pip!", "Stop! Let me go home!", "Stop! I like how I look!"][fi]
	var yells := [protest, "NO! STOP!", "Please listen to me!", "LET GO!"]
	var yell_i := 0
	var paw_home: Vector2 = paw.position
	squeak.bus = "Fx"
	squeak.volume_db = -9.0 + linear_to_db(m.sfx.sfx_vol)
	while t < 40.0:
		var dt := get_process_delta_time()
		t += dt
		jab -= dt
		var over: bool = ic.get_global_rect().grow(6.0).has_point(fx.get_global_mouse_position())
		var pressing := asked and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and over
		if test_hold >= 0:
			pressing = test_hold == 1 and t > 2.0
			over = pressing
		hold = hold + dt if pressing else 0.0
		if pressing:
			ever_held = true
		# "Away" only counts once she's asked and you've had time to read it.
		away = 0.0 if over or t < ask_end else away + dt
		var still := hold > 0.15
		doing = "struggle" if not still else "sewing"
		# Fighting it: thrashing side to side, twisting, scrunching up, flinching at the needle.
		ic.pivot_offset = ic.size * 0.5
		if still:
			ic.texture = calm_tex  # held: pinned; eyes squeezed shut, taking it
			ic.position.x = hp
			ic.position.y = lerpf(ic.position.y, 64.0, 1.0 - exp(-19.0 * dt))
			ic.rotation = lerpf(ic.rotation, 0.0, 1.0 - exp(-19.0 * dt))
			ic.scale = ic.scale.lerp(Vector2.ONE, 1.0 - exp(-19.0 * dt))
		else:
			thrash += dt * 19.0
			ic.texture = scream_tex
			ic.position.x = hp + sin(thrash) * (6.0 + 3.0 * flinch) + 1.5 * sin(thrash * 1.68)
			ic.position.y = 64.0 - 3.0 * absf(sin(thrash * 0.54))
			ic.rotation = sin(thrash * 0.7) * 0.5 + flinch * 0.4
			ic.scale = Vector2(1.0 + flinch * 0.2, 1.0 - flinch * 0.25 - 0.08 * absf(sin(thrash * 1.3)))
			# Shoving: they throw themselves at her paw and knock it away. She comes back.
			shove_t -= dt
			if shove_t <= 0.0:
				shove_t = randf_range(0.7, 1.3)
				var away_dir: Vector2 = (paw.global_position - ic.global_position).normalized()
				paw.position = paw_home + away_dir * randf_range(12.0, 20.0)
				ic.position.x = hp + away_dir.x * 6.0  # (lunging into it)
				m.sfx.play("flesh", -8.0)
				m.sfx.play("die_hit%d" % (randi() % 6), -10.0)  # (it knocks against something)
				shake = maxf(shake, 0.12)
				needle.position += away_dir * 10.0
			paw.position = paw.position.lerp(paw_home, 1.0 - exp(-6.0 * dt))  # she pulls back in
			# Screaming: in words, in the bubble under Pip's.
			yell_t -= dt
			if yell_t <= 0.0:
				yell_t = 2.5 if yell_i == 0 else randf_range(1.2, 1.65)
				m.friend_lbl.text = "%s: \"%s\"" % [who, yells[yell_i % yells.size()]]
				yell_i += 1
				if not squeak.playing:
					squeak.pitch_scale = randf_range(0.95, 1.25)
					squeak.play()
		flinch = maxf(0.0, flinch - dt * 4.0)
		if jab <= 0.0:
			var an := TAU * stitches / 10.0
			var at := target + Vector2(cos(an), sin(an)) * fsz.x * 0.55
			if still:
				# In. Pulled tight.
				jab = 0.13
				stitches += 1
				pts.append(at)
				thread.points = pts
				needle.position = at
				m.sfx.play("blip", -20.0)
				if stitches % 2 == 0:
					m.sfx.play("flesh", -22.0)
				if stitches >= 10:
					ok = true
					break
			else:
				# It tears back out. They squeal. Again.
				jab = 0.32
				flinch = 1.0
				needle.position = at + Vector2(randf_range(-4, 4), randf_range(-4, 4))
				m.sfx.play("flesh", -20.0)
				if not squeak.playing:
					squeak.pitch_scale = randf_range(1.15, 1.45)
					squeak.play()
				if pts.size() > 0 and randf() < 0.5:
					pts.remove_at(pts.size() - 1)  # a stitch rips out
					stitches = maxi(0, stitches - 1)
					thread.points = pts
				drops.append([at, Vector2(0, 0), 0.7])
				if not asked and t > 1.2:
					asked = true
					var ask := "Look how excited %s is for a new look! Click and hold to help." % who
					m.say(ask, "happy", m.friend_lbl.text)
					ask_end = t + ask.length() / maxf(1.0, m.text_speed) + 1.5
		if t > ask_end + 3.0 and not ever_held and away > 3.0:
			break  # she asked. You read it. You didn't come.
		if ever_held and away > 3.0:
			break  # you let go and went somewhere else
		if t > ask_end + 12.0 and not ever_held:
			break  # you never did
		await get_tree().process_frame
	doing = ""
	ic.texture = calm_tex
	ic.position.x = hp
	ic.position.y = 64.0
	ic.rotation = 0.0
	ic.scale = Vector2.ONE
	paw.position = paw_home
	m.friend_lbl.text = ""
	squeak.queue_free()
	needle.queue_free()
	thread.queue_free()
	if ok:
		m.say(["Thank you. Good. Just like that.", "There. See? You're a good friend.", "Mm-hm. All in. You can let go now."][fi % 3], "happy")
	return ok


## Their face, screaming: their own scared face with the mouth torn wide open, tears flying.
func _scream_icon(fi: int) -> Texture2D:
	var im: Image = m.A.face_icon(m.FRIENDS[fi]["c"], false, fi, false, false, Vector2i.ZERO, 0, true).get_image()
	im.convert(Image.FORMAT_RGBA8)
	for y in range(7, 11):
		for x in range(4, 8):
			if (y == 7 or y == 10) and (x == 4 or x == 7):
				continue
			im.set_pixel(x, y, Color("1a0608") if y < 10 else Color("7a1020"))
	im.set_pixel(2, 6, Color("9fd3f2"))
	im.set_pixel(9, 6, Color("9fd3f2"))
	return ImageTexture.create_from_image(im)


## You didn't help. Everything stops: a moment of nothing at all, no sound. Then, for about a
## second, what happened instead: the friend, dead. Then a hard cut: it's done, they're sewn,
## and nobody mentions it.
func _bad_friend(fi: int, hide: Array) -> void:
	staring = true
	m.say("...", "blank")
	await get_tree().create_timer(1.55).timeout
	m.say("You let go. I think %s noticed." % m.FRIENDS[fi]["n"], "normal")
	await get_tree().create_timer(2.0).timeout
	var master := AudioServer.get_bus_index("Master")
	var was_muted := AudioServer.is_bus_mute(master)
	AudioServer.set_bus_mute(master, true)  # silence. all of it.
	await get_tree().create_timer(0.9).timeout
	var top := CanvasLayer.new()
	top.layer = 119
	add_child(top)
	var bg := ColorRect.new()
	bg.color = Color("0c0204")
	bg.size = Vector2(640, 360)
	top.add_child(bg)
	var body := TextureRect.new()
	body.texture = ImageTexture.create_from_image(_dead_friend(fi))
	body.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	body.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	body.size = Vector2(216, 216)
	body.position = Vector2(320, 172) - body.size * 0.5 + Vector2(0, 8)
	body.rotation = 0.12
	body.pivot_offset = body.size * 0.5
	top.add_child(body)
	AudioServer.set_bus_mute(master, was_muted)
	m.sfx.play("flesh", 0.0)  # one wet sound, and that's all
	m.sfx.play("slam", -6.0)
	await get_tree().create_timer(1.1).timeout
	# Hard cut. Black, a breath, then the table: they're sewn. As if it was always like that.
	body.visible = false
	bg.color = Color.BLACK
	for h in hide:
		h.visible = false
	await get_tree().create_timer(0.25).timeout
	cut_done = true  # (it happened in the dark. the paw and the piece go with the black.)
	staring = false
	top.queue_free()
	m._rebuild_faces()


## The friend, dead: their face, grey and slack, eyes gone to X, the jaw hanging open, and where
## her piece was meant to go, the place it was forced on. Blood, pooled under them and run down.
func _dead_friend(fi: int) -> Image:
	var small: Image = m.A.face_icon(m.FRIENDS[fi]["c"], false, fi).get_image()
	small.convert(Image.FORMAT_RGBA8)
	var n := 36
	var im := Image.create_empty(n, n, false, Image.FORMAT_RGBA8)
	im.fill(Color(0, 0, 0, 0))
	# a dark pool spreading out under them first
	var rng := RandomNumberGenerator.new()
	rng.seed = 400 + fi
	for y in n:
		for x in n:
			var d := Vector2((x - 18.0) / 17.0, (y - 30.0) / 6.0).length()
			if d < 1.0 + rng.randf() * 0.15:
				im.set_pixel(x, y, Color("3a0206").lerp(Color("5e0610"), rng.randf() * 0.4))
	# them, three times bigger, drained of colour
	for y in 12:
		for x in 12:
			var c := small.get_pixel(x, y)
			if c.a < 0.5:
				continue
			var g := c.v * 0.55
			var dead := Color(g, g * 0.95, g * 0.98).lerp(c, 0.2)
			for yy in 3:
				for xx in 3:
					if y * 3 + yy + 2 < n:
						im.set_pixel(x * 3 + xx, y * 3 + yy + 2, dead)
	var eye := Color("2a0206")
	for ex in [10, 24]:  # X eyes
		for k in 5:
			im.set_pixel(ex + k, 15 + k, eye)
			im.set_pixel(ex + 4 - k, 15 + k, eye)
	for y in range(25, 33):  # the jaw, hanging open
		for x in range(14, 22):
			if y > 26 or (x > 14 and x < 21):
				im.set_pixel(x, y, Color("120204"))
	# where it was forced on: a ragged hole, half-stitched, torn open again
	for y in n:
		for x in n:
			var d := Vector2(x - 25.0, y - 21.0).length()
			if d < 5.0 + rng.randf() * 1.2:
				im.set_pixel(x, y, Color("6a0810").lerp(Color("2a0004"), d / 6.0))
			elif d < 6.5 and int(atan2(y - 21.0, x - 25.0) * 3.0) % 2 == 0 and im.get_pixel(x, y).a > 0.5:
				im.set_pixel(x, y, Color("140a10"))  # stitches
	# running down from the eyes and the mouth
	for sx in [12, 26, 16, 20]:
		var ln := rng.randi_range(5, 12)
		for k in ln:
			var y := 20 + k if sx in [12, 26] else 32 + k / 3
			if y < n and sx < n:
				im.set_pixel(sx, y, Color("7a0a14"))
	return im


## The stare. Her face as it is now (this stage, this damage), but nothing in it moves: the eyes
## gone huge and black, a single point of light dead centre in each, looking straight out of the
## screen; the mouth a flat line; the light from below. Built for this moment only.
func soul_stare_tex(cold := false) -> Texture2D:
	var ph := RealArt.photo_img("stare_cold" if cold else "stare_haunted")
	if ph:  # the painting (Blender), brought down to pixel art: 96px, a limited palette
		var im: Image = ph.duplicate()
		im.convert(Image.FORMAT_RGBA8)
		im.resize(96, 96, Image.INTERPOLATE_LANCZOS)
		for y in 96:
			for x in 96:
				var c := im.get_pixel(x, y)
				im.set_pixel(x, y, Color(snappedf(c.r, 1.0 / 20.0), snappedf(c.g, 1.0 / 20.0), snappedf(c.b, 1.0 / 20.0), c.a * (1.0 - smoothstep(42.0, 43.5, Vector2(x, y).distance_to(Vector2(47.5, 47.5))))))
		return ImageTexture.create_from_image(im)
	return ImageTexture.create_from_image(stare_portrait(cold))


## Her death stare, painted: 96x96, shown at exactly 2x. Drained to grey-sepia with only a ghost of
## her pink; blocky brush shading lit from the front; head tipped down so she looks UP at you; huge
## pale eyes with a pinprick pupil sunk in black rings and bruised bags; two nostrils she shouldn't
## have; a small mouth turned down. Darkness eats in from every edge.
## cold = the other stare: calm, level, unblinking. Lids low over pale grey-blue eyes, the brow
## flat and heavy, no expression at all in the mouth, lit warm and low from one side.
static func stare_portrait(cold := false) -> Image:
	var n := 96
	var im := Image.create_empty(n, n, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 6161
	var dark := Color("0d0a0d")
	var skin_lo := Color("2a1d1b")
	var skin_hi := Color("dcd3c9").lerp(Color("cf9ea6"), 0.16)  # a ghost of her pink
	var light_at := Vector2(48, 44)
	if cold:
		skin_hi = Color("e2c9b0").lerp(Color("cf9ea6"), 0.12)  # warm, low lamplight
		skin_lo = Color("1e1512")
		light_at = Vector2(30, 56)  # from her right, from below the brow
	var c := Vector2(48, 50)
	var r := 41.0
	# Base: the dark around her, and her, in blocky 3px brush patches, posterized.
	for by in range(0, n, 3):
		for bx in range(0, n, 3):
			var p := Vector2(bx + 1.5, by + 1.5)
			var jit := rng.randf_range(-0.07, 0.07)
			var col: Color
			var d := (p - c).length() / r
			if d > 1.0 + rng.randf() * 0.05:
				var v := clampf(0.06 + 0.05 * (1.0 - p.y / n) + jit * 0.5, 0.0, 1.0)
				col = dark.lerp(Color("2a2430"), v * 3.0)
			else:
				# lit from the front and a little above; falls off hard toward the rim
				var lit := 1.0 - clampf((p - light_at).length() / (50.0 if cold else 44.0), 0.0, 1.0)
				lit = pow(lit, 0.8) + jit
				lit -= smoothstep(0.82, 1.0, d) * 0.55  # the edge sinks into the dark
				lit = clampf(snappedf(lit, 0.16), 0.0, 1.0)  # paint, not gradient
				col = skin_lo.lerp(skin_hi, lit)
			for yy in 3:
				for xx in 3:
					if bx + xx < n and by + yy < n:
						im.set_pixel(bx + xx, by + yy, col)
	# Brush strokes: short diagonal drags of lighter and darker paint across the face.
	for k in 170:
		var p := c + Vector2(rng.randf_range(-36, 36), rng.randf_range(-36, 36))
		if (p - c).length() > r - 3.0:
			continue
		var dir := Vector2(1, rng.randf_range(-0.7, 0.4)).normalized()
		var tone := rng.randf_range(-0.16, 0.14)
		for s in rng.randi_range(4, 9):
			var q := p + dir * s
			var x := int(q.x)
			var y := int(q.y)
			if x < 0 or y < 0 or x >= n or y >= n:
				continue
			var base := im.get_pixel(x, y)
			im.set_pixel(x, y, base.lightened(tone) if tone > 0.0 else base.darkened(-tone))
	# Head tipped down: the brow throws a heavy shadow over the top of the eyes.
	if cold:
		_cold_eyes(im, rng)
	for e in ([] if cold else [Vector2(31, 46), Vector2(65, 46)]):
		_blot(im, e, Vector2(16, 12), Color("120a0a"), 0.95, rng)   # the socket ring, black
		_blot(im, e, Vector2(12, 10), Color("0a0606"), 0.6, rng)
		_blot(im, e + Vector2(0, 9), Vector2(12, 5), Color("3a2420"), 0.55, rng)  # the bags under
		_blot(im, e + Vector2(0, -11), Vector2(15, 4), Color("241918"), 0.6, rng)  # brow shadow
		# The eye: big, pale, round, wet.
		for y in range(-9, 10):
			for x in range(-10, 11):
				var q := Vector2(x / 9.0, y / 8.0).length()
				var px := int(e.x) + x
				var py := int(e.y) + y
				if q <= 1.0:
					var iris := Vector2(x, y + 0.5).length()
					var col := Color("e6e0d2")
					if iris <= 6.0:
						col = Color("f4f0e4")  # the iris, almost white: nothing in there
					if iris > 5.2 and iris <= 6.2:
						col = Color("b8b2a4")  # its rim, faint
					if iris <= 1.6:
						col = Color("060405")  # a pinprick. on you.
					if y <= -7:
						col = Color("1a1210")  # the upper lid, heavy
					im.set_pixel(px, py, col)
		im.set_pixel(int(e.x) + 2, int(e.y) - 2, Color.WHITE)  # one wet glint
		for lash in [-8, -5, -2, 2, 5, 8]:  # a few lashes, clumped
			im.set_pixel(int(e.x) + lash, int(e.y) - 9, Color("120c0c"))
			im.set_pixel(int(e.x) + lash + signi(lash), int(e.y) - 10, Color("120c0c"))
	# A nose she shouldn't have: a light ridge and two dark holes.
	for y in range(52, 62):
		im.set_pixel(48, y, im.get_pixel(48, y).lightened(0.12))
	_blot(im, Vector2(48, 63), Vector2(9, 4), Color("3a2824"), 0.45, rng)
	for nx in [44, 45, 51, 52]:
		im.set_pixel(nx, 63, Color("140c0c"))
		im.set_pixel(nx, 64, Color("1e1412"))
	# The mouth: small, flat, turned down. A pale lower lip, a shadow under.
	for x in (range(42, 55) if cold else range(39, 58)):
		var t := 0.0 if cold else absf(x - 48.5) / 9.0
		var y := int(73.0 + t * t * 3.0)
		im.set_pixel(x, y, Color("1c1010"))
		if absf(x - 48.5) < 6.0:
			im.set_pixel(x, y + 1, Color("2e1c1a"))
			im.set_pixel(x, y + 2, im.get_pixel(x, y + 2).lightened(0.14))
	_blot(im, Vector2(48, 81), Vector2(10, 3), Color("2a1c1a"), 0.5, rng)  # under the lip
	# Darkness closing in: a vignette over all of it.
	for y in n:
		for x in n:
			var v := clampf((Vector2(x, y) - Vector2(48, 46)).length() / 58.0, 0.0, 1.0)
			im.set_pixel(x, y, im.get_pixel(x, y).darkened(smoothstep(0.55, 1.0, v) * 0.85))
	return im


## The cold eyes: a flat, heavy brow shadow; lids lowered over the top third; pale grey-blue irises
## with a dark rim and a small pupil; a catchlight from the lamp. They don't move. They don't blink.
static func _cold_eyes(im: Image, rng: RandomNumberGenerator) -> void:
	for e in [Vector2(31, 48), Vector2(65, 48)]:
		_blot(im, e + Vector2(0, -8), Vector2(17, 5), Color("0e0908"), 0.97, rng)  # the brow, low and straight
		_blot(im, e + Vector2(0, -5), Vector2(14, 3), Color("1a100e"), 0.7, rng)
		_blot(im, e, Vector2(13, 7), Color("2a1c18"), 0.6, rng)
		for y in range(-5, 6):
			for x in range(-10, 11):
				var q := Vector2(x / 9.5, y / 5.2).length()
				if q > 1.0:
					continue
				var px := int(e.x) + x
				var py := int(e.y) + y
				var col := Color("cfc6b8")
				var iris := Vector2(x, y + 0.5).length()
				if iris <= 4.6:
					col = Color("9db3bd").lerp(Color("6f8794"), iris / 4.6)  # pale, cold
				if iris > 4.0 and iris <= 4.8:
					col = Color("3e4a52")
				if iris <= 1.3:
					col = Color("080607")
				if y <= -4:
					col = Color("241614")  # the lid: just over the top of the iris. level. awake.
				if y == -3 and absf(x) < 9:
					col = Color("140c0b")  # the lid's line
				im.set_pixel(px, py, col)
		im.set_pixel(int(e.x) - 2, int(e.y), Color("f2ede4"))  # the lamp in her eye


## A soft, ragged, painted blot of colour over what's there.
static func _blot(im: Image, at: Vector2, rad: Vector2, col: Color, amount: float, rng: RandomNumberGenerator) -> void:
	for y in range(int(at.y - rad.y) - 1, int(at.y + rad.y) + 2):
		for x in range(int(at.x - rad.x) - 1, int(at.x + rad.x) + 2):
			if x < 0 or y < 0 or x >= im.get_width() or y >= im.get_height():
				continue
			var q := Vector2((x - at.x) / rad.x, (y - at.y) / rad.y).length()
			var k := (1.0 - q) * 1.6 + rng.randf_range(-0.25, 0.25)
			if k > 0.0:
				im.set_pixel(x, y, im.get_pixel(x, y).lerp(col, clampf(k, 0.0, 1.0) * amount))


static func soul_stare(im: Image) -> void:
	var w := im.get_width()
	var h := im.get_height()
	for y in h:
		for x in w:
			var c := im.get_pixel(x, y)
			if c.a < 0.5:
				continue
			var lit := clampf(float(y) / h, 0.0, 1.0)  # lit from below; the top in shadow
			im.set_pixel(x, y, c.darkened(0.45 * (1.0 - lit)))
	for ex in [0.34, 0.66]:
		var ec := Vector2(ex * w, 0.43 * h)
		var rx := 0.12 * w
		var ry := 0.14 * h
		for y in range(int(ec.y - ry) - 1, int(ec.y + ry) + 2):
			for x in range(int(ec.x - rx) - 1, int(ec.x + rx) + 2):
				if x < 0 or y < 0 or x >= w or y >= h:
					continue
				var q := Vector2((x - ec.x) / rx, (y - ec.y) / ry).length()
				if q <= 1.0:
					im.set_pixel(x, y, Color("050203"))
				elif q <= 1.25 and im.get_pixel(x, y).a > 0.5:
					im.set_pixel(x, y, im.get_pixel(x, y).darkened(0.6))  # the socket
		var pp := Vector2i(int(ec.x), int(ec.y))
		im.set_pixelv(pp, Color.WHITE)  # one point of light. on you.


## Which friend gets piece i: any of the ones still here; she picks.
func _friend_for(_i: int) -> int:
	var row := []
	for fi in mini(5, m.friend_icons.size()):
		if not m.friends.died(fi) and m.friend_icons[fi].is_visible_in_tree():
			row.append(fi)
	if row.is_empty():
		return -1
	var worn: Dictionary = m.hz.answers.get("friend_skin", {})
	var fewest := PARTS.size()
	for k in row:
		fewest = mini(fewest, worn.get(str(k), []).size())
	return row.filter(func(k): return worn.get(str(k), []).size() == fewest).pick_random()


func ic_size() -> float:
	return m.friend_icons[0].size.x if m.friend_icons.size() > 0 else 24.0


## Called after every face rebuild: the pieces stay sewn on. Her original skin (pink, her eye,
## her smile), on their faces, with black stitches round each one.
func dress_friends() -> void:
	var skin: Dictionary = m.hz.answers.get("friend_skin", {}).duplicate()
	for k in m.hz.answers.get("friend_full", []):
		skin[str(k)] = range(PARTS.size())  # all of her
	if skin.is_empty() or (m.arc and m.arc.false_normal > 0.0):
		return
	if pip_orig == null:
		pip_orig = m.A.pip("happy").get_image()
		pip_orig.convert(Image.FORMAT_RGBA8)
	for key in skin:
		var fi := int(key)
		if fi >= m.friend_icons.size():
			continue
		var ic: TextureRect = m.friend_icons[fi]
		var im: Image = ic.texture.get_image()
		im.convert(Image.FORMAT_RGBA8)
		var w := im.get_width()
		var pw: int = phase_face(0).get_width()
		for pi in skin[key]:
			var c: Vector2 = PARTS[pi][1]
			var r: float = PARTS[pi][2] * 1.3 * w * 1.25
			var cw: Vector2 = c * Vector2(w, im.get_height())
			for y in range(int(cw.y - r) - 1, int(cw.y + r) + 2):
				for x in range(int(cw.x - r) - 1, int(cw.x + r) + 2):
					if x < 0 or y < 0 or x >= w or y >= im.get_height():
						continue
					var dd: float = Vector2(x, y).distance_to(cw) / r
					if dd > 1.0 or im.get_pixel(x, y).a < 0.5:
						continue
					var src: Vector2 = (c + (Vector2(x, y) - cw) / r * PARTS[pi][2] * 1.3) * pw
					var face_i: Image = phase_face(pi)  # the face she had when she tore this piece
					var col := face_i.get_pixel(clampi(int(src.x), 0, pw - 1), clampi(int(src.y), 0, face_i.get_height() - 1))
					if dd > 0.78:
						var an := fposmod(atan2(y - cw.y, x - cw.x), TAU)
						col = Color("140a10") if fposmod(an * 8.0 / TAU, 1.0) < 0.45 else Color("6a0a10")
					if col.a > 0.5:
						im.set_pixel(x, y, Color(col.r, col.g, col.b, 1.0))
		ic.texture = ImageTexture.create_from_image(im)


func flood() -> float:
	return float(m.hz.answers.get("flood", 0.0))


## A stain on die i, at a point on the screen; kept relative to the die, so it moves with it.
func _mark(i: int, rc: Rect2, at: Vector2, size: float, rid: int) -> void:
	var arr: Array = dice_marks.get(i, [])
	if arr.size() < 220:
		arr.append([(at - rc.position) / rc.size, size, rid])
		dice_marks[i] = arr


## The flood's surface at x (screen). Below the board's bottom when there's none.
func _surface(x: float) -> float:
	var lvl := flood() * FLOOD_MAX
	if lvl <= 0.5:
		return BOARD.end.y + 5.0
	var k := clampi(int((x - BOARD.position.x) / BOARD.size.x * COLS), 0, COLS - 1)
	return BOARD.end.y - lvl + wave_h[k]


## Something landed in it / the screen shook it.
func _kick(x: float, amt: float) -> void:
	if flood() <= 0.0:
		return
	var k := clampi(int((x - BOARD.position.x) / BOARD.size.x * COLS), 0, COLS - 1)
	wave_v[k] += amt * 14.0


## The wave: each column springs back to level and pulls on its neighbours. Damped: it's thick.
## Whatever the flood comes up against gets wet; you hear it the first time.
func _flood(delta: float) -> void:
	var lvl := flood() * FLOOD_MAX
	if lvl <= 0.5:
		return
	var dt := minf(delta, 0.033)
	for k in COLS:
		var l := wave_h[k - 1] if k > 0 else wave_h[k]
		var r := wave_h[k + 1] if k < COLS - 1 else wave_h[k]
		wave_v[k] += (-wave_h[k] * 40.0 + (l + r - 2.0 * wave_h[k]) * 260.0) * dt
		wave_v[k] *= 1.0 - 2.6 * dt
	for k in COLS:
		wave_h[k] = clampf(wave_h[k] + wave_v[k] * dt, -6.0, 6.0)
	if shake > 0.0:
		_kick(randf_range(BOARD.position.x, BOARD.end.x), 1.5)
	for part in _parts():
		var rc: Rect2 = part[1]
		if not BOARD.intersects(rc):
			continue
		var surf := _surface(rc.get_center().x)
		if surf < rc.end.y:
			if part[2] >= 0:
				dice_sub[part[2]] = maxf(float(dice_sub.get(part[2], 0.0)), clampf((rc.end.y - surf) / rc.size.y, 0.0, 1.0))
			if not flood_touched.has(part[0]):
				flood_touched[part[0]] = true
				if squish_t <= 0.0:
					squish_t = 0.3
					m.sfx.play("squish", -12.0)


var wipe: Node2D

func begin_wipe() -> bool:
	if busy or not _shown() or (blood() <= 0.0 and flood() <= 0.0 and pool.is_empty() and dice_marks.is_empty() and runs.is_empty() and splats.is_empty()):
		return false
	_stop_itch()
	busy = true
	fx.visible = true
	if pool.is_empty() and blood() > 0.0 and wounds() > 0:
		_seed_pool(_floor())
	wipe = preload("res://scripts/round_wipe.gd").new()
	layer.add_child(wipe)
	wipe.start(self)
	return true


func cancel_wipe() -> void:
	if is_instance_valid(wipe):
		wipe.stop()
		wipe.queue_free()
		wipe = null
		busy = false


func finish_wipe() -> void:
	wipe = null
	for collection in [pool, runs, drops, falls, splats, dice_marks, dice_sub, flood_touched]:
		collection.clear()
	wave_h.fill(0.0)
	wave_v.fill(0.0)
	m.hz.answers["blood"] = 0.0
	m.hz.answers["flood"] = 0.0
	m.hz.answers["cleanups"] = int(m.hz.answers.get("cleanups", 0)) + 1
	drip_t = 12.0
	busy = false
	fx.queue_redraw()
	m._save()


func _draw_blood() -> void:
	if int(m.hz.answers.get("cleanups", 0)) > 0:
		for i in 7:
			var p := Vector2(21 + i * 5, 100 + sin(i * 3.9))
			fx.draw_line(p, p + Vector2(13 + i, 0.4), Color(0.31,0.08,0.04,0.09), 1.4, true)
		for i in 3:
			fx.draw_line(Vector2(39, 345+i), Vector2(114-i*14, 343+i), Color(0.38,0.09,0.04,0.10), 1.0, true)
	if wounds() == 0 and drops.is_empty() and pool.is_empty() and flood() <= 0.0 and dice_marks.is_empty() and runs.is_empty():
		return  # nothing has happened yet
	var deep := Color("3a0202")  # blood that's been there: almost black-red
	var wet := Color("5e0303")  # fresh: dark, not bright. real.
	var film := Color(0.3, 0.0, 0.0, 0.55)  # the thin coat a run leaves behind it
	var shine := Color(1.0, 0.75, 0.75, 0.25)
	var fy := _floor()
	var bl := blood()
	# Sheets of it down the green, from the rim under the pool, longer and more of them the more
	# she bleeds; they overlap and darken until the board is hard to see.
	# (Only once the puddle up top has built up and gone over: straight down from under it.)
	if bl > 0.25 and not pool.is_empty():
		var rng := RandomNumberGenerator.new()
		rng.seed = 2209
		for k in int((bl - 0.25) * 40.0):
			var b: Array = pool[rng.randi() % pool.size()]
			var x: float = b[0] + rng.randf_range(-1.0, 1.0) * b[1]
			if x < BOARD.position.x + 3 or x > BOARD.end.x - 3:
				continue
			var ln := BOARD.size.y * clampf((bl - 0.25) * rng.randf_range(0.8, 2.2), 0.05, 1.0)
			var w0 := rng.randf_range(2.0, 4.0)
			_streak(Vector2(x, BOARD.position.y), ln, w0, w0 * 0.6, Color("4a0306"), rng.randi())
	# On the dice: only where the blood actually touched them. Half in the flood, half stained.
	for i in m.die_rects.size():
		if not m.die_rects[i].is_visible_in_tree():
			continue
		var rc: Rect2 = m.die_rects[i].get_global_rect()
		var sub_f: float = dice_sub.get(i, 0.0)
		if sub_f > 0.0:  # the tide line: where it came up to, even after it's moved
			var hgt := rc.size.y * sub_f
			var tide := PackedVector2Array([Vector2(rc.position.x + 1, rc.end.y - 1)])
			for k in 9:
				tide.append(Vector2(lerpf(rc.position.x + 1, rc.end.x - 1, k / 8.0), rc.end.y - hgt + sin(k * 1.7 + i) * 1.2))
			tide.append(Vector2(rc.end.x - 1, rc.end.y - 1))
			_poly(tide, Color(0.25, 0.0, 0.0, 0.62))
		var groups := {}
		for mk in dice_marks.get(i, []):
			var arr: Array = groups.get(mk[2], [])
			arr.append(rc.position + mk[0] * rc.size)
			groups[mk[2]] = arr
		for g in groups:
			var pts: Array = groups[g]
			if pts.size() >= 2:  # where a run went over it: a smear, the way it went
				fx.draw_polyline(PackedVector2Array(pts), film, 2.2, true)
				fx.draw_polyline(PackedVector2Array(pts), wet, 1.0, true)
			else:  # a drop landed on it
				_blob(pts[0], 1.6, wet, int(g))
	# The runs: thick at the top, thinning, a heavy bead at the front where the blood is.
	for r in runs:
		var tr: PackedVector2Array = r[0]
		if tr.size() >= 3:
			_taper(tr, r[1] * 1.2, r[1] * 0.8, wet)
		var end: Vector2 = tr[tr.size() - 1]
		_bead(end, r[1] * 0.86, wet)
	# The pool: flat ovals that merge; wetter on top; a line of light where it catches it.
	for b in pool:
		_oval(Vector2(b[0], fy + b[1] * 0.1), b[1] * 1.5, b[1] * 0.5, deep)
	for b in pool:
		_oval(Vector2(b[0], fy - b[1] * 0.05), b[1] * 1.2, b[1] * 0.3, wet)
	for b in pool:
		if b[1] > 3.0:
			_oval(Vector2(b[0] - b[1] * 0.4, fy - b[1] * 0.2), b[1] * 0.35, 0.5, shine)
	# The flood, on the board: dark, almost opaque, with light along the top where it moves.
	var lvl := flood() * FLOOD_MAX
	if is_instance_valid(wipe):
		lvl *= 1.0 - smoothstep(0.0, 0.7, wipe.elapsed)  # it runs off as Pip reaches in, line and all
	if lvl > 0.5:
		var poly := PackedVector2Array([Vector2(BOARD.position.x, BOARD.end.y)])
		var top := PackedVector2Array()
		for k in COLS:
			var x := BOARD.position.x + (k + 0.5) / COLS * BOARD.size.x
			var pt := Vector2(x, BOARD.end.y - lvl + wave_h[k])
			poly.append(pt)
			top.append(pt)
		poly.append(Vector2(BOARD.end.x, BOARD.end.y))
		_poly(poly, Color(0.2, 0.0, 0.0, 0.43))
		fx.draw_polyline(top, Color("5c0404"), 1.5, true)
		for depth in [2, 5, 11, 19]:
			fx.draw_polyline(top, Color(0.42, 0.029, 0.018, 0.10), minf(depth, lvl), true)
		for k in range(2, COLS - 3):
			var strength := sin(k * 0.63) + sin(k * 1.73) + wave_h[k] * 0.22
			if strength > 0.6:
				fx.draw_line(top[k], top[k + 1], Color(1, 0.68, 0.52, minf(0.4, strength * 0.16)), 0.55, true)
	# Splats: an uneven splash where it hit, flung out in tapering fingers the way it was going.
	for sp in splats:
		var c: Vector2 = sp[0]
		var rr: float = sp[2]
		_blob(c, rr, wet, int(c.x * 7.0 + c.y))
		for st in sp[3]:
			var dirv: Vector2 = st[0]
			var dist: float = st[1] * minf(1.0, rr / sp[1])
			var root := c + Vector2(dirv.x, dirv.y * 0.35) * rr * 0.7
			var tip := c + Vector2(dirv.x * dist, dirv.y * dist * 0.35)
			var nrm: Vector2 = Vector2(-dirv.y, dirv.x) * st[2] * 0.8
			_poly(PackedVector2Array([root + nrm, tip, root - nrm]), wet)
	# Falling: teardrops, pulled long by their speed, round at the front.
	for f in falls:
		_tear(f[0], f[2], 1.6 + minf(3.0, f[1].y / 110.0), wet, f[1])
	for d in drops:
		var v: Vector2 = d[1]
		_tear(d[0], d[2], 1.4 + minf(3.0, v.length() / 120.0), wet, v)


## A teardrop: round end at p, drawn out to a point behind it (against dir; default: upwards).
func _tear(p: Vector2, r: float, stretch: float, col: Color, dir := Vector2.DOWN) -> void:
	var f := dir.normalized() if dir.length() > 0.01 else Vector2.DOWN
	var side := Vector2(-f.y, f.x)
	var pts := PackedVector2Array()
	for k in 9:
		var an := PI * k / 8.0
		pts.append(p + side * cos(an) * r + f * sin(an) * r)
	pts.append(p - f * r * stretch)
	_poly(pts, col)


## A trail that narrows from w0 to w1 along its length.
func _taper(tr: PackedVector2Array, w0: float, w1: float, col: Color) -> void:
	var n := tr.size()
	fx.draw_polyline(tr, Color(0.19, 0.025, 0.016, 0.21), w0 + 1.1, true)
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	var step := maxi(1, n / 40)
	for k in range(0, n, step):
		var t := float(k) / (n - 1)
		var w := lerpf(w0, w1, t) * 0.5
		var a := tr[maxi(0, k - 1)]
		var b := tr[mini(n - 1, k + 1)]
		var nrm: Vector2 = (b - a).normalized().orthogonal() if a != b else Vector2.RIGHT
		left.append(tr[k] + nrm * w)
		right.append(tr[k] - nrm * w)
	# One shape if it fills (no seams); else short four-sided pieces (a wobbly outline can cross
	# itself and won't fill).
	var whole := left.duplicate()
	for k in range(right.size() - 1, -1, -1):
		whole.append(right[k])
	if whole.size() >= 3 and not Geometry2D.triangulate_polygon(whole).is_empty():
		fx.draw_colored_polygon(whole, col)
		fx.draw_polyline(left, Color(0.18, 0.003, 0.006, 0.65), 0.46, true)
		fx.draw_polyline(right, Color(0.85, 0.31, 0.22, 0.24), 0.38, true)
		return
	for k in left.size() - 1:
		var q := PackedVector2Array([left[k], left[k + 1], right[k + 1], right[k]])
		if q[0].distance_to(q[1]) > 0.01 and q[1].distance_to(q[2]) > 0.01:
			_poly(PackedVector2Array([q[0], q[1], q[2]]), col)
			_poly(PackedVector2Array([q[0], q[2], q[3]]), col)


## A long streak straight down from p (a sheet running down the board), with a bulb at the end.
func _streak(p: Vector2, ln: float, w0: float, w1: float, col: Color, seed: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var tr := PackedVector2Array()
	var x := p.x
	for k in int(ln / 4.0) + 2:
		x += rng.randf_range(-0.4, 0.4)
		tr.append(Vector2(x, p.y + minf(ln, k * 4.0)))
	_taper(tr, w0, w1, col)
	_bead(tr[tr.size() - 1], w1 * 0.75, col)


func _bead(p: Vector2, radius: float, col: Color) -> void:
	fx.draw_circle(p, radius * 1.18, col.darkened(0.42), true, -1, true)
	fx.draw_circle(p, radius * 0.88, col.lightened(0.055), true, -1, true)
	fx.draw_circle(p - Vector2(0.4, 0.45) * radius, radius * 0.23, Color(1, 0.8, 0.68, 0.52), true, -1, true)


## An uneven splash, not a circle.
func _blob(c: Vector2, r: float, col: Color, seed: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pts := PackedVector2Array()
	for k in 14:
		var an := TAU * k / 14.0
		pts.append(c + Vector2(cos(an) * 1.3, sin(an) * 0.6) * r * rng.randf_range(0.6, 1.25))
	_poly(pts, col)


## Fill a shape, skipping ones too thin or tiny to fill (they'd only throw errors).
func _poly(pts: PackedVector2Array, col: Color) -> void:
	if pts.size() < 3:
		return
	var area := 0.0
	for k in pts.size():
		var a := pts[k]
		var b := pts[(k + 1) % pts.size()]
		area += a.x * b.y - b.x * a.y
	if absf(area) < 0.1:
		return
	if pts.size() > 3 and Geometry2D.triangulate_polygon(pts).is_empty():
		return
	fx.draw_colored_polygon(pts, col)


func _oval(c: Vector2, rx: float, ry: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for k in 20:
		var a := TAU * k / 20.0
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	_poly(pts, col)


var hand_textures := {}


func _hand_phase() -> int:
	if m.arc and m.arc.false_normal > 0.0:
		return 0
	# Go both ways with the story, even on a file with older permanent changes.
	return m.pip_detail


## front: the palm, for a wave or a hand pressed on the glass. Otherwise you see the back of it.
func _fit_paw(paw: TextureRect, side: float, grip := false, level := -1, front := false) -> void:
	if level < 0:
		level = _hand_phase()
	paw.texture = _paw(level, grip, front)
	paw.set_meta("level", level)
	paw.mouse_filter = Control.MOUSE_FILTER_IGNORE
	paw.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST if level == 0 else CanvasItem.TEXTURE_FILTER_LINEAR
	paw.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	paw.size = Vector2.ONE * (26.0 + level * 0.65)
	paw.flip_h = side < 0.0
	var anchor := Vector2(0.19, 0.68) if grip else Vector2(0.47, 0.16)
	if paw.flip_h != (front and not grip):
		anchor.x = 1.0 - anchor.x
	paw.pivot_offset = paw.size * anchor


func _paw(level: int, grip := false, front := false) -> ImageTexture:
	front = front and not grip
	var key := level * 2 + int(grip) + (100 if front else 0)
	if hand_textures.has(key):
		return hand_textures[key]
	var atlas := RealArt.photo_file("pip_palms" if front else "pip_gestures")
	var rect := Rect2i(10 + 390 * level, 422, 400, 400) if grip else Rect2i(22 + 386 * level, 4, 438, 438)
	if front:
		rect = Rect2i(438 * level, 0, 438, 438)
	var im := Image.create_empty(rect.size.x, rect.size.y, false, Image.FORMAT_RGBA8)
	im.blit_rect(atlas, rect, Vector2i.ZERO)
	var w: int = [42, 58, 72, 92, 108][level]
	im.resize(w, w, Image.INTERPOLATE_LANCZOS)
	# Suppress the low-alpha halo, keeping the silhouette antialiased.
	for y in w:
		for x in w:
			var col := im.get_pixel(x,y)
			col.a = smoothstep(0.92, 0.995, col.a)
			im.set_pixel(x,y,col)
	if level == 0:
		var mask := im.duplicate() as Image
		for y in range(1, w - 1):
			for x in range(1, w - 1):
				if mask.get_pixel(x,y).a > 0.5:
					continue
				for step in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
					if mask.get_pixelv(Vector2i(x,y) + step).a > 0.5:
						im.set_pixel(x,y,Color("5a3a5e"))
						break
	im.fix_alpha_edges()
	hand_textures[key] = ImageTexture.create_from_image(im)
	return hand_textures[key]


## Every hand Pip uses up here has an arm that goes back to Pip, however far away the hand is.
const PawArm := preload("res://scripts/paw_arm.gd")
const PawPose := preload("res://scripts/paw_pose.gd")
var limbs := []  # [paw, arm, fingers, the drawing it was dressed for]
func _limb(paw: TextureRect) -> void:
	var arm := Node2D.new()
	arm.set_script(PawArm)
	if paw.get_parent() == m.pip_rect:
		arm.upper.show_behind_parent = true
		m.pip_rect.add_child(arm.upper)
	else:
		var deck: Node = m.pip_rect.get_parent()
		deck.add_child(arm.upper)
		deck.move_child(arm.upper, m.pip_rect.get_index())
	paw.get_parent().add_child(arm)
	paw.get_parent().move_child(arm, paw.get_index())
	limbs.append([paw, arm, PawPose.new(), null])


func _limbs(dt: float) -> void:
	for q in limbs.duplicate():
		if not is_instance_valid(q[0]) or q[0].is_queued_for_deletion():
			if is_instance_valid(q[1]):
				q[1].queue_free()
			limbs.erase(q)
			continue
		var paw: TextureRect = q[0]
		var grip: bool = paw.texture in [_paw(0, true), _paw(1, true), _paw(2, true), _paw(3, true), _paw(4, true)]
		if q[3] != paw.texture:
			q[3] = paw.texture
			q[2].dress(paw, false, grip)
		if not grip:
			q[2].flex = paw.get_meta("flex", 0.0)
			q[2].frame(dt, paw.get_meta("pose", "rub"))
		var own: bool = paw.get_parent() == m.pip_rect
		var c: Vector2 = m.pip_rect.size * 0.5 + (Vector2.ZERO if own else m.pip_rect.global_position)
		q[1].show_behind_parent = own and paw.show_behind_parent
		var side := -1.0 if (paw.position.x + paw.pivot_offset.x < c.x - 4.0) else 1.0
		q[1].visible = paw.is_visible_in_tree() and paw.modulate.a > 0.1
		q[1].upper.visible = q[1].visible
		q[1].modulate.a = paw.modulate.a
		if q[1].visible:
			if paw.get_index() < q[1].get_index():
				paw.get_parent().move_child(q[1], paw.get_index())
			q[1].follow(paw, c + Vector2(side * 19.0, 13.0), side, grip, false)


func _change_pose(paw: TextureRect, side: float, grip: bool, level: int) -> void:
	var contact := paw.position + paw.pivot_offset
	_fit_paw(paw, side, grip, level)
	paw.position = contact - paw.pivot_offset
