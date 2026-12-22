extends Node
## THE SIDE PANEL IS ALIVE.
## - Hearts (hands) beat. Early: a cute little wave, one after another. Later: all together, faster
##   with dread, a lub-dub. Lose a hand and that heart pops and deflates.
## - Roll dice tumble when you use a roll, and fidget now and then.
## - The coin flips when your coins change, and glints.
## - Stage 9+: they stop being drawings. A real heart, an old ivory die, a worn coin (photos from
##   game/art/real/ if they exist, else drawn "too real"). From then on the heartbeat can be heard.

const RA := preload("res://scripts/real_art.gd")
const REAL_FROM := 9

var m  # main
var t := 0.0
var beat := 0.0
var last_hands := -1
var last_rolls := -1
var last_coins := -1
var real := false
var pixel := {}  # the original drawings, to go back to (new file, the false normal)
var fidget_t := 3.0
var _thumped := false


func _ready() -> void:
	set_process(true)


func coin_icon() -> TextureRect:
	return m.coin_lbl.get_parent().get_child(1)


func is_real() -> bool:
	if m.arc and m.arc.false_normal > 0.0:
		return false
	return m.arc_stage() >= REAL_FROM


func _style() -> void:
	var want := is_real()
	if want == real:
		return
	real = want
	if pixel.is_empty():
		for k in ["hearttrue", "heartfalse", "rolltrue", "rollfalse", "coin"]:
			pixel[k] = m.icon_tex[k]
	if real:
		var heart: Texture2D = RA.photo_icon("heart")
		var used: Texture2D = RA.photo_icon("heart_used")
		var dice: Texture2D = RA.photo_icon("die", 48, false)
		var coin: Texture2D = RA.photo_icon("coin")
		m.icon_tex["hearttrue"] = heart if heart else RA.heart(true)
		m.icon_tex["heartfalse"] = used if used else (_grey(heart) if heart else RA.heart(false))
		m.icon_tex["rolltrue"] = dice if dice else RA.die(true)
		m.icon_tex["rollfalse"] = _grey(dice) if dice else RA.die(false)
		m.icon_tex["coin"] = coin if coin else RA.coin()
	else:
		for k in pixel:
			m.icon_tex[k] = pixel[k]
	coin_icon().texture = m.icon_tex["coin"]
	m.refresh()


static func _grey(tex: Texture2D) -> ImageTexture:
	var im := tex.get_image()
	im.convert(Image.FORMAT_RGBA8)
	for y in im.get_height():
		for x in im.get_width():
			var c := im.get_pixel(x, y)
			var g := c.get_luminance() * 0.8
			im.set_pixel(x, y, Color(g, g * 0.97, g * 0.98, c.a))
	return ImageTexture.create_from_image(im)


## lub-dub: two bumps per beat.
static func pulse(ph: float) -> float:
	var a := maxf(0.0, 1.0 - absf(ph - 0.08) / 0.08)
	var b := maxf(0.0, 1.0 - absf(ph - 0.3) / 0.09) * 0.7
	return maxf(a, b)


func _process(delta: float) -> void:
	if m == null or m.hz == null or m.hand_icons.is_empty():
		return
	t += delta
	_style()
	var st: int = m.arc_stage()
	var dread: float = m.flashes.dread if m.flashes else 0.0
	var bpm := (54.0 if not real else 66.0) + dread * 0.5 + maxf(0.0, st - 6) * 6.0
	var before := fmod(beat, 1.0)
	beat += delta * bpm / 60.0
	var ph := fmod(beat, 1.0)
	if real and ph < before and dread > 25.0 and m.phase == "play":
		m.sfx.play("thump", -20.0 + minf(8.0, dread * 0.1))
	# Hearts.
	for i in m.hand_icons.size():
		var ic: TextureRect = m.hand_icons[i]
		ic.pivot_offset = ic.size * 0.5
		if i >= m.hands:
			if not _popping(ic):
				ic.scale = Vector2.ONE
			continue
		var p := pulse(fmod(ph - (0.0 if real else i * 0.12) + 1.0, 1.0))
		if not _popping(ic):
			ic.scale = Vector2.ONE * (1.0 + p * (0.16 if real else 0.1))
	if last_hands >= 0 and m.hands < last_hands and last_hands - 1 < m.hand_icons.size():
		_pop(m.hand_icons[last_hands - 1])
	last_hands = m.hands
	# Rolls.
	for ic in m.roll_icons:
		ic.pivot_offset = ic.size * 0.5
	if last_rolls >= 0 and m.rolls < last_rolls and m.rolls < m.roll_icons.size():
		_tumble(m.roll_icons[m.rolls])
	last_rolls = m.rolls
	fidget_t -= delta
	if fidget_t <= 0.0:
		fidget_t = randf_range(3.0, 7.0)
		var live := []
		for i in m.roll_icons.size():
			if i < m.rolls:
				live.append(m.roll_icons[i])
		if not live.is_empty():
			var ic: TextureRect = live.pick_random()
			var tw := ic.create_tween()
			tw.tween_property(ic, "rotation", 0.18, 0.08)
			tw.tween_property(ic, "rotation", -0.12, 0.08)
			tw.tween_property(ic, "rotation", 0.0, 0.1)
		if randf() < 0.5:
			_flip(coin_icon(), 1)
	# Coins.
	if last_coins >= 0 and m.coins != last_coins:
		_flip(coin_icon(), 2)
		var lbl: Label = m.coin_lbl
		lbl.pivot_offset = lbl.size * 0.5
		var tw := lbl.create_tween()
		tw.tween_property(lbl, "scale", Vector2.ONE * 1.4, 0.08)
		tw.tween_property(lbl, "scale", Vector2.ONE, 0.15)
	last_coins = m.coins


func _popping(ic: TextureRect) -> bool:
	return ic.has_meta("busy") and float(ic.get_meta("busy")) > t


func _pop(ic: TextureRect) -> void:
	ic.set_meta("busy", t + 0.6)
	ic.pivot_offset = ic.size * 0.5
	var tw := ic.create_tween()
	tw.tween_property(ic, "scale", Vector2.ONE * 1.45, 0.08)
	tw.tween_property(ic, "scale", Vector2(1.2, 0.55), 0.12)
	tw.tween_property(ic, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_ELASTIC)
	if real:
		m.sfx.play("mouth", -8.0)  # wet


func _tumble(ic: TextureRect) -> void:
	ic.set_meta("busy", t + 0.5)
	ic.rotation = 0.0
	var tw := ic.create_tween()
	tw.tween_property(ic, "rotation", TAU, 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(ic, "scale", Vector2.ONE * 1.3, 0.12)
	tw.tween_property(ic, "scale", Vector2.ONE, 0.12)
	tw.tween_callback(func(): ic.rotation = 0.0)


func _flip(ic: TextureRect, times: int) -> void:
	ic.pivot_offset = ic.size * 0.5
	var tw := ic.create_tween()
	for k in times:
		tw.tween_property(ic, "scale:x", -1.0, 0.09)
		tw.tween_property(ic, "scale:x", 1.0, 0.09)
