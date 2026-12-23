extends Node
## THE FIVE, LOVED, THEN KILLED (horror-notes Part 2o).
## Stages 1-7: each friend has a small story that moves one step per run (one line per run, on
## the second scored hand). Biscuit finds coins and can be petted (rest the cursor on him).
## When a friend reaches "gone", Pip does it, on screen, once per file (friend_end.gd). They stay dead: nothing in the shop
## brings back somebody Pip has killed (horror.gd return_one). The horror is how gentle the hands are.

const L := preload("res://scripts/lore.gd")
const Body := preload("res://scripts/friend_body.gd")
const End := preload("res://scripts/friend_end.gd")  # what Pip does, with both hands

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
var end: Node                              # the scene, while it plays
var dying := -1                            # it is happening to this one right now (friend_end.gd draws them)
var bodies := [null, null, null, null, null]  # friend_body.gd
var said_this_run := false
var hands_this_run := 0
var queue: Array = []
var pet_t := 0.0
var pet_ready := false  # the cursor has been somewhere else since the last scene
var petted_run := false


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
	for i in 5:
		if i == dying: continue
		var dead := lies_there(i)
		m.friend_icons[i].modulate.a = 0.0 if dead else 1.0      # the little face is for the living. bodies[i] is what is left
		m.name_lbls[i].position.x = 50. if dead else 28.
		if dead:
			m.name_lbls[i].text = "#3" if i == 2 else ""
			m.friend_icons[i].texture = End.picture(m.A, m.FRIENDS[i]["c"], i, "killed", [0, 3, 3, 0, 3][i])
	m.pip_rect.self_modulate = Color(0.92, 0.88, 1.0) if died(4) else Color.WHITE
	if m.morph:
		m.morph.dress_friends()  # what Pip sewed onto them
	for i in 5:
		if is_instance_valid(bodies[i]): bodies[i].queue_free()
		bodies[i] = null
		if i != dying and lies_there(i):
			bodies[i] = Body.new(i, m.friend_icons[i].texture)
			m.friend_icons[i].get_parent().add_child(bodies[i])


## Pip killed this one, and it still lies on the table. (Not while the game pretends that nothing ever happened.)
func lies_there(i: int) -> bool:
	return died(i) and m.hz.gone(i) and m.arc.false_normal <= 0.0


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
	for i in 5:
		if is_instance_valid(bodies[i]): bodies[i].visible = m.friend_icons[i].visible and m.friend_icons[i].self_modulate.a > 0.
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
## Back to the title in the middle of it: the scene stops there. It has happened all the same, and the body is on the board next time.
func leave() -> void:
	if not is_instance_valid(end): return
	end.free()
	if m.collapse.enabled: m.collapse.finish(m, dying)
	dying = -1
	busy = false


func die(i: int, how := "") -> void:
	if died(i):
		return
	if busy or m.scene() or m.phase != "play":
		m.when_quiet(die.bind(i, how), 2.0)  # never in the middle of something else: after it
		return
	busy = true
	dying = i
	m.hz.meta.append("died_%d" % i)
	if m.friendship.enabled:m.friendship.leaving(m,i,how)
	if m.collapse.enabled:m.collapse.begin(m,i,how)
	# For a moment they're back: alive, like nothing happened. Then Pip does it.
	m.friend_icons[i].texture = m.A.face_icon(m.FRIENDS[i]["c"], false, i)
	m.name_lbls[i].text = m.FRIENDS[i]["n"]
	m.name_lbls[i].modulate = Color.WHITE
	m.die_rects[i].texture = m.A.die(m.FRIENDS[i]["c"], 6 if m.cur[0] >= 0 else 0, m.cur[0] >= 0)
	m.die_rects[i].modulate = Color.WHITE
	end = End.new()
	end.turned = func():                  # the table only turns when the game does
		if m.campaign.live(): m.flashes.story_beat(90., 45.)
		else: m.flashes.big_mark()
	m.add_child(end)
	if is_instance_valid(bodies[i]): bodies[i].hide()
	await end.run(m, i)
	dying = -1
	if how == "sold":
		m.say("You signed it.", "normal")
	m._rebuild_faces()
	m.refresh()
	end.queue_free()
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
