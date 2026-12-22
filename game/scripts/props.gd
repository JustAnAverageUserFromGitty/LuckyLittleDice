extends Node
## SMALL THINGS THAT MOVE (from you: "a book moved, or the door is randomly open").
## Three little things live on the table: a pencil, a teacup and a photo (June and her dad).
##  - They only ever move while you aren't looking: between rounds, behind the pause menu, during a stare.
##    You never see them move. You just notice, later, that the cup is on the other side now.
##  - Moves are saved in the file and never undone. The table remembers.
##  - Phase 2: small (pencil turned, cup nudged). Phase 3: the cup's handle turns round, the photo is
##    face down. Phase 4: the pencil points at the friend who will fade next, the cup is tipped over.
##  - Pip never mentions it. Once, in phase 4: "Did you move my cup?"

const L := preload("res://scripts/lore.gd")
const HOME := {"pencil": [22.0, 300.0, -0.15], "cup": [384.0, 268.0, 0.0, 0.0], "photo": [26.0, 254.0, 0.0]}
# pencil: x, y, angle   cup: x, y, handle_left (0/1), tipped (0/1)   photo: x, y, face_down (0/1)

var m  # main.gd
var nodes := {}
var tex := {}
var fx: Control  # steam, drips, glints: drawn on top of the things, every frame
var t := 0.0
var drops: Array = []  # [x, y, vy]
var puddle := 0.0
var glint := -1.0
var wobble_t := 4.0
var door: TextureRect = null  # after Biscuit: the door stays
var door_gap: ColorRect
var door_t := randf_range(55.0, 150.0)
var visiting := false


func build() -> void:
	tex["pencil"] = ImageTexture.create_from_image(pencil_img())
	tex["cup"] = ImageTexture.create_from_image(cup_img(false))
	tex["cup_tip"] = ImageTexture.create_from_image(cup_img(true))
	tex["photo"] = ImageTexture.create_from_image(photo_img(false))
	tex["photo_down"] = ImageTexture.create_from_image(photo_img(true))
	for k in ["photo", "pencil", "cup", "group"]:
		var r := TextureRect.new()
		r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		r.stretch_mode = TextureRect.STRETCH_SCALE
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		m.stage.add_child(r)
		m.stage.move_child(r, 0)  # under everything else on the table
		nodes[k] = r
	fx = Control.new()
	fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fx.size = Vector2(640, 360)
	m.stage.add_child(fx)
	m.stage.move_child(fx, 3)
	fx.draw.connect(_draw_fx)
	apply()


func state() -> Dictionary:
	if not m.hz.answers.has("props"):
		m.hz.answers["props"] = HOME.duplicate(true)
	return m.hz.answers["props"]


## Put the things where the save file says they are.
func apply() -> void:
	if nodes.is_empty():
		return
	var s := state()
	var p: Array = s["pencil"]
	var pn: TextureRect = nodes["pencil"]
	pn.texture = tex["pencil"]
	pn.size = Vector2(40, 6)
	pn.pivot_offset = Vector2(20, 3)
	pn.position = Vector2(p[0], p[1])
	pn.rotation = float(p[2])
	var c: Array = s["cup"]
	var cn: TextureRect = nodes["cup"]
	var tipped := float(c[3]) > 0.5
	cn.texture = tex["cup_tip"] if tipped else tex["cup"]
	cn.size = Vector2(32, 20) if tipped else Vector2(24, 20)
	cn.position = Vector2(c[0], c[1])
	cn.flip_h = float(c[2]) > 0.5
	var ph: Array = s["photo"]
	var phn: TextureRect = nodes["photo"]
	phn.texture = tex["photo_down"] if float(ph[2]) > 0.5 else tex["photo"]
	phn.size = Vector2(18, 22)
	phn.position = Vector2(ph[0], ph[1])
	# The photo appears when you take it with them (stage 2, the group photo).
	phn.visible = m.hz.answers.get("group_photo", false) or m.arc_stage() >= 3
	# The group photo itself, propped by the cup.
	var gn: TextureRect = nodes["group"]
	gn.visible = m.hz.answers.get("group_photo", false)
	if gn.visible:
		gn.texture = group_tex()
	gn.size = Vector2(30, 35)
	gn.pivot_offset = gn.size * 0.5
	gn.position = Vector2(392, 214)
	gn.rotation = 0.12


