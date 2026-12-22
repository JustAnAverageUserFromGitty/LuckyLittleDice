extends Node
## ANIMATION GONE WRONG (horror-notes Part 2l). The cute animation, corrupted, never replaced.
## Most of the time everything moves normally. Runs AFTER main._process each frame (it's main's child),
## so it bends what main just set: a bob, a blink, a rotation. Never on calm runs or in relax windows.
## The sin signatures (Part 2k) live here too, each getting worse as that friend fades.
## Only in-game data: the mouse position inside the game window, and the save.

const L := preload("res://scripts/lore.gd")
const A := preload("res://scripts/art.gd")

var m  # main.gd
var t := 0.0
var idle := 0.0
var cache := {}
var hist: Array = []  # [time, mouse] for eyes that follow a beat late
var dirty := [false, false, false, false, false]  # a friend's face was swapped by us and needs restoring
var pip_dirty := false

# General events
var ev_t := 30.0  # seconds until the next small event
var sync_left := 0.0  # everyone bobs together; one lags half a beat
var sync_who := -1
var turn_who := -1
var smear := 0  # frames of a wrong pose left
var smear_on := false
var blink_was := false
var stuck_who := -1  # phase 4: one friend keeps looking where the cursor WAS
var stuck_at := Vector2.ZERO
var stuck_left := 0.0
var twitch_t := 3.0
# Sins
var bo_hold := 0.0  # Bo has stopped breathing
var gasp := 0.0
var tilly_left := 0.0
var tilly_grin := 0
var mags_target := -1
var mags_left := 0.0
var chew_left := 0.0
var crumbs: Array = []
var pip_hole: ColorRect  # once: a pip missing from a die, right after Biscuit chewed
var quit_hover := false
var greed_tick := 0.0
var greed_extra := 0
var trail_left := 0.0
var trail: Array = []
var layer: CanvasLayer
var trail_node: Node2D
var dev_force := ""  # developer panel: run this one now
var trail_shown := false
var fake_mouse = null  # tests only: pretend the cursor is here (never moves the real one)


func build(main) -> void:
	m = main
	layer = CanvasLayer.new()
	layer.layer = 85
	add_child(layer)
	trail_node = Node2D.new()
	trail_node.draw.connect(_draw_trail)
	layer.add_child(trail_node)
	m.pip_rect.pivot_offset = m.pip_rect.size / 2.0
	for ic in m.friend_icons:
		ic.pivot_offset = ic.size / 2.0
	for d in m.die_rects:
		d.pivot_offset = d.size / 2.0
	_hook_quit_buttons(m.menus)


## Every "Quit" button anywhere in the menus: hovering it is noticed.
func _hook_quit_buttons(n: Node) -> void:
	for c in n.get_children():
		if c is Button and (c as Button).text.begins_with("Quit"):
			c.mouse_entered.connect(_quit_enter)
			c.mouse_exited.connect(_quit_exit)
		_hook_quit_buttons(c)


func _notification(what: int) -> void:
	# The mouse left the window near the top right: toward the window's own close button.
	if what == NOTIFICATION_WM_MOUSE_EXIT and m and m.get_viewport():
		var p: Vector2 = hist[-1][1] if not hist.is_empty() else Vector2.ZERO
		if p.y < 24.0 and p.x > 520.0:
			_quit_enter()
			get_tree().create_timer(1.2).timeout.connect(_quit_exit)


func ph() -> int:
	return L.phase_of(m.srun())


## Is anything strange allowed to move right now? (calm runs, relax windows, the shop: no)
func live() -> bool:
	return not m.flashes.calm and not m.flashes.relaxing and m.phase == "play" \
		and not m.menus.title.visible and m.hz != null


func cute() -> bool:
	return m.hz.level() == 0


func _tex(key: String, make: Callable) -> Texture2D:
	if not cache.has(key):
		cache[key] = make.call()
	return cache[key]


func face(i: int, look := Vector2i.ZERO, grin := 0, sin := false) -> Texture2D:
	var c: Color = m._fcolor(i)
	return _tex("f%d_%s_%d_%d_%d_%s" % [i, c.to_html(), look.x, look.y, grin, sin], func():
		return A.face_icon(c, false, i, m.hz.replaced[i], sin, look, grin))


