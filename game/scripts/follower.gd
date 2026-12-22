extends Node
## THE FOLLOWER (from you: "make it so the player can hear it a bit, or maybe see it, out of the
## corner of the screen. But not right behind them unless it's killing them.")
##  - Something stands just past the edge of the screen. Only a sliver shows, for a second.
##  - It is always on the side AWAY from your mouse: the corner you aren't looking at.
##  - Move your mouse towards it and it's gone, instantly. You never get a proper look.
##  - Sometimes you only hear it: two or three soft footsteps on one side.
##  - Each phase it peeks a little further in. Phase 4: one pale eye.
##  - The only time you see all of it is when Pip's Glow runs out (it is right there, then dark).
## Never mentioned by Pip. Never explained.

const L := preload("res://scripts/lore.gd")

var m  # main.gd
var layer: CanvasLayer
var fig: TextureRect
var side := 0  # -1 left, 1 right
var showing := false
var hold := 0.0
var timer := 120.0
var steps_left := 0
var step_t := 0.0
var player: AudioStreamPlayer
var panner: AudioEffectPanner
var tex_plain: ImageTexture
var tex_eye: ImageTexture


func build() -> void:
	layer = CanvasLayer.new()
	layer.layer = 80
	add_child(layer)
	tex_plain = ImageTexture.create_from_image(figure(false))
	tex_eye = ImageTexture.create_from_image(figure(true))
	fig = TextureRect.new()
	fig.texture = tex_plain
	fig.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fig.stretch_mode = TextureRect.STRETCH_SCALE
	fig.size = Vector2(120, 270)  # 40x90 pixels, shown 3x like the dice
	fig.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fig.visible = false
	layer.add_child(fig)
	# Footsteps get their own bus with a panner, so they come from one side.
	var bi := AudioServer.get_bus_index("Follow")
	if bi == -1:
		AudioServer.add_bus()
		bi = AudioServer.bus_count - 1
		AudioServer.set_bus_name(bi, "Follow")
		panner = AudioEffectPanner.new()
		AudioServer.add_bus_effect(bi, panner)
		var lp := AudioEffectLowPassFilter.new()
		lp.cutoff_hz = 900.0  # muffled, like it's in the next room
		AudioServer.add_bus_effect(bi, lp)
	else:
		panner = AudioServer.get_bus_effect(bi, 0)
	player = AudioStreamPlayer.new()
	player.bus = "Follow"
	add_child(player)
	timer = randf_range(60.0, 120.0)


## A dark shape, head and shoulders: head tilted a little, one shoulder higher than the other,
## hair hanging past the jaw, the screen's faint light along one edge. eye=true: one pale eye.
static func figure(eye: bool) -> Image:
	var im := Image.create_empty(40, 90, false, Image.FORMAT_RGBA8)
	var col := Color("1a1218")
	var rim := Color("3a2c38")
	var rng := RandomNumberGenerator.new()
	rng.seed = 4812
	for y in 90:
		for x in 40:
			var tilt := (y - 18) * 0.12  # the head leans
			var head := Vector2((x - 20 - tilt) / 9.0, (y - 18) / 11.5).length()
			var neck := y >= 27 and y < 37 and absf(x - 21) < 4.5
			var sh := 34.0 + (x - 20) * 0.08  # one shoulder higher
			var body := y >= sh and absf(x - 20) < 8 + minf(y - sh, 13) * 1.05
			var hw := absf(x - 20 - tilt)
			var hair := y > 10 and y < 40 - hw * 0.4 and (hw < 9.8 or (hw < 11.0 and rng.randf() < 0.5))  # solid, a few loose strands at the edge
			if head < 1.0 or neck or body or hair:
				var a := clampf(1.0 - (y - 58) / 32.0, 0.0, 1.0) if y > 58 else 1.0
				var c := col
				if x > 26 and (head < 1.0 and head > 0.78 or (body and absf(x - 20) > 6 + minf(y - sh, 13) * 1.05)):
					c = rim  # light from your screen along one edge
				im.set_pixel(x, y, Color(c, a))
	if eye:
		im.set_pixel(16, 17, Color("e8dde0"))
		im.set_pixel(17, 17, Color("e8dde0"))
		im.set_pixel(17, 18, Color("8a7e82"))
	return im


func _gap(ph: int) -> float:
	match ph:
		2:
			return randf_range(90.0, 180.0)
		3:
			return randf_range(70.0, 130.0)
	return randf_range(90.0, 170.0)  # late: rarer, so it never becomes wallpaper


