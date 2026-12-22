extends TextureRect
## Pip's face for the big sequences, and Pip's eyes for ordinary play (pip_live.gd). Set the numbers, call step(dt):
## the eyes blink, jump and settle on their own, each a little differently, and the mouth follows what is said.
const START := Vector2(46, 48)
## Feelings, so the real face has the same range as the drawn one. feel("shy", 1.0) glides there.
const FEEL := {
	"calm": {"smile": 0.35, "squint": 0.0, "brow": 0.0, "lids": 0.95},
	"happy": {"smile": 0.9, "squint": 0.7, "brow": 0.25, "lids": 0.95},
	"curious": {"smile": 0.25, "squint": 0.0, "brow": 0.6, "lids": 1.04},
	"worried": {"smile": -0.25, "squint": 0.1, "brow": 1.0, "lids": 1.0},
	"sad": {"smile": -0.45, "squint": 0.15, "brow": 0.9, "lids": 0.78},
	"shy": {"smile": 0.45, "squint": 0.35, "brow": 0.5, "lids": 0.80},
	"blank": {"smile": 0.0, "squint": 0.0, "brow": 0.0, "lids": 0.92},
}
var port := SubViewport.new()
var mat := ShaderMaterial.new()
var at := START
var origin := Vector2.ZERO
var r := 31.0
var cell := 2.0
var tilt := 0.0
var real := 0.0
var eyes := 0.0                # real eyes alone; the skin brings its own
var look := Vector2.ZERO       # where Pip means to look, -1..1
var apart := 0.0               # how much the second eye is left behind
var look_r := Vector2.ZERO     # where it stays
var lids := 1.0
var squint := 0.0
var brow := 0.0
var pupil := 0.5
var smile := 0.5
var stretch := 0.0
var jaw := 0.0                 # held open
var tired := 0.0
var tear := 0.0
var flush := 1.0
var lamp := 1.0
var blinking := true
var slow_blink := 1.0
var late := 0.0                # seconds the second lid comes after the first
var shut := 0.0                # 1 while both are closed
var t := 0.0
var _gaze := [Vector2.ZERO, Vector2.ZERO]
var _drift := Vector2.ZERO
var _drift_at := 0.6
var _blink := -9.0
var _blink_at := 2.0
var _pupil := 0.5
var _mouth := 0.0
var _mouth_v := 0.0
var _feel := {}
var _feel_k := 1.0

func _init() -> void:
	port.size = Vector2i(1280, 720)
	port.transparent_bg = true
	port.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var quad := ColorRect.new()
	quad.set_anchors_preset(Control.PRESET_FULL_RECT)
	mat.shader = preload("res://scripts/events/pip_face.gdshader")
	quad.material = mat
	port.add_child(quad)
	add_child(port)
	texture = port.get_texture()
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE   # before the size, or the texture decides it
	size = Vector2(640, 360)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func blink() -> void:
	_blink = t
	_blink_at = t + randf_range(2.4, 5.5)

func feel(how: String, pace := 3.0) -> void:
	_feel = FEEL[how]
	_feel_k = pace

## Where a point on the table is, as a place to look.
func towards(p: Vector2) -> Vector2:
	var d := (p - at) / maxf(r, 60.0)
	return Vector2(clampf(d.x, -1, 1), clampf(-d.y, -1, 1))

func _lid(b: float) -> float:
	return smoothstep(0.0, 0.075, b) * (1.0 - smoothstep(0.11, 0.27, b))

func step(dt: float, talk := 0.0) -> void:
	t += dt
	for k in _feel:
		set(k, lerpf(get(k), _feel[k], 1.0 - exp(-dt * _feel_k)))
	if t > _drift_at:
		_drift = Vector2(randf_range(-0.06, 0.06), randf_range(-0.05, 0.05))
		_drift_at = t + randf_range(0.35, 1.7)
	for i in 2:
		var want: Vector2 = look + _drift if i == 0 else look.lerp(look_r, apart) + _drift
		var off: float = _gaze[i].distance_to(want)
		_gaze[i] = _gaze[i].move_toward(want, dt * (14.0 if off > 0.12 else 0.9) * (1.0 if i == 0 else 1.0 - 0.6 * apart))   # eyes jump, then creep
	if blinking and t >= _blink_at:
		blink()
	var first := _lid((t - _blink) / slow_blink)
	var second := _lid((t - _blink - late) / slow_blink)
	shut = minf(first, second)
	_pupil = lerpf(_pupil, pupil, 1.0 - exp(-dt * 3.2))
	# The jaw has weight: it lags a little behind the sound and overshoots.
	_mouth_v += ((maxf(jaw, talk * 0.75) - _mouth) * 420.0 - _mouth_v * 30.0) * minf(dt, 0.033)
	_mouth += _mouth_v * minf(dt, 0.033)
	var all := {"at": at, "origin": origin, "r": r, "cell": cell, "tilt": tilt, "real": real, "eyes": eyes, "big": lerpf(1.32, 1.0, smoothstep(40.0, 90.0, r)),
		"gaze_l": _gaze[0], "gaze_r": _gaze[1], "lid_l": lids * (1.0 - first), "lid_r": lids * (1.0 - second), "squint": squint, "brow": brow, "pupil": _pupil,
		"smile": smile, "stretch": stretch, "jaw": maxf(0.0, _mouth), "tired": tired, "tear": tear, "flush": flush, "lamp": lamp}
	for k in all:
		mat.set_shader_parameter(k, all[k])