## Something moves, while you weren't looking. Called between rounds, on unpause, and after a stare.
func nudge(where := "") -> void:
	if where!="dev" and m.campaign.live() and not m.flashes.can_beat():return
	var ph := L.phase_of(m.srun())
	if ph < 3 and where != "dev":
		return  # things moving belong to "what is going on?"
	var chance: float = {2: 0.35, 3: 0.4}.get(ph, 0.35)
	if where != "dev" and (randf() > chance or m.flashes.calm):
		return
	var s := state()
	if where != "dev":
		m.flashes.incidental(6.)
	var opts := ["pencil_turn", "cup_slide"]
	if ph >= 3:
		opts += ["cup_handle", "photo_flip", "photo_slide"]
	if ph >= 4:
		opts += ["pencil_point", "cup_tip", "cup_tip"]
	match opts.pick_random():
		"pencil_turn":
			s["pencil"][2] = float(s["pencil"][2]) + randf_range(0.25, 0.7) * (1 if randf() < 0.5 else -1)
		"cup_slide":
			s["cup"][0] = clampf(float(s["cup"][0]) + randf_range(-8, 8), 368.0, 400.0)
			s["cup"][1] = clampf(float(s["cup"][1]) + randf_range(-6, 6), 254.0, 284.0)
		"cup_handle":
			s["cup"][2] = 1.0 - float(s["cup"][2])
		"photo_flip":
			s["photo"][2] = 1.0 - float(s["photo"][2])
		"photo_slide":
			s["photo"][0] = clampf(float(s["photo"][0]) + randf_range(-6, 10), 18.0, 50.0)
		"pencil_point":
			# Points at whoever is going to fade next.
			var t: int = m.hz._target()
			if t >= 0:
				var tip := Vector2(30 + t * 80 + 36, 184)
				var at := Vector2(float(s["pencil"][0]) + 20, float(s["pencil"][1]) + 3)
				s["pencil"][2] = (tip - at).angle()
		"cup_tip":
			if where != "dev" and not m.flashes.big_ok():
				return
			if where != "dev":
				m.flashes.big_mark()
			s["cup"][3] = 1.0
			if not m.hz.meta.has("cup_line"):
				m.hz.meta.append("cup_line")
				m.get_tree().create_timer(2.0).timeout.connect(func(): if m.phase in ["play", "shop"]: m.chat("...Did you move my cup?", "normal"))
	apply()
	m._save()


# ---------- Alive: the things on the table move a little, all the time ----------

func _process(delta: float) -> void:
	if m == null or m.hz == null or nodes.is_empty():
		return
	t += delta
	var ph := L.phase_of(m.srun())
	var s := state()
	var tipped := float(s["cup"][3]) > 0.5
	# Pencil: rolls a hair, now and then (later: twitches toward the next one to go).
	wobble_t -= delta
	if wobble_t <= 0.0:
		wobble_t = randf_range(4.0, 9.0) if ph < 4 else randf_range(1.5, 4.0)
		var pn: TextureRect = nodes["pencil"]
		var base := float(s["pencil"][2])
		var amt := 0.06 if ph < 4 else 0.16
		var tw := pn.create_tween()
		tw.tween_property(pn, "rotation", base + amt, 0.25).set_trans(Tween.TRANS_SINE)
		tw.tween_property(pn, "rotation", base - amt * 0.5, 0.3).set_trans(Tween.TRANS_SINE)
		tw.tween_property(pn, "rotation", base, 0.25).set_trans(Tween.TRANS_SINE)
	# Photo: a glint across the glass (early); later it shivers, face down.
	if glint < 0.0 and fmod(t, 7.0) < delta and float(s["photo"][2]) < 0.5:
		glint = 0.0
	if glint >= 0.0:
		glint += delta * 1.6
		if glint > 1.0:
			glint = -1.0
	if float(s["photo"][2]) > 0.5 and ph >= 3 and fmod(t, 5.0) < 0.3:
		nodes["photo"].position.x = float(s["photo"][0]) + sin(t * 70.0)
	# Tipped cup: it drips, and the puddle grows (it never dries).
	if tipped:
		if fmod(t, 1.8) < delta:
			drops.append([float(s["cup"][0]) + 2.0, float(s["cup"][1]) + 14.0, 0.0])
		puddle = minf(1.0, puddle + delta * 0.01)
	for d in drops:
		d[2] += delta * 220.0
		d[1] += d[2] * delta
	drops = drops.filter(func(d): return d[1] < float(s["cup"][1]) + 30.0)
	_door_tick(delta)
	fx.queue_redraw()


