extends Node
## Pip climbs OUT of the game onto the real desktop: from the exact spot in the corner of the
## game, down to the taskbar. Pip watches your cursor, freezes when you come close, slips off the
## edge, peeks back once, then jumps back INTO the game window (which shakes).
## The little window is see-through and clicks pass through it: Pip never blocks anything.

const GRAV := 1100.0

var m  # main.gd
var win: Window
var tex: TextureRect
var out := false
var state := ""
var pos := Vector2.ZERO
var vel := Vector2.ZERO
var dir := 1.0
var t := 0.0  # time in the current state
var t_out := 0.0  # time since Pip came out
var near_t := 0.0
var size_px := 96
var cute := true  # first visit: the old cute face. Later visits: the real one.
var home := Vector2.ZERO  # Pip's spot inside the game, in screen pixels
var guarding := false
var pending_visit := false
var visit_id := 0
var borrowed_fullscreen := false


func _make() -> void:
	win = Window.new()
	win.visible = false
	win.force_native = true
	win.title = "Pip"
	win.borderless = true
	win.transparent = true
	win.transparent_bg = true
	win.unfocusable = true
	win.always_on_top = true
	win.mouse_passthrough = false                           # the round outline does it (see _cut)
	win.unresizable = true
	add_child(win)
	tex = TextureRect.new()
	tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex.stretch_mode = TextureRect.STRETCH_SCALE
	win.add_child(tex)


## The window has exactly the shape of the picture in it, pixel for pixel, so nothing black can ever show round Pip.
var _shapes := {}
var _shape_now := ""
func _cut() -> void:
	if tex.texture == null:
		return
	var id := "%d/%d/%s" % [tex.texture.get_rid().get_id(), size_px, tex.flip_h]
	if id == _shape_now:
		return
	_shape_now = id
	if not _shapes.has(id):
		var img := tex.texture.get_image().duplicate() as Image
		if img.is_compressed():
			img.decompress()
		img.convert(Image.FORMAT_RGBA8)
		img.resize(size_px, size_px, Image.INTERPOLATE_NEAREST)
		if tex.flip_h:
			img.flip_x()
		_shapes[id] = preload("res://scripts/pixel_cut.gd").of(img)
	win.mouse_passthrough_polygon = _shapes[id]


## Where Pip's picture inside the game is, on the real screen.
func _home_rect() -> Rect2:
	var vt: Transform2D = m.get_viewport().get_final_transform()
	var p: Vector2 = vt * (m.pip_rect.get_global_transform_with_canvas().origin)
	var s: float = m.pip_rect.size.x * vt.get_scale().x
	return Rect2(Vector2(DisplayServer.window_get_position()) + p, Vector2(s, s))


func _face(k: String) -> Texture2D:
	if cute and not m.pip_changed():
		return m.A.pip(k)
	return m.pip_tex.get(k, m.pip_tex["normal"])


func come_out() -> void:
	if DisplayServer.get_name() == "headless" or out or pending_visit or m.scene():
		return  # (never in the middle of a scene: her face is busy)
	if not DisplayServer.is_window_transparency_available(): return
	m.weird()
	pending_visit = true
	var id := visit_id
	if win == null:
		_make()
	borrowed_fullscreen = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	m.meta.step_out()
	await get_tree().create_timer(0.4,false).timeout
	if id != visit_id: return
	pending_visit = false
	if m.scene() or m.menus.title.visible or not m.pip_rect.is_visible_in_tree():
		put_back()
		return
	var visits := int(m.hz.answers.get("out_visits", 0))
	cute = visits == 0
	var r := _home_rect()
	home = r.position
	size_px = clampi(int(r.size.x), 64, 160)
	win.size = Vector2i(size_px, size_px)
	tex.size = Vector2(size_px, size_px)
	tex.texture = _face("happy")
	pos = home
	win.position = Vector2i(pos)
	_cut()
	win.show()
	if not DisplayServer.window_get_flag(DisplayServer.WINDOW_FLAG_TRANSPARENT,win.get_window_id()):
		win.hide()
		put_back()
		return
	m.hz.answers["out_visits"] = visits + 1
	m.touch.stop()
	m.morph._stop_itch()
	m.pip_rect.visible = false  # the corner of the game is empty now
	out = true
	guarding = false
	t_out = 0.0
	dir = 1.0
	vel = Vector2(140.0, -420.0)  # a little hop out of the frame
	_go("fall")


## Back inside, quietly (run ended, went to the title, game closing).
func put_back() -> void:
	visit_id += 1
	pending_visit = false
	if borrowed_fullscreen:
		borrowed_fullscreen = false
		if not m.meta.archive_visible(): m.meta.step_back()
	if not out:
		return
	out = false
	win.hide()
	m.pip_rect.visible = true


