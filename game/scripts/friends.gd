extends Node
## THE FIVE, LOVED, THEN KILLED (horror-notes Part 2o).
## Stages 1-7: each friend has a small story that moves one step per run (one line per run, on
## the second scored hand). Biscuit finds coins and can be petted (rest the cursor on him).
## When a friend reaches "gone", Pip does it, on screen, once per file. Nothing graphic: the
## horror is how gentle Pip is about it.

const L := preload("res://scripts/lore.gd")

## [what the friend says, what Pip says about it]
const STORY := {
	0: [["Did I ever tell you about when dice only had four sides? ...No? Sit down, sit down.", "Bo's telling the story! Shh! Hehe."],
		["Back then you rolled a four and that was it. Best you could do. We were happy anyway.", "Four sides! Can you imagine?"],
		["Then a fella came along with a fifth side. Your great-grandpa didn't trust him one bit.", "Bo knows EVERYTHING about the old days."],
		["...where was I? Oh! The fifth side. It was a little crooked. We loved him anyway.", "He always loses his place. It's the best part."],
		["Then the sixes showed up and everybody went a bit wild. Tilly's grandma most of all.", "Tilly says that's not true. It's true."],
		["I'll tell you the ending next time. It's a good one. It's about staying.", "Next time! Promise you'll be here for the ending!"]],
	1: [["That's %d sixes in my scrapbook! At 100 I'm making you a crown!", "A crown! You'd look SO cute."],
		["Pose with me! ...No? Fine. I'll pose for both of us. Click!", "Tilly's the best at posing."],
		["A crown needs %d more sixes. I already drew it. It's gold. Obviously.", "Obviously!"],
		["I'm saving the last page of the scrapbook for a picture of all of us.", "All of us! Even you!"]],
	2: [["Pop quiz! What beats a full house? ...Correct! I believe in you.", "Mags gives the BEST quizzes."],
		["I counted. You keep %s the most. That's not a criticism. It's data.", "Mags counts everything. Hehe."],
		["Studies show friends who roll together stay together. I made that study up. It's still true.", "It's true!"],
		["I've been doing the math on something. It's probably nothing.", "Mags, no homework during the game!"],
		["The numbers don't add up. Somebody keeps... never mind. Probably a rounding error.", "...Roll!"]],
	3: [["Woof! (Biscuit brought you a stick. It's a pencil. It's YOUR pencil.)", "Good boy! Gooood boy!"],
		["Woof woof! (Biscuit is doing the spin. The spin means he loves you.)", "He only spins for special people!"],
		["...woof? (Biscuit keeps looking at the edge of the table.)", "There's nothing there, buddy. Hehe."]],
	4: [["...h-hi.", "Nib said hi! Nib never says hi!"],
		["hi.", "Two whole letters! Hehe."],
		["hi, friend.", "...She called you friend."],
		["i like it when you stay.", "Me too. Me too."],
		["i'm braver when you're here.", "She is! I've seen it!"],
		["if something happens... it's not your fault. okay?", "Nothing's going to happen! Silly Nib."]],
}

var m  # main
var busy := false
var said_this_run := false
var hands_this_run := 0
var queue: Array = []
var pet_t := 0.0
var pet_ready := false  # the cursor has been somewhere else since the last scene
var petted_run := false
var nap_lbl: Label = null
var door: TextureRect = null


func died(i: int) -> bool:
	return m.hz.meta.has("died_%d" % i)


## The cat in the music (audio.gd) is the innocent part of the game. It sings half of the tune while the table is whole and
## Pip's oddities are only funny, then less, and it leaves for good with the first friend whose goodbye has been played.
## Kept in the save slot with everything else about the friends. A friend who is brought back does not bring it back.
const CAT_LEAVES_AFTER := 1  # approved by the user 2026-12-20: the first friend, for good
const CAT_BY_STAGE := [3, 3, 3, 3, 3, 2, 1, 0, 0, 0, 0, 0]

func cat_left(scene_over := false) -> int:
	var key := "cat_gone_%d" % CAT_LEAVES_AFTER
	if not m.hz.meta.has(key):
		var lost := -1 if busy and not scene_over else 0  # the one leaving right now is still here
		for i in 5:
			lost += int(died(i))
		if lost < CAT_LEAVES_AFTER:
			return CAT_BY_STAGE[clampi(m.arc_stage(), 0, 11)]
		m.hz.meta.append(key)
	return 0