func _draw_fx() -> void:
	if nodes.is_empty():
		return
	var s := state()
	var ph := L.phase_of(m.srun())
	var c: Array = s["cup"]
	var cx := float(c[0]) + 12.0
	var cy := float(c[1])
	if float(c[3]) < 0.5:
		# Steam: three wisps. Early they curl up and away. Later they lean toward you, then toward Pip.
		for w in 3:
			for k in 7:
				var life := fmod(t * 0.5 + w * 0.33 + k * 0.14, 1.0)
				var lean := 0.0 if ph < 3 else (life * 18.0 * (1.0 if ph == 3 else -1.0))
				var x := cx - 4.0 + w * 4.0 + sin(life * 6.0 + w * 2.0 + t) * 2.5 + lean
				var y := cy - 2.0 - life * 26.0
				var a := (1.0 - life) * 0.35
				fx.draw_rect(Rect2(round(x), round(y), 1, 1), Color(1, 1, 1, a))
	else:
		fx.draw_set_transform(Vector2(cx - 12.0, cy + 18.0), 0.0, Vector2(1.0, 0.35))
		fx.draw_circle(Vector2.ZERO, 6.0 + puddle * 14.0, Color("8a5a3a", 0.45))
		fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		for d in drops:
			fx.draw_rect(Rect2(round(d[0]), round(d[1]), 1, 2), Color("8a5a3a", 0.8))
	if glint >= 0.0 and nodes["photo"].visible:
		var p: Vector2 = nodes["photo"].position
		var gx := p.x - 6.0 + glint * 30.0
		for k in 6:
			fx.draw_rect(Rect2(round(gx + k * 0.5), p.y + k * 3.5, 2, 3), Color(1, 1, 1, 0.55))


## Roll: the table bumps, and everything on it jumps a little.
func jiggle() -> void:
	for k in nodes:
		var n: TextureRect = nodes[k]
		if not n.visible:
			continue
		var y := n.position.y
		var tw := n.create_tween()
		tw.tween_interval(randf_range(0.0, 0.08))
		tw.tween_property(n, "position:y", y - randf_range(1.0, 3.0), 0.06)
		tw.tween_property(n, "position:y", y, 0.1).set_trans(Tween.TRANS_BOUNCE)


# ---------- The door (after Biscuit got out, it stays on the table) ----------

func _door_tick(delta: float) -> void:
	if (m.arc_stage() < 4 and not m.hz.meta.has("died_3")) or m.friends == null or m.friends.busy or m.menus.title.visible:
		if door:
			door.visible = false
			door_gap.visible = false
		return
	if door == null:
		door_gap = ColorRect.new()
		door_gap.color = Color("0b0709")
		door_gap.size = Vector2(24, 40)
		door_gap.position = Vector2(14, 150)
		door_gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		m.stage.add_child(door_gap)
		door = TextureRect.new()
		door.texture = door_tex()
		door.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		door.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		door.size = Vector2(24, 40)
		door.position = Vector2(14, 150)
		door.mouse_filter = Control.MOUSE_FILTER_IGNORE
		door.modulate.a = 0.0
		m.stage.add_child(door)
	door.visible = m.phase == "play"
	door_gap.visible = door.visible
	door_gap.modulate.a = door.modulate.a  # (normally 0: there's no door. ajar() brings it, then takes it)
	door_t -= delta
	if door_t <= 0.0 and m.phase == "play":
		door_t = randf_range(85.0, 220.0)
		if m.scene() or m.busy or m.staring or not m.flashes.can_beat():
			return
		var chance := randf()
		if chance < 0.25 and m.arc_stage() >= 5:
			visit()
		elif chance < 0.42:
			ajar()
			var button: Button = m.roll_btn
			var tug := button.create_tween()
			tug.tween_interval(1.6)
			tug.tween_property(button, "rotation", -0.055, 0.4)
			tug.tween_property(button, "rotation", 0.0, 0.16)
		elif chance < 0.65:
			ajar()