## The player tried to close the game: Pip runs to the X and sits on it.
func guard() -> void:
	if not out:
		return
	guarding = true
	_go("guard")


func _go(s: String) -> void:
	state = s
	t = 0.0


func _floor() -> float:
	var scr := DisplayServer.screen_get_usable_rect(win.current_screen)
	return scr.end.y - size_px


func _process(delta: float) -> void:
	if not out:
		return
	t += delta
	t_out += delta
	var scr := DisplayServer.screen_get_usable_rect(win.current_screen)
	var cur := Vector2(DisplayServer.mouse_get_position())
	var mid := pos + Vector2(size_px, size_px) * 0.5
	match state:
		"fall":
			vel.y += GRAV * delta
			pos += vel * delta
			tex.texture = _face("happy")
			if pos.y >= _floor():
				pos.y = _floor()
				_go("walk")
		"walk":
			pos.x += dir * 46.0 * delta
			if pos.x < scr.position.x or pos.x > scr.end.x - size_px:
				dir = -dir
				pos.x = clampf(pos.x, scr.position.x, scr.end.x - size_px)
			var hop := fmod(t, 0.5) / 0.5
			pos.y = _floor() - absf(sin(hop * PI)) * 6.0
			tex.texture = _face("happy")
			tex.flip_h = dir < 0.0
			if mid.distance_to(cur) < 180.0:
				_go("freeze")  # you came close. Pip stops and stares.
			elif t > 4.0 and randf() < delta * 0.6:
				_go("look")
			elif t_out > 22.0:
				_go("leave")
		"look":  # stops and turns to look at your cursor
			pos.y = _floor()
			tex.flip_h = cur.x < mid.x
			tex.texture = _face("normal")
			if t > 1.4:
				_go("walk")
		"freeze":  # doesn't move while you're close. Just looks at you.
			pos.y = _floor()
			tex.flip_h = cur.x < mid.x
			tex.texture = _face("normal")
			near_t = near_t + delta if mid.distance_to(cur) > 220.0 else 0.0
			if near_t > 1.5:
				near_t = 0.0
				_go("walk")
		"leave":  # slips off the nearest edge of the screen
			dir = -1.0 if mid.x < scr.get_center().x else 1.0
			pos.x += dir * 90.0 * delta
			pos.y = _floor()
			tex.flip_h = dir < 0.0
			tex.texture = _face("happy")
			if pos.x < scr.position.x - size_px or pos.x > scr.end.x:
				win.hide()
				_go("gone")
		"gone":
			if t > randf_range(7.0, 9.0):
				# Peek back in from the right edge, half hidden. The real face, this time.
				pos = Vector2(scr.end.x - size_px * 0.45, _floor() - 40.0)
				tex.texture = m.pip_tex["normal"] if m.pip_changed() else m.U.face(m.PIP_PINK, 3, "normal", true, true, 1.0, 7)
				tex.flip_h = true
				_cut()
				win.show()
				_go("peek")
		"peek":
			if t > 1.3:
				win.hide()
				_go("wait")
		"wait":
			if t > 3.0:
				pos = Vector2(scr.end.x, _floor())
				tex.flip_h = true
				_cut()
				win.show()
				_go("home")
		"home":  # walks back to the game window, then jumps into its corner
			var target := Vector2(home.x + size_px * 0.5, _floor())
			pos.x = move_toward(pos.x, target.x, 120.0 * delta)
			pos.y = _floor()
			tex.texture = _face("happy")
			tex.flip_h = true
			if absf(pos.x - target.x) < 2.0:
				vel = Vector2((home.x - pos.x) / 0.6, -(pos.y - home.y) / 0.6 - GRAV * 0.3)
				_go("jump_in")
		"jump_in":
			vel.y += GRAV * delta
			pos += vel * delta
			if t > 0.6:
				_land_home()
				return
		"guard":  # runs to the game's close button and sits on it
			var dp := Vector2(DisplayServer.window_get_position_with_decorations())
			var ds := Vector2(DisplayServer.window_get_size_with_decorations())
			var x_btn := Vector2(dp.x + ds.x - size_px - 4.0, dp.y - size_px * 0.55)
			pos = pos.move_toward(x_btn, 900.0 * delta)
			tex.texture = _face("normal")
			tex.flip_h = false
	_cut()
	if win.position != Vector2i(pos): win.position = Vector2i(pos)


func _land_home() -> void:
	var shake := not borrowed_fullscreen
	put_back()
	if shake: m.meta._shake_window()
	m.sfx.play("pop")
	m.chat("I'm back! ...It's cold out there." if cute else "I'm back. ...You didn't come looking for me.", "happy" if cute else "normal", "", true)