func on_new_run() -> void:
	said_this_run = false
	hands_this_run = 0
	petted_run = false
	if nap_lbl:
		nap_lbl.queue_free()
		nap_lbl = null
	for i in 5:
		if m.hz.gone(i) and not died(i) and not queue.has(i):
			queue.append(i)
	if not queue.is_empty() and not busy:
		get_tree().create_timer(3.5).timeout.connect(func(): if not queue.is_empty(): die(queue.pop_front()))
	after_rebuild()


## Called at the end of main._rebuild_faces: what death leaves behind.
func after_rebuild() -> void:
	if m == null or m.hz == null:
		return
	if died(2) and m.hz.gone(2):
		m.name_lbls[2].text = "#3"
	if not busy and (not died(3) or not m.hz.gone(3) or m.arc.false_normal > 0.0):
		m.friend_icons[3].visible = true
		m.friend_icons[3].modulate.a = 1.0
	elif not busy:
		# Biscuit went out the door. His name, his face: not on the table any more. (Just his die.)
		m.name_lbls[3].text = ""
		m.friend_icons[3].modulate.a = 0.0
	if died(1) and m.hz.gone(1):
		m.friend_icons[1].texture = m.A.face_icon(Color("c9c2a8"), false, 1, false, false, Vector2i.ZERO, 3)
	m.pip_rect.self_modulate = Color(0.92, 0.88, 1.0) if died(4) else Color.WHITE
	if m.morph:
		m.morph.dress_friends()  # what Pip sewed onto them


var spoke_now := false

func on_scored(allow_story := true) -> void:
	spoke_now = false
	hands_this_run += 1
	if not allow_story or busy or said_this_run or hands_this_run < 2 or m.phase != "play" or m.scene():
		return
	var st: int = m.arc_stage()
	if st > 7 or (st >= 6 and randf() < 0.5):
		return
	# Biscuit, now and then: a coin.
	if not m.hz.gone(3) and st <= 7 and randf() < 0.15:
		m.coins += 1
		m.refresh()
		m._hop(3)
		spoke_now = true
		m.say("Biscuit found you a coin! Who's a good boy?", "happy", "Biscuit: \"Woof!\"")
		said_this_run = true
		return
	var alive := []
	for i in 5:
		if not m.hz.gone(i) and int(m.hz.answers.get("story_%d" % i, 0)) < STORY[i].size():
			alive.append(i)
	if alive.is_empty():
		return
	spoke_now = true
	var saved := int(m.hz.answers.get("last_seat", -1))
	talk(saved if alive.has(saved) else alive.pick_random())


func talk(i: int) -> void:
	var k := int(m.hz.answers.get("story_%d" % i, 0))
	if k >= STORY[i].size():
		return
	var e: Array = STORY[i][k]
	var said: String = e[0]
	if "%d" in said:
		said = said % (int(m.hz.sixes_kept) if k == 0 else maxi(1, 100 - int(m.hz.sixes_kept)))
	elif "%s" in said:
		said = said % m.FRIENDS[m.arc.fav()]["n"]
	m.hz.answers["story_%d" % i] = k + 1
	said_this_run = true
	m._hop(i)
	m.say(e[1], "happy", "%s: \"%s\"" % [m.FRIENDS[i]["n"], said])


func _notification(what: int) -> void:
	if what == NOTIFICATION_DISABLED:
		pet_ready = false


func _process(delta: float) -> void:
	if m and m.friendship.enabled:m.friendship.tick(m,delta)
	if m and m.collapse.enabled:m.collapse.tick(m,delta)
	if m == null or m.hz == null or busy or m.phase != "play" or m.scene():
		pet_t = 0.0
		pet_ready = false
		return  # (no petting in the middle of a scene: Pip's busy saying something that matters)
	# Pet Biscuit: rest the cursor on him for a second.
	var ic: TextureRect = m.friend_icons[3]
	var over := Rect2(Vector2(-6, -6), ic.size + Vector2(40, 12)).has_point(ic.get_local_mouse_position())
	# The cursor has to come to him. After a room it is given back in the middle of the screen, right on top of him.
	if not over:
		pet_ready = true
	over = over and pet_ready
	if over and not m.hz.gone(3):
		pet_t += delta
		if pet_t > 1.0 and not petted_run:
			pet()
	else:
		pet_t = 0.0
		if over and died(3) and not petted_run:
			petted_run = true
			m.say("...", "normal", "(nobody's there)")


