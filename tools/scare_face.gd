extends SceneTree
## Renders the sudden face of The Warning Email to game/assets/email/face_NN.webp, 30 a second.
## From the game folder: godot --path . -s ../tools/scare_face.gd -- <tools folder> <output folder> [only these frames]
## One small tile per drawn frame, so the graphics card is never busy for long. Prints how long the slowest tile took.
const LONG := 1.18
const W := 960
const H := 540
const N := 8                  # tiles across
const ROWS := 9
const SUB := 4                # moments averaged into one picture: smooth edges and a little blur
var mat := ShaderMaterial.new()
var _shake := Vector3.ZERO
var _next := 0.0
var _rng := RandomNumberGenerator.new()

static func _out(x: float) -> float:
	x = clampf(x, 0.0, 1.0)
	return 1.0 - pow(1.0 - x, 3.0)

func pose(u: float) -> void:
	# Three moves: in, hold and shake, and over you.
	var near := lerpf(5.6, 2.50, _out(u / 0.13))
	near = lerpf(near, 2.16, smoothstep(0.13, 0.80, u))
	var last := clampf((u - 0.86) / 0.26, 0.0, 1.0)
	last *= last
	near = lerpf(near, 0.86, last)
	# The jaw drops, catches, and drops again, further than it should. Then it bites at you, twice.
	var jaw := 0.10 + 0.52 * _out((u - 0.03) / 0.10) + 0.38 * _out((u - 0.20) / 0.09)
	jaw -= 0.34 * exp(-pow((u - 0.47) / 0.045, 2.0)) + 0.26 * exp(-pow((u - 0.66) / 0.040, 2.0))
	jaw += 0.18 * last
	if u >= _next:                     # a new jolt with each picture, never inside one
		_next = (floorf(u * 30.0 + 0.001) + 1.0) / 30.0 - 0.0001
		var hard := lerpf(1.0, 0.5, last) * smoothstep(0.02, 0.12, u)
		_shake = Vector3(_rng.randf_range(-1, 1), _rng.randf_range(-1, 1), _rng.randf_range(-1, 1)) * hard
	var now := {
		"dist": near, "jaw": jaw, "clock": u, "wide": smoothstep(0.05, 0.25, u), "lamp": smoothstep(0.0, 0.05, u) * 1.15,
		"shift": Vector2(0.10 * _shake.x, lerpf(-0.42, -0.66, last) + 0.08 * _shake.y),
		"turn": Vector3(-0.10 + 0.07 * _shake.y, 0.10 * _shake.x, 0.22 * exp(-u * 9.0) + 0.11 * _shake.z + 0.05),
		# Both eyes are somewhere else at first. They find you one at a time.
		"look_l": Vector2(0.75, 0.35).lerp(Vector2(0.10, -0.05), _out((u - 0.12) / 0.05)),
		"look_r": Vector2(0.70, -0.60).lerp(Vector2(-0.10, -0.05), _out((u - 0.34) / 0.05)),
	}
	for k in now:
		mat.set_shader_parameter(k, now[k])

func _init() -> void:
	_rng.seed = 9
	var args := OS.get_cmdline_user_args()
	var only := Array(args.slice(2)).map(func(x): return int(x))
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var sh := Shader.new()
	sh.code = FileAccess.get_file_as_string(args[0] + "/scare_face.gdshader")
	mat.shader = sh
	var port := SubViewport.new()
	port.size = Vector2i(W / N, H / ROWS)
	port.render_target_update_mode = SubViewport.UPDATE_ONCE
	var back := ColorRect.new()
	back.color = Color.BLACK
	back.size = port.size
	port.add_child(back)
	var quad := ColorRect.new()
	quad.size = port.size
	quad.material = mat
	port.add_child(quad)
	root.add_child(port)
	RenderingServer.viewport_set_measure_render_time(port.get_viewport_rid(), true)
	var slowest := 0.0
	var step := Vector2(1.0 / W, 1.0 / H)
	for i in int(LONG * 30.0):
		var sum := PackedFloat32Array()
		sum.resize(W * H * 3)
		for s in SUB:
			var u := (i + 0.5 * s / SUB) / 30.0
			pose(u)
			if not only.is_empty() and not only.has(i):
				continue
			mat.set_shader_parameter("nudge", Vector2([0.125, -0.375, 0.375, -0.125][s], [-0.375, -0.125, 0.125, 0.375][s]) * step)
			for k in N * ROWS:
				var corner := Vector2i(k % N * port.size.x, k / N * port.size.y)
				mat.set_shader_parameter("tile", Vector4(corner.x * step.x, corner.y * step.y, port.size.x * step.x, port.size.y * step.y))
				port.render_target_update_mode = SubViewport.UPDATE_ONCE
				await RenderingServer.frame_post_draw
				var im := port.get_texture().get_image()
				slowest = maxf(slowest, RenderingServer.viewport_get_measured_render_time_gpu(port.get_viewport_rid()))
				im.convert(Image.FORMAT_RGB8)
				var d := im.get_data()
				for y in port.size.y:
					for x in port.size.x * 3:
						sum[((corner.y + y) * W + corner.x) * 3 + x] += d[y * port.size.x * 3 + x]
		if not only.is_empty() and not only.has(i):
			continue
		var bytes := PackedByteArray()
		bytes.resize(W * H * 3)
		for q in sum.size():
			bytes[q] = int(sum[q] / SUB + 0.5)
		Image.create_from_data(W, H, false, Image.FORMAT_RGB8, bytes).save_webp(args[1] + "/face_%02d.webp" % i, true, 0.92)
		print("frame %d, slowest tile so far %.2f ms" % [i, slowest])
	print("PASS face")
	quit()