func on_new_run() -> void:
	cache.clear()
	stuck_who = -1
	bo_hold = 0.0
	tilly_left = 0.0
	if pip_hole:
		pip_hole.queue_free()
		pip_hole = null


func on_roll() -> void:
	idle = 0.0
	if pip_hole:
		pip_hole.queue_free()
		pip_hole = null


func on_hold(i: int) -> void:
	mags_target = i  # Mags turns to watch whoever you lean on


## After the dice settle. Sometimes one doesn't stay settled.
func on_roll_done() -> void:
	if ph() < 3 or not live() or m.last_rolled.is_empty():
		return
	var chance := 0.06 if ph() == 3 else 0.1
	if dev_force == "tip" or (randf() < chance and m.flashes.can_beat()):
		dev_force = ""
		_tip(m.last_rolled.pick_random())


## A die lands, settles... then slowly tips over onto a different face.
var tip_motion: Tween
var tip_die: TextureRect
var tip_id := 0

func cancel_tip() -> void:
	tip_id += 1
	if tip_motion and tip_motion.is_valid():
		tip_motion.kill()
	if is_instance_valid(tip_die):
		tip_die.rotation = 0.0
	tip_die = null


func _tip(i: int) -> void:
	cancel_tip()
	var token := tip_id
	m.flashes.beat(40.0, 15.0)
	m.flashes.seen("anim_tip")
	var was: int = m.cur[i]
	if m.fears.active != null:
		return  # the dice are already strange enough
	await get_tree().create_timer(randf_range(1.4, 2.4)).timeout
	if token != tip_id or m.scene() or m.phase != "play" or m.busy or m.held[i] or m.cur[i] != was:
		return
	var d: TextureRect = m.die_rects[i]
	var dir := 1.0 if randf() < 0.5 else -1.0
	var tw := create_tween()
	tip_motion = tw
	tip_die = d
	tw.tween_property(d, "rotation", 0.22 * dir, 1.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.tween_property(d, "rotation", PI / 2.0 * dir, 0.12)
	await tw.finished
	if token != tip_id:
		return
	tip_die = null
	if m.scene() or m.phase != "play" or m.busy or m.held[i] or m.cur[i] != was:
		d.rotation = 0.0
		return
	var faces := []
	for k in 6:
		if k != was:
			faces.append(k)
	m.cur[i] = faces.pick_random()
	d.rotation = 0.0
	m.sfx.play("clack", -10.0)
	m.refresh()


func _quit_enter() -> void:
	quit_hover = true
	if not m or not m.hz or m.flashes.calm or ph() < 2:
		return
	# Pip wants to be wanted. Each time you reach for Quit, Pip is a little bigger. Saved. Never mentioned.
	m.hz.answers["lean"] = mini(12, int(m.hz.answers.get("lean", 0)) + 1)
	m.flashes.seen("anim_lean")


func _quit_exit() -> void:
	quit_hover = false
	if greed_extra > 0:
		greed_extra = 0
		m.refresh()


## On the avaritia reveal: the cursor leaves a faint trail, like grasping fingers.
func greed_trail() -> void:
	trail_left = 4.0
	trail.clear()


func _process(delta: float) -> void:
	if not m or not m.hz:
		return
	t += delta
	idle += delta
	var mouse: Vector2 = m.get_viewport().get_mouse_position() if fake_mouse == null else fake_mouse
	if not hist.is_empty() and mouse.distance_to(hist[-1][1]) > 0.5:
		idle = 0.0
	hist.append([t, mouse])
	while hist.size() > 2 and hist[0][0] < t - 4.0:
		hist.pop_front()
	_pip_lean(delta)
	_greed(delta)
	_trail_tick(delta)
	_crumbs_tick(delta)
	if not live() or m.staring or m.smack.active or m.morph.busy or m.props.visiting:
		_restore()
		return
	var p := ph()
	if p < 2:
		return
	ev_t -= delta
	if ev_t <= 0.0 or dev_force in ["sync", "turn", "blink", "smear", "stuck", "gasp", "pose", "watch", "chew"]:
		var force := dev_force
		dev_force = ""
		ev_t = {2: randf_range(35.0, 70.0), 3: randf_range(22.0, 45.0)}.get(p, randf_range(18.0, 38.0))
		_event(force)
	_bob(delta)
	_blink()
	_eyes(delta)
	_dice_twitch(delta)
	if smear > 0:
		smear -= 1
		if smear == 0:
			m.pip_rect.flip_v = false
			m.pip_rect.scale = Vector2.ONE * _lean_scale()


## Pick one small wrong thing, favouring what this player has seen least.
func _event(force: String) -> void:
	var p := ph()
	var opts := ["sync", "turn", "blink"]
	if p >= 3:
		opts += ["smear", "pose", "watch", "chew"]
		if m.hz.fade[0] > 0 or p >= 4:
			opts.append("gasp")
	if p >= 4:
		opts.append("stuck")
	var e: String = force if force != "" else m.flashes.fresh(opts.map(func(o): return "anim_" + o)).trim_prefix("anim_")
	if force == "" and not m.flashes.can_beat() and e in ["gasp", "pose", "chew"]:
		e = "sync"  # the bigger ones wait for a quiet moment
	m.flashes.seen("anim_" + e)
	match e:
		"sync":
			sync_left = 6.0
			sync_who = randi() % 5
		"turn":
			_turn(randi() % 5)
		"blink":
			blink_was = false
			m.blink_t = minf(m.blink_t, 0.05)  # blink now, and it'll be a wrong one
			_wrong_blink_next = true
		"smear":
			if m.menus.flashes_ok:
				smear_on = true
		"stuck":
			stuck_who = randi() % 5
			stuck_at = mouse_late(0.0)
			stuck_left = 9.0
		"gasp":
			bo_hold = randf_range(3.0, 4.5)
		"pose":
			tilly_left = 4.0
			tilly_grin = 0
			m.flashes.beat(20.0, 8.0)
		"watch":
			mags_left = 12.0
		"chew":
			chew_left = 2.8
			m.flashes.beat(25.0, 8.0)


var _wrong_blink_next := false


func mouse_late(lag: float) -> Vector2:
	for k in range(hist.size() - 1, -1, -1):
		if hist[k][0] <= t - lag:
			return hist[k][1]
	return hist[0][1] if not hist.is_empty() else Vector2.ZERO


## A head turn that overshoots and corrects with a little snap, like something heavier is inside.
func _turn(i: int) -> void:
	if i == turn_who:
		return
	turn_who = i
	var ic: TextureRect = m.friend_icons[i]
	var dir := 1.0 if randf() < 0.5 else -1.0
	var tw := create_tween()
	tw.tween_property(ic, "rotation", 0.5 * dir, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(ic, "rotation", 0.3 * dir, 0.04)  # snap back: too heavy, too fast
	tw.tween_interval(1.3)
	tw.tween_property(ic, "rotation", 0.0, 0.5).set_trans(Tween.TRANS_SINE)
	tw.tween_callback(func(): turn_who = -1)


## Bobbing: out of sync, too perfect, Bo's slowing breath, Tilly posing, Biscuit chewing, Nib trembling.
func _bob(delta: float) -> void:
	var p := ph()
	sync_left = maxf(0.0, sync_left - delta)
	var session_min: float = float(m.hz.session_runs) * 3.0  # (about 3 minutes a run)
	for i in 5:
		var ic: TextureRect = m.friend_icons[i]
		var hop: float = round(sin(m.friend_hop[i] * PI) * 6.0)
		var still: bool = m.quiet(i)
		# Too perfect: a copy bobs in straight lines, exactly repeating. Robotic next to the real ones.
		if m.hz.replaced[i] and not still:
			var tri: float = absf(fmod(t * 0.95 + i * 0.2, 2.0) - 1.0) * 2.0 - 1.0
			ic.position.y = 64.0 + roundf(tri) - hop
		# Out of sync: everyone in time, except one, half a beat late, who snaps back at the end.
		if sync_left > 0.0 and not still:
			var late := PI if i == sync_who and sync_left > 0.6 else 0.0
			ic.position.y = 64.0 + roundf(sin(t * 3.0 - late)) - hop
		ic.position.x = 2.0
		ic.scale = Vector2.ONE
	# Bo / sloth: breathing slows across a long session. Late, it stops. Then a gasp.
	var bo: TextureRect = m.friend_icons[0]
	var rate := lerpf(2.2, 0.7, clampf(session_min / 60.0, 0.0, 1.0)) * (0.7 if m.hz.fade[0] > 0 else 1.0)
	if bo_hold > 0.0:
		bo_hold -= delta
		if bo_hold <= 0.0:
			m.sfx.play("breath", -8.0)
			gasp = 1.0
			m.flashes.beat(25.0, 10.0)
	elif gasp > 0.0:
		gasp = maxf(0.0, gasp - delta * 2.2)
		bo.scale = Vector2(1.0 + 0.22 * gasp, 1.0 + 0.3 * gasp)
	elif not m.hz.gone(0):
		bo.scale = Vector2(1.0, 1.0 + 0.045 * (0.5 + 0.5 * sin(t * rate)))
	# Tilly / pride: the grin widens a pixel at a time, and she turns to face the screen. Posing.
	if tilly_left > 0.0 and cute() and m.hz.fade[1] < 2:
		tilly_left -= delta
		var cap := clampi(2 + m.hz.fade[1] + (1 if ph() >= 4 else 0), 2, 4)
		tilly_grin = mini(cap, int((4.0 - tilly_left) / 0.6))
		var ti: TextureRect = m.friend_icons[1]
		ti.texture = face(1, Vector2i.ZERO, tilly_grin)
		ti.scale = Vector2.ONE * (1.0 + 0.16 * clampf((4.0 - tilly_left) * 2.0, 0.0, 1.0))
		ti.rotation = 0.0
		dirty[1] = true
		if tilly_left <= 0.0:
			_restore_face(1)
	# Biscuit / gluttony: chewing. Crumbs like dice pips. Once, ever, a die is missing a pip after.
	if chew_left > 0.0:
		chew_left -= delta
		var bi: TextureRect = m.friend_icons[3]
		bi.scale = Vector2(1.0 + 0.05 * sin(t * 40.0), 1.0 - 0.08 * absf(sin(t * 20.0)))
		if randf() < 0.12:
			_crumb(bi)
		if chew_left <= 0.0 and not m.hz.meta.has("pip_eaten") and ph() >= 3:
			m.hz.meta.append("pip_eaten")
			_eat_pip()
	# Nib: a faint tremble. On rare frames the bangs part: just a child's eyes. (Nib has no sin. Part 2k.)
	if not m.hz.gone(4) and (ph() >= 3 or m.hz.fade[4] > 0):
		var ni: TextureRect = m.friend_icons[4]
		if randf() < 0.06:
			ni.position.x = 2.0 + (1.0 if randf() < 0.5 else -1.0)
		if cute() and m.hz.fade[4] < 2:
			if randf() < 0.0008:
				ni.texture = face(4, Vector2i.ZERO, 0, true)
				dirty[4] = true
				get_tree().create_timer(0.07).timeout.connect(func(): _restore_face(4))


func _crumb(from: TextureRect) -> void:
	var c := ColorRect.new()
	c.color = Color("fff6ea")
	c.size = Vector2(4, 4)
	var dot := ColorRect.new()
	dot.color = Color("2b1d2e")
	dot.size = Vector2(2, 2)
	dot.position = Vector2(1, 1)
	c.add_child(dot)
	layer.add_child(c)
	c.position = from.get_global_transform_with_canvas().origin + Vector2(randf_range(8, 16), 20)
	crumbs.append([c, randf_range(18.0, 30.0)])


func _crumbs_tick(delta: float) -> void:
	for k in range(crumbs.size() - 1, -1, -1):
		var c: ColorRect = crumbs[k][0]
		c.position.y += crumbs[k][1] * delta
		c.modulate.a -= delta * 0.9
		if c.modulate.a <= 0.0:
			c.queue_free()
			crumbs.remove_at(k)


## A pip is gone from one of the dice on the table. Just for this hand.
func _eat_pip() -> void:
	if m.cur[0] < 0:
		return
	var order := range(5)
	order.shuffle()
	for i in order:
		var d: TextureRect = m.die_rects[i]
		if not d.texture:
			continue
		var im: Image = d.texture.get_image()
		for sy in [4, 10, 16]:
			for sx in [4, 10, 16]:
				if im.get_pixel(sx + 1, sy + 1).v < 0.35:
					pip_hole = ColorRect.new()
					pip_hole.color = im.get_pixel(8, 8)
					pip_hole.position = Vector2(sx, sy) * (d.size.x / 24.0)
					pip_hole.size = Vector2(4, 4) * (d.size.x / 24.0)
					d.add_child(pip_hole)
					m.flashes.beat(30.0, 12.0)
					return


## Wrong blinks: eyelids closing from the bottom up, or a blink held a few frames too long.
func _blink() -> void:
	var blinking: bool = m.pip_rect.texture == m.pip_tex["blink"]
	if blinking and not blink_was and _wrong_blink_next:
		_wrong_blink_next = false
		if m.alive.form in ["drawn", "final"]: m.alive.lid_kind = "under"          # it has lids of its own: they come up from below
		elif cute() and randf() < 0.55 and not m.pip_changed():
			m.pip_rect.texture = _tex("pip_blink_up", func(): return A.pip("blink_up"))
			pip_dirty = true
		m.blink_t = randf_range(0.25, 0.45)  # held too long
	blink_was = blinking


## Eyes follow the cursor a beat late (phase 3+). Mags watches whoever you rely on. In phase 4, one
## friend keeps looking where the cursor was.
func _eyes(delta: float) -> void:
	var p := ph()
	var late := mouse_late(0.45)
	stuck_left = maxf(0.0, stuck_left - delta)
	if stuck_left <= 0.0:
		stuck_who = -1
	if mags_left > 0.0:
		mags_left -= delta
	var mags_on: bool = p >= 3 and (mags_left > 0.0 or (p >= 4 and m.hz.fade[2] > 0))
	if mags_on and mags_target < 0:
		var fav := 0
		for i in 5:
			if m.hz.use[i] > m.hz.use[fav]:
				fav = i
		mags_target = fav if fav != 2 else 1
	for i in 5:
		if i == 1 and tilly_left > 0.0:
			continue
		var ic: TextureRect = m.friend_icons[i]
		var look := Vector2i.ZERO
		var center: Vector2 = ic.get_global_transform_with_canvas().origin + ic.size / 2.0
		if i == 2 and mags_on and mags_target >= 0 and mags_target != 2:
			look = Vector2i(signi(mags_target - 2), 0)
			ic.rotation = lerpf(ic.rotation, 0.14 * signf(mags_target - 2), delta * 1.5)
		elif p >= 3:
			var aim := stuck_at if i == stuck_who else late
			var dv := aim - center
			if dv.length() > 28.0:
				look = Vector2i(signi(int(dv.x)) if absf(dv.x) > 20.0 else 0, signi(int(dv.y)) if absf(dv.y) > 30.0 else 0)
		if i == 2 and not mags_on and turn_who != 2:
			ic.rotation = lerpf(ic.rotation, 0.0, delta * 2.0)
		if look != Vector2i.ZERO and cute() and m.hz.fade[i] < 2:
			ic.texture = face(i, look)
			dirty[i] = true
		elif dirty[i]:
			_restore_face(i)
	# Pip's eyes too (only the cute Pip: the realistic one has its own eyes).
	if p >= 3 and m.pip_expr == "normal" and m.hz.level() == 0 and m.meta.loss() == 0.0:
		var pc: Vector2 = m.pip_rect.get_global_transform_with_canvas().origin + m.pip_rect.size / 2.0
		var dv := late - pc
		var look := Vector2i(signi(int(dv.x)) if absf(dv.x) > 40.0 else 0, signi(int(dv.y)) if absf(dv.y) > 40.0 else 0)
		var cur_t: Texture2D = m.pip_rect.texture
		if cur_t == m.pip_tex["normal"] or (pip_dirty and cur_t != m.pip_tex["blink"]):
			m.pip_rect.texture = m.pip_tex["normal"] if look == Vector2i.ZERO or not m.touch.drawn() or m.alive.form == "drawn" else _tex("pip_l%d_%d" % [look.x, look.y], func(): return A.pip("normal", look))
			pip_dirty = look != Vector2i.ZERO
	# A smear: one wrong frame hidden inside Pip's bob (the mouth where the eyes should be).
	if smear_on and absf(cos(t * 2.6)) > 0.97:
		smear_on = false
		smear = 1
		m.pip_rect.flip_v = true
		m.pip_rect.scale = Vector2(0.82, 1.3)


## Phase 4: a die twitches on its own while you sit still.
func _dice_twitch(delta: float) -> void:
	if ph() < 4 or idle < 7.0 or m.cur[0] < 0 or m.busy:
		return
	twitch_t -= delta
	if twitch_t <= 0.0:
		twitch_t = randf_range(2.0, 5.0)
		var i := randi() % 5
		if not m.held[i]:
			var d: TextureRect = m.die_rects[i]
			var tw := create_tween()
			tw.tween_property(d, "rotation", randf_range(-0.12, 0.12), 0.03)
			tw.tween_property(d, "rotation", 0.0, 0.05)


## Pip / desire: a little bigger every time you reach for Quit, leaning in while you hover.
func _lean_scale() -> float:
	return 1.0 + 0.018 * float(m.hz.answers.get("lean", 0)) if m.hz else 1.0


func _pip_lean(delta: float) -> void:
	if m.smack.active or smear > 0:
		return
	var want := _lean_scale()
	if quit_hover and ph() >= 2 and not m.flashes.calm:
		want += 0.1
	var s := lerpf(m.pip_rect.scale.x, want, delta * (1.2 if quit_hover else 3.0))
	m.pip_rect.scale = Vector2(s, s)


## The player / greed: while you hover Quit, the coins tick up by themselves. Stay. Look what you'd lose.
func _greed(delta: float) -> void:
	if not quit_hover or ph() < 3 or m.flashes.calm or m.phase == "over":
		return
	greed_tick -= delta
	if greed_tick <= 0.0:
		greed_tick = 0.4
		greed_extra += 1
		m.coin_lbl.text = str(m.coins + greed_extra)
		m.sfx.play("coin", -18.0)


func _trail_tick(delta: float) -> void:
	if trail_left <= 0.0:
		return
	trail_left -= delta
	var mouse: Vector2 = m.get_viewport().get_mouse_position() if fake_mouse == null else fake_mouse
	if trail.is_empty() or mouse.distance_to(trail[-1]) > 6.0:
		trail.append(mouse)
		if trail.size() > 14:
			trail.pop_front()
	if trail_left <= 0.0:
		trail.clear()
	trail_node.queue_redraw()


func _draw_trail() -> void:
	for k in trail.size():
		var a := float(k + 1) / trail.size() * 0.28 * clampf(trail_left, 0.0, 1.0)
		var p: Vector2 = trail[k]
		var col := Color("3d2a30", a)
		# A little hand reaching: a palm and four thin fingers.
		trail_node.draw_rect(Rect2(p + Vector2(-2, 0), Vector2(5, 3)), col)
		for f in 4:
			trail_node.draw_rect(Rect2(p + Vector2(-2 + f + f * 0.4, -4 - (f % 2)), Vector2(1, 4 + (f % 2))), col)


func _restore_face(i: int) -> void:
	dirty[i] = false
	var has_face: bool = m.hz.fade[i] < 2
	if m.hz.level() == 0 and has_face:
		m.friend_icons[i].texture = A.face_icon(m._fcolor(i), false, i, m.hz.replaced[i])
	m.friend_icons[i].scale = Vector2.ONE


func _restore() -> void:
	for i in 5:
		if m.morph.watching:
			continue
		if not m.staring:
			m.friend_icons[i].position.x = 2.0
			m.friend_icons[i].scale = Vector2.ONE
		if dirty[i] and not m.staring:
			_restore_face(i)
	if pip_dirty and not m.staring and m.pip_rect.texture != m.pip_tex["blink"]:
		m.pip_rect.texture = m.pip_tex[m.pip_expr]
		pip_dirty = false
	if smear > 0:
		smear = 0
		m.pip_rect.flip_v = false