func pet() -> void:
	petted_run = true
	m._hop(3)
	m._hop(3, 0.25)
	m.sfx.play("hold", -6.0)
	m.say("He likes you! His tail's going SO fast.", "happy", "Biscuit: \"*wag wag wag*\"")


# ---------- deaths ----------

## Pip kills friend i, on screen. how = "" (the erosion) or "sold" (you signed for it).
func die(i: int, how := "") -> void:
	if died(i):
		return
	if busy or m.scene() or m.phase != "play":
		m.when_quiet(die.bind(i, how), 2.0)  # never in the middle of something else: after it
		return
	busy = true
	m.hz.meta.append("died_%d" % i)
	if m.friendship.enabled:m.friendship.leaving(m,i,how)
	if m.collapse.enabled:m.collapse.begin(m,i,how)
	if m.campaign.live():m.flashes.story_beat(90.,45.)
	else:m.flashes.big_mark()
	# For a moment they're back: alive, like nothing happened. Then Pip does it.
	m.friend_icons[i].texture = m.A.face_icon(m.FRIENDS[i]["c"], false, i)
	m.name_lbls[i].text = m.FRIENDS[i]["n"]
	m.name_lbls[i].modulate = Color.WHITE
	m.die_rects[i].texture = m.A.die(m.FRIENDS[i]["c"], 6, true)
	m.die_rects[i].modulate = Color.WHITE
	match i:
		0: await _bo()
		1: await _tilly()
		2: await _mags()
		3: await _biscuit()
		4: await _nib()
	if how == "sold":
		m.say("You signed it. I have it right here. ...Your handwriting is so cute.", "happy")
	m._rebuild_faces()
	m.refresh()
	await _w(0.6)
	var echo: String = m.seat.absence(m, i)
	if echo != "":
		m.say("...", "normal", echo)
		await _w(3.2)
	m.sfx.kit("player_leave", -6.0)  # (someone has left)
	m.flashes.story_beat(70.0, 40.0)
	m.sfx.set_cat(cat_left(true))  # the music goes on, and the first time, that voice is not in it any more
	if m.collapse.enabled:m.collapse.finish(m,i)
	m._save()
	busy = false
	if not queue.is_empty():
		get_tree().create_timer(40.0).timeout.connect(func(): if not queue.is_empty(): die(queue.pop_front()))


func _w(t: float) -> void:
	await get_tree().create_timer(t).timeout


func _bo() -> void:
	m.say("Bo's telling the story!", "happy", "Bo: \"...and the ending. The ending is the best part. Your grandma said-\"")
	await _w(2.8)
	m.say("Shh. Bo's tired.", "normal", "Bo: \"-she said-\"")
	await _w(1.6)
	for n in range(6, -1, -1):  # his pips close, one by one, like eyes
		m.die_rects[0].texture = m.A.die(m.FRIENDS[0]["c"].lerp(Color("b8b0b6"), (6 - n) / 6.0), n, n > 0)
		m.sfx.play("blip", -14.0)
		await _w(0.45)
	m.friend_lbl.text = ""
	nap_lbl = Label.new()
	nap_lbl.text = "z z"
	nap_lbl.add_theme_font_size_override("font_size", 16)
	nap_lbl.add_theme_color_override("font_color", Color("7a8fd0"))
	nap_lbl.position = Vector2(8, 40)
	m.die_rects[0].get_parent().add_child(nap_lbl)
	var tw := nap_lbl.create_tween().set_loops()
	tw.tween_property(nap_lbl, "position:y", 36.0, 1.0)
	tw.tween_property(nap_lbl, "position:y", 42.0, 1.0)
	await _w(1.2)
	m.say("He's just napping. Let him nap. ...He's just napping.", "happy")
	await _w(3.5)


func _tilly() -> void:
	m.say("Last page of the scrapbook! Everybody look at Tilly!", "happy", "Tilly: \"Pose! Pose! Get my good side!\"")
	m._hop(1)
	await _w(2.6)
	m.sfx.play("hold", -2.0)
	m.arc.flash_rect.modulate.a = 0.9
	m.arc.flash_rect.create_tween().tween_property(m.arc.flash_rect, "modulate:a", 0.0, 0.7)
	for g in range(1, 4):  # and she keeps smiling. wider. she can't stop.
		m.friend_icons[1].texture = m.A.face_icon(m.FRIENDS[1]["c"], false, 1, false, false, Vector2i.ZERO, g)
		await _w(0.6)
	m.say("Hold still! ...Perfect.", "happy", "Tilly: \"\"")
	await _w(2.4)
	m.say("Now you'll look like that forever.", "normal")
	await _w(3.0)