func visit() -> void:
	if visiting or door == null or m.scene():
		return
	var candidates := []
	for i in 5:
		if not m.hz.gone(i) and m.friend_icons[i].is_visible_in_tree() and m.friend_icons[i].modulate.a > 0.5:
			candidates.append(i)
	if candidates.is_empty():
		return
	visiting = true
	var i: int = candidates.pick_random()
	var icon: TextureRect = m.friend_icons[i]
	var old_alpha := icon.modulate.a
	var home := icon.global_position
	var gap := door.global_position + door.size * 0.5
	var layer := CanvasLayer.new()
	layer.layer = 80
	add_child(layer)
	var hand := TextureRect.new()
	hand.texture = preload("res://art/real/hand_point.png")
	hand.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hand.size = Vector2(52, 100)
	hand.pivot_offset = Vector2(22, 4)
	hand.rotation = (home - gap).angle() + PI / 2
	hand.position = gap - hand.pivot_offset
	hand.scale = Vector2.ZERO
	layer.add_child(hand)
	var copy := TextureRect.new()
	copy.texture = m.morph._scream_icon(i)
	copy.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	copy.size = icon.size
	copy.position = home
	copy.pivot_offset = icon.size * 0.5
	copy.hide()
	layer.add_child(copy)
	var cry := AudioStreamPlayer.new()
	cry.bus = "Fx"
	cry.volume_db = -12.0
	cry.stream = preload("res://scripts/scream.gd").make(0.48)
	layer.add_child(cry)
	var reach := home + copy.pivot_offset - hand.pivot_offset
	m.sfx.play("creak", -10.0)
	var tw := create_tween()
	tw.tween_property(door, "modulate:a", 1.0, 0.65)
	tw.tween_property(door, "scale:x", 0.12, 0.38)
	tw.tween_interval(0.55)
	tw.tween_property(hand, "position", reach, 0.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(hand, "scale", Vector2.ONE, 0.23)
	await tw.finished
	icon.modulate.a = 0.0
	copy.show()
	cry.play()
	m.say("", "happy")
	tw = create_tween().set_parallel()
	for obj in [hand, copy]:
		tw.tween_property(obj, "position", gap - obj.pivot_offset, 0.32)
		tw.tween_property(obj, "scale", Vector2.ZERO, 0.32).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	await tw.finished
	door.scale.x = 1.0
	m.sfx.play("slam", -7.0)
	if randf() < 0.5:
		m.say("How nice! Someone's taking %s to the park." % m.FRIENDS[i]["n"], "happy")
	for delay in [0.42, 0.29, 0.97]:
		await get_tree().create_timer(delay).timeout
		m.sfx.play("slam", -12.0)
		door.rotation = 0.055
		door.create_tween().tween_property(door, "rotation", 0.0, 0.14)
	door.scale.x = 0.12
	copy.modulate = Color("ba464e")
	cry.play()
	tw = create_tween().set_parallel()
	tw.tween_property(hand, "position", reach, 0.5)
	tw.tween_property(copy, "position", home, 0.5)
	for obj in [hand, copy]:
		tw.tween_property(obj, "scale", Vector2.ONE, 0.5)
	await tw.finished
	m.friend_lbl.text = "%s: HELP!" % m.FRIENDS[i]["n"]
	tw = create_tween()
	tw.tween_property(hand, "position", gap - hand.pivot_offset, 0.28)
	tw.parallel().tween_property(hand, "scale", Vector2.ZERO, 0.28)
	tw.tween_property(door, "scale:x", 1.0, 0.1)
	tw.tween_interval(0.9)
	tw.tween_property(copy, "modulate", Color(3, 2, 3), 0.24)
	await tw.finished
	cry.stop()
	m.sfx.kit("unlock", -10.0)
	copy.texture = icon.texture
	m.say("See? All better.", "happy")
	tw = create_tween().set_parallel()
	tw.tween_property(copy, "modulate", Color.WHITE, 0.55)
	tw.tween_property(door, "modulate:a", 0.0, 0.55)
	await tw.finished
	icon.modulate.a = old_alpha
	layer.queue_free()
	visiting = false
	m.flashes.beat(75.0, 40.0)


## The door swings open a little (something on the other side), waits, and shuts.
func ajar() -> void:
	if door == null:
		return
	if m.scene():
		return  # (not during something else)
	m.sfx.play("creak", -10.0)
	var tw := door.create_tween()
	tw.tween_property(door, "modulate:a", 0.6, 0.8)  # a door, where there isn't one
	tw.tween_property(door, "scale:x", 0.55, 1.0).set_trans(Tween.TRANS_SINE)
	tw.tween_interval(randf_range(1.5, 3.0))
	tw.tween_callback(func(): m.sfx.play("breath", -16.0))  # scratching
	tw.tween_interval(1.0)
	tw.tween_property(door, "scale:x", 1.0, 0.12)
	tw.tween_callback(func(): m.sfx.play("slam", -8.0))
	tw.tween_interval(0.8)
	tw.tween_property(door, "modulate:a", 0.0, 1.5)  # and then there's no door again


static func door_tex() -> ImageTexture:
	var im := Image.create(18, 30, false, Image.FORMAT_RGBA8)
	im.fill(Color("3d2a40"))
	im.fill_rect(Rect2i(1, 1, 16, 28), Color("8a5a44"))
	im.fill_rect(Rect2i(3, 3, 12, 10), Color("9c6a52"))
	im.fill_rect(Rect2i(3, 15, 12, 12), Color("9c6a52"))
	im.fill_rect(Rect2i(13, 15, 2, 2), Color("ffc94d"))
	for y in range(2, 28, 3):
		im.set_pixel(8, y, Color("7a4c3a"))  # wood grain
	return ImageTexture.create_from_image(im)


# ---------- The pictures (tiny, shown 2x) ----------

static func pencil_img() -> Image:
	var im := Image.create_empty(20, 3, false, Image.FORMAT_RGBA8)
	for x in 20:
		for y in 3:
			var c := Color("f2c14e")
			if x < 3:
				c = Color("f29bb3")  # eraser
			elif x < 4:
				c = Color("b8b8c0")  # metal band
			elif x >= 17:
				c = Color("e8c9a0") if x < 19 else Color("3d2a40")  # sharpened tip
			if y == 2 and x >= 4 and x < 17:
				c = c.darkened(0.2)
			im.set_pixel(x, y, c)
	return im


static func cup_img(tipped: bool) -> Image:
	var w := 16 if tipped else 12
	var im := Image.create_empty(w, 10, false, Image.FORMAT_RGBA8)
	var ink := Color("3d2a40")
	var white := Color("fff9f2")
	if not tipped:
		for y in range(1, 9):
			for x in range(1, 9):
				im.set_pixel(x, y, ink if x == 1 or x == 8 or y == 8 or y == 1 else white)
		for y in range(2, 6):
			im.set_pixel(10, y, ink)
		im.set_pixel(9, 2, ink)
		im.set_pixel(9, 5, ink)
		for x in range(2, 8):
			im.set_pixel(x, 2, Color("a0705a"))  # tea
	else:
		for y in range(3, 9):
			for x in range(0, 7):
				im.set_pixel(x, y, ink if x == 0 or y == 3 or y == 8 else white)
		for x in range(7, 16):
			for y in range(6, 10):
				if y > 6 or x < 13:
					im.set_pixel(x, y, Color("a0705a", 0.75))  # spilled
	return im


var _group: ImageTexture
var _group_mask:=-1


func group_tex() -> ImageTexture:
	var mask:int=m.collapse.mask(m)
	if _group == null or mask!=_group_mask:
		_group_mask=mask
		_group = ImageTexture.create_from_image(group_img(m,mask))
	return _group


## The group photo: a polaroid of Pip and the five of them, squished in, everyone smiling.
## Two things are wrong with it, and neither is easy to see:
##  - Tilly is the wrong way round (her bow's on the other side). A photo doesn't flip one person.
##  - Behind Mags and Biscuit, very faint, someone else is in it. Nobody else was there. ("You too!")
static func group_img(mm,mask:=0) -> Image:
	var W := 60
	var H := 70
	var im := Image.create_empty(W, H, false, Image.FORMAT_RGBA8)
	im.fill(Color("f4f1ea"))  # the white card
	var inner := Rect2i(4, 4, 52, 50)
	for y in range(inner.position.y, inner.end.y):
		for x in range(inner.position.x, inner.end.x):
			var t := float(y - 4) / 50.0
			im.set_pixel(x, y, Color("e9cfa8").lerp(Color("c99d72"), t))  # warm room light, the table
	# The one who shouldn't be there: a pale round face behind the row, two dark dots, nearly the wall.
	var gc := Vector2(37.5, 33.0)
	for y in range(26, 41):
		for x in range(31, 45):
			var d := Vector2(x, y).distance_to(gc) / 6.6
			if d < 1.0:
				var under := im.get_pixel(x, y)
				var c := under.lerp(Color("d8c4b4"), 0.35 * (1.0 - d * d))
				if (x == 35 or x == 40) and y == 32:
					c = under.darkened(0.16)  # eyes, open, looking out
				if y == 36 and x >= 36 and x <= 39:
					c = under.darkened(0.08)
				im.set_pixel(x, y, c)
	var pip: Image = mm.A.pip("happy").get_image()
	pip.convert(Image.FORMAT_RGBA8)
	pip.resize(24, 24, Image.INTERPOLATE_NEAREST)
	im.blend_rect(pip, Rect2i(0, 0, 24, 24), Vector2i(18, 7))
	for i in 5:
		if mask & (1<<i):continue
		var f: Image = mm.A.face_icon(mm.FRIENDS[i]["c"], false, i).get_image()
		f.convert(Image.FORMAT_RGBA8)
		f.resize(12, 12, Image.INTERPOLATE_NEAREST)
		if i == 1:
			f.flip_x()
		im.blend_rect(f, Rect2i(0, 0, 12, 12), Vector2i(5 + i * 10, 36 + (i % 2) * 3))
	# A little grain, like real film.
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for y in range(inner.position.y, inner.end.y):
		for x in range(inner.position.x, inner.end.x):
			im.set_pixel(x, y, im.get_pixel(x, y).darkened(rng.randf() * 0.05))
	return im


## A tiny photo in a frame: two figures, a big one and a small one. Face down: just the grey back.
static func photo_img(down: bool) -> Image:
	var im := Image.create_empty(9, 11, false, Image.FORMAT_RGBA8)
	for y in 11:
		for x in 9:
			var edge := x == 0 or y == 0 or x == 8 or y == 10
			if down:
				im.set_pixel(x, y, Color("6b5a58") if edge else Color("9a8e8c"))
			else:
				im.set_pixel(x, y, Color("7d5a3f") if edge else Color("dfe8ec"))
	if not down:
		for p in [[3, 3], [3, 4], [2, 5], [3, 5], [4, 5], [3, 6], [3, 7], [6, 6], [5, 7], [6, 7], [7, 7], [6, 8]]:
			im.set_pixel(p[0], p[1], Color("3d2a40"))
	return im
