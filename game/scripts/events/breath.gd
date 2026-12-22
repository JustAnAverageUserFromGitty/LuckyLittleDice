extends TextureRect
## Breath on the inside of the screen. It spreads, thins from the edges, and can be wiped. 160x90 cells.
const W := 160
const H := 90
var wet := PackedFloat32Array()
var grain := PackedFloat32Array()
var im := Image.create_empty(W, H, false, Image.FORMAT_LA8)
var tex: ImageTexture
var layer: CanvasLayer      # set once it has been left behind
var _puffs := []
var _tick := 0.0
var _any := false

func _init() -> void:
	wet.resize(W * H)
	grain.resize(W * H)
	var n := FastNoiseLite.new()
	n.frequency = 0.07
	for i in W * H:
		grain[i] = 0.75 + 0.5 * n.get_noise_2d(i % W, i / W) + randf_range(-0.07, 0.07)
	tex = ImageTexture.create_from_image(im)
	texture = tex
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	size = Vector2(640, 360)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func puff(at: Vector2, reach: float) -> void:
	_puffs.append([at / 4.0, reach / 4.0, 0.0])
	_any = true

func wipe(at: Vector2, width: float) -> void:
	var c := at / 4.0
	var r := width / 4.0
	for y in range(maxi(0, int(c.y - r - 2)), mini(H, int(c.y + r + 3))):
		for x in range(maxi(0, int(c.x - r - 2)), mini(W, int(c.x + r + 3))):
			var d := Vector2(x, y).distance_to(c)
			var i := y * W + x
			if d < r:
				wet[i] *= 0.16 + 0.35 * grain[i] * float(d > r * 0.6)
			elif d < r + 1.4:
				wet[i] = minf(1.0, wet[i] * 1.06)          # the water it pushes aside

func step(dt: float) -> void:
	_tick += dt
	if not _any or _tick < 0.05:
		return
	dt = _tick
	_tick = 0.0
	for p in _puffs:
		p[2] += dt / 1.5
		var r: float = p[1] * (0.35 + 0.65 * sqrt(minf(1.0, p[2])))
		for y in range(maxi(0, int(p[0].y - r)), mini(H, int(p[0].y + r) + 1)):
			for x in range(maxi(0, int(p[0].x - r)), mini(W, int(p[0].x + r) + 1)):
				var d := Vector2(x, (y - p[0].y) * 1.25 + p[0].y).distance_to(p[0]) / r
				if d < 1.0:
					var i := y * W + x
					wet[i] = minf(0.95, wet[i] + dt * 0.95 * (1.0 - d * d) * grain[i])
	_puffs = _puffs.filter(func(p): return p[2] < 1.0)
	var most := 0.0
	var bytes := PackedByteArray()
	bytes.resize(W * H * 2)
	for i in W * H:
		var w := wet[i]
		if w > 0.004:
			w -= dt * (0.022 + 0.05 * (1.0 - w))     # thin parts go first
			wet[i] = w
			most = maxf(most, w)
			bytes[i * 2] = 226
			bytes[i * 2 + 1] = int(clampf(w, 0, 1) * 5.0 + 0.5) * 26
		elif w > 0.0:
			wet[i] = 0.0
	im.set_data(W, H, false, Image.FORMAT_LA8, bytes)
	tex.update(im)
	_any = most > 0.0 or not _puffs.is_empty()

## Leave it on the glass after the scene is over, until it dries.
func stay(m) -> void:
	get_parent().remove_child(self)
	layer = CanvasLayer.new()
	layer.layer = 69
	m.add_child(layer)
	layer.add_child(self)

func _process(dt: float) -> void:
	if layer == null:
		return
	step(dt)
	if not _any:
		layer.queue_free()