func _mags() -> void:
	m.say("Mags? Mags, it's your turn.", "happy", "Mags: \"I did the math. Every two runs, one of us goes.\"")
	await _w(3.2)
	m.say("Mags.", "normal", "Mags: \"And it's always the one you lean on. It's always the one you-\"")
	await _w(2.6)
	m.say("Mags. Stop counting.", "normal", "Mags: \"1\"")
	var count := ""
	for k in 22:
		var n := (k + 1) if k < 9 else 8
		count += "%d " % n
		m.friend_lbl.text = "Mags: \"%s\"" % count.strip_edges()
		m.sfx.play("blip", -10.0)
		await _w(maxf(0.07, 0.5 - k * 0.03))
	m.friend_lbl.text = ""
	m.sfx.play("hold", -14.0)
	m.name_lbls[2].text = "#3"
	m.friend_icons[2].texture = m.A.face_icon(Color("b8b0b6"), false, 2)
	await _w(1.6)
	m.say("Numbers are all she ever was.", "happy")
	await _w(3.2)


var door_gap: ColorRect = null
var doorway: Control = null  # the inside of the door: whatever goes in is cut off at the frame


func _make_door() -> void:
	var holder: Control = m.die_rects[0].get_parent().get_parent()
	door_gap = ColorRect.new()
	door_gap.color = Color("0b0709")  # the dark on the other side
	door_gap.size = Vector2(24, 40)
	door_gap.position = Vector2(14, 150)
	door_gap.modulate.a = 0.0
	holder.add_child(door_gap)
	doorway = Control.new()
	doorway.clip_contents = true
	doorway.mouse_filter = Control.MOUSE_FILTER_IGNORE
	doorway.position = door_gap.position
	doorway.size = door_gap.size
	holder.add_child(doorway)
	door = TextureRect.new()
	door.texture = m.props.door_tex()
	door.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	door.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	door.size = Vector2(24, 40)
	door.position = Vector2(14, 150)
	door.modulate.a = 0.0
	holder.add_child(door)