func _process(delta: float) -> void:
	if m == null or m.menus == null:
		return
	_steps_tick(delta)
	if showing:
		hold -= delta
		var mx: float = m.get_local_mouse_position().x
		var looking := (side < 0 and mx < 200.0) or (side > 0 and mx > 440.0)
		if looking or hold <= 0.0 or m.menus.blocking():
			_hide(looking)
		return
	var playing: bool = m.phase in ["play", "shop"] and not m.menus.blocking() and not m.menus.title.visible
	var ph := L.phase_of(m.srun())
	if not playing or ph < 3 or not m.flashes.can_beat():
		return
	timer -= delta
	if timer <= 0.0:
		timer = _gap(ph)
		# Footsteps only, at first ("what is going on?"). Seen at the edge from "uncomfortable" on.
		var see_chance: float = 0.0 if m.arc_stage() < 8 else (0.55 if ph == 3 else 0.7)
		if randf() < see_chance:
			peek()
		else:
			footsteps(_away_side())


## The side you aren't looking at.
func _away_side() -> int:
	return 1 if m.get_local_mouse_position().x < 320.0 else -1


## Show a sliver of it at the edge, on the side away from your mouse.
func peek(force_side := 0) -> void:
	var ph := maxi(2, L.phase_of(m.srun()))
	side = force_side if force_side != 0 else _away_side()
	var sliver: float = {2: 9.0, 3: 17.0}.get(ph, 26.0)  # never too much: you should doubt you saw it
	fig.texture = tex_eye if ph >= 4 else tex_plain
	fig.flip_h = side < 0
	fig.size = Vector2(120, 270)
	# The head is 33..87 px across the 120 px picture: line it up so `sliver` px of head shows.
	fig.position = Vector2(-87.0 + sliver if side < 0 else 607.0 - sliver, randf_range(90.0, 130.0))
	fig.modulate = Color(1, 1, 1, 0.0)
	fig.visible = true
	showing = true
	m.flashes.seen("peek")
	m.flashes.beat(40.0, 15.0)
	hold = randf_range(0.8, 1.6)
	var tw := create_tween()
	tw.tween_property(fig, "modulate:a", 0.65, 0.35)
	m.weird()
	if randf() < 0.5:
		footsteps(side, 2)


func _hide(snap: bool) -> void:
	showing = false
	if snap:
		fig.visible = false  # you looked: it's simply not there any more
		return
	var tw := create_tween()
	tw.tween_property(fig, "modulate:a", 0.0, 0.25)
	tw.tween_callback(func(): fig.visible = showing)


## A few soft footsteps from one side.
func footsteps(s: int, n := 0) -> void:
	if panner:
		panner.pan = 0.85 * s
	steps_left = n if n > 0 else randi_range(2, 4)
	m.flashes.beat(25.0, 8.0)
	step_t = 0.0


func _steps_tick(delta: float) -> void:
	if steps_left <= 0:
		return
	step_t -= delta
	if step_t <= 0.0:
		step_t = randf_range(0.45, 0.6)
		steps_left -= 1
		if m.sfx.streams.has("step") and m.sfx.sfx_vol > 0.001:
			player.stream = m.sfx.streams["step"]
			player.volume_db = -14.0 + linear_to_db(m.sfx.sfx_vol)
			player.pitch_scale = randf_range(0.92, 1.05)
			player.play()


## Glow ran out (phase 3+): the one time you see it properly. It's right there. Then dark.
func caught(force := false) -> void:
	# Fully seen ONCE, ever (THE ARC: "I am scared, help"), and only as a rationed big moment.
	if not force and (m.arc_stage() < 10 or m.hz.meta.has("follower_seen") or not m.flashes.big_ok()):
		return
	if not m.hz.meta.has("follower_seen"):
		m.hz.meta.append("follower_seen")
	m.flashes.big_mark()
	m.hide_cursor(true)  # nothing of yours on the screen: just it
	showing = false
	fig.texture = tex_eye
	fig.flip_h = false
	fig.size = Vector2(240, 540)
	fig.position = Vector2(200, 30)
	fig.modulate = Color(1, 1, 1, 0.95)
	fig.visible = true
	m.weird()
	await get_tree().create_timer(0.35).timeout
	fig.visible = false
	await get_tree().create_timer(1.2).timeout  # (the dark after)
	m.hide_cursor(false)