func _biscuit() -> void:
	_make_door()
	door.create_tween().tween_property(door, "modulate:a", 1.0, 1.4)
	door_gap.create_tween().tween_property(door_gap, "modulate:a", 1.0, 1.4)
	m.say("Biscuit? What's wrong, buddy?", "happy", "Biscuit: \"*whine*\"")
	await _w(2.6)
	m.say("There was never a door there. ...Was there?", "normal", "Biscuit: \"*scratch scratch*\"")
	for k in 3:  # he scratches; the door rattles in its frame
		door.position.x = 15.0
		await _w(0.12)
		door.position.x = 13.0
		await _w(0.12)
	door.position.x = 14.0
	await _w(0.6)
	# It opens. By itself. Slowly.
	m.sfx.play("creak", -4.0)
	var open := door.create_tween()
	open.tween_property(door, "scale:x", 0.18, 1.3).set_trans(Tween.TRANS_SINE)
	await open.finished
	var d: TextureRect = m.die_rects[3]
	var home_parent: Control = d.get_parent()
	var home := d.position
	m.name_lbls[3].text = ""
	m.friend_icons[3].modulate.a = 0.0
	# He walks over to it (to just outside the frame, on the right), small enough to fit.
	var gap_c: Vector2 = door_gap.position + door_gap.size * 0.5  # (stage coordinates)
	var outside: Vector2 = gap_c + Vector2(door_gap.size.x * 0.5 + 12, 0) - home_parent.position - d.size * 0.5
	var tw := d.create_tween()
	tw.tween_property(d, "position", Vector2(lerpf(home.x, outside.x, 0.5), home.y - 4), 0.7)
	tw.tween_property(d, "position", Vector2(lerpf(home.x, outside.x, 0.5), home.y), 0.3)
	tw.tween_property(d, "position", outside, 1.0)
	tw.parallel().tween_property(d, "scale", Vector2(0.42, 0.42), 1.0)
	await tw.finished
	await _w(0.4)
	# ...and in. Inside the doorway, so nothing of him shows past the frame.
	d.reparent(doorway)
	var inside: Vector2 = Vector2(doorway.size.x * 0.5, doorway.size.y * 0.55) - d.size * 0.5
	var tw2 := d.create_tween()
	tw2.tween_property(d, "position", inside, 0.7)
	tw2.parallel().tween_property(d, "modulate", Color(0.25, 0.2, 0.22, 1.0), 0.7)
	tw2.tween_property(d, "scale", Vector2(0.2, 0.2), 0.6)  # deeper in than the door is
	tw2.parallel().tween_property(d, "modulate", Color(0, 0, 0, 0), 0.6)  # into the dark
	await tw2.finished
	d.reparent(home_parent, false)
	home_parent.move_child(d, 0)
	d.visible = false
	await _w(0.6)
	# Shut.
	var shut := door.create_tween()
	shut.tween_property(door, "scale:x", 1.0, 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await shut.finished
	m.sfx.play("slam", 0.0)
	var st: Control = m.stage
	var sp := st.position
	for k in 6:
		st.position = sp + Vector2(randf_range(-2, 2), randf_range(-2, 2))
		await _w(0.03)
	st.position = sp
	await _w(0.8)
	m.say("He got out. That happens.", "normal")
	await _w(2.4)
	m.say("...Don't go after him. Nobody goes after him.", "normal")
	await _w(2.0)
	m.sfx.play("breath", -14.0)  # scratching, on the other side
	await _w(1.6)
	# And the door goes. There was never a door there. (It comes back sometimes. Only when it opens.)
	var gone := door.create_tween().set_parallel()
	gone.tween_property(door, "modulate:a", 0.0, 1.8)
	gone.tween_property(door_gap, "modulate:a", 0.0, 1.8)
	await gone.finished
	door.queue_free()
	door_gap.queue_free()
	doorway.queue_free()
	door = null
	door_gap = null
	doorway = null
	await _w(1.2)
	# Then, from where the door was: his die rolls back out. Just the die. Nobody with it.
	var gap_at: Vector2 = Vector2(14, 150) + Vector2(12, 20) - home_parent.position - d.size * 0.5
	d.position = gap_at
	d.scale = Vector2(0.42, 0.42)
	d.modulate = Color(0.3, 0.25, 0.27, 0.0)
	d.visible = true
	m.sfx.play("clack", -10.0)
	var back := d.create_tween().set_parallel()
	back.tween_property(d, "position", home, 1.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	back.tween_property(d, "scale", Vector2.ONE, 1.1)
	back.tween_property(d, "modulate", Color.WHITE, 0.8)
	back.tween_property(d, "rotation", TAU, 1.1)
	await back.finished
	d.rotation = 0.0
	await _w(0.6)
	m.say("...He left his die. Hehe. We still need five. Use it.", "normal")
	await _w(2.4)


func _nib() -> void:
	m.say("Nib? You're being so quiet.", "happy", "Nib: \"it's not your fault. it's h-\"")
	await _w(2.4)
	var ghost := TextureRect.new()
	ghost.texture = m.pip_rect.texture
	ghost.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ghost.stretch_mode = TextureRect.STRETCH_SCALE
	ghost.size = m.pip_rect.size
	ghost.position = m.pip_rect.position
	m.pip_rect.get_parent().add_child(ghost)
	m.pip_rect.modulate.a = 0.0
	var d: TextureRect = m.die_rects[4]
	var over: Vector2 = d.get_parent().position + d.position + d.size * 0.5 - ghost.size * 0.5
	var tw := ghost.create_tween()
	tw.tween_property(ghost, "position", over, 1.2).set_trans(Tween.TRANS_SINE)
	await tw.finished
	m.friend_lbl.text = ""
	for k in 3:
		m.sfx.play("mouth", -6.0)
		await _w(0.7)
	d.texture = m.A.die(Color("eeeaf6"), 0, false)
	m.friend_icons[4].texture = m.A.face_icon(Color("e6e3ee"), false, 4)
	m.name_lbls[4].text = ""
	var back := ghost.create_tween()
	back.tween_property(ghost, "position", m.pip_rect.position, 1.0).set_trans(Tween.TRANS_SINE)
	await back.finished
	ghost.queue_free()
	m.pip_rect.modulate.a = 1.0
	m.pip_rect.self_modulate = Color(0.92, 0.88, 1.0)
	m.say("She's with me now.", "happy")
	await _w(2.4)
	m.say("She was always a little bit me.", "happy")
	await _w(3.0)
