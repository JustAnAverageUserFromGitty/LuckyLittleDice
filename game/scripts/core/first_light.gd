extends SubViewport
## The first person anybody sees in 3D used to cost two seconds in the middle of the game: the card's programs are made then. The demo pays that
## while its logo is still up (demo.gd), with a stamp-sized scene that has the same sky, sun, lamps, shadows and materials as the rooms.
const Kit := preload("res://scripts/rooms/scopo_kit.gd")
const Graphics := preload("res://scripts/core/graphics.gd")
const Card := preload("res://scripts/core/card.gd")

static var busy := false          # the content warning waits for this, so that nothing stands still once there is something to do

static func strike(host: Node) -> void:
	if DisplayServer.get_name() == "headless": return
	busy = true
	host.add_child(new())

func _exit_tree() -> void:
	busy = false

func _ready() -> void:
	own_world_3d = true
	Graphics.take(self)
	size = Vector2i(64, 36)
	render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var cam := Camera3D.new()
	add_child(cam)
	cam.position = Vector3(0, 1, 3)
	var kit = Kit.new(self)
	kit.daylight(cam)
	# First the light alone: now Godot knows every kind of picture there will be, and prepares nothing twice.
	for l in [OmniLight3D.new(), SpotLight3D.new()]:
		l.shadow_enabled = true
		l.position = Vector3(.4, 1.6, 2.)
		add_child(l)
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	render_target_update_mode = SubViewport.UPDATE_DISABLED
	var plain := StandardMaterial3D.new()
	var x := -1.2
	# Skin above all: the first material that light goes into makes the card redo every program it has (1.5 of the 2 seconds).
	var skins := []
	for path in ["res://scripts/rooms/people_skin.gdshader", "res://scripts/rooms/skin.gdshader"]:
		var skin := ShaderMaterial.new()
		skin.shader = load(path)
		skins.append(skin)
	# The first window of the first house was a quarter of a second of its own: glass, the linen of the blind, a curtain seen from both sides.
	var house := [kit.glass(), kit._linen(), kit._two_sided(null, "clothd8d2c4")]
	for mat in [kit.mat("asphalt", "4a4a4c"), kit.mat("slabs", "aaa69c"), plain]+skins+house:
		var box := MeshInstance3D.new()
		box.mesh = BoxMesh.new()
		box.material_override = mat
		box.position.x = x
		x += .28
		add_child(box)
	# And one whole person: hair, cloth and bones are programs of their own, a fifth of a second for whoever comes first.
	var someone = preload("res://scripts/rooms/people.gd").new()
	add_child(someone)
	someone.make("man_still", {"seed": 1})
	someone.position = Vector3(0, 0, .6)
	await Card.settle(20.)
	render_target_update_mode = SubViewport.UPDATE_ALWAYS
	for i in 4: await RenderingServer.frame_post_draw
	render_target_update_mode = SubViewport.UPDATE_DISABLED
	await _flat()
	queue_free()

## What lies over the picture on the way in: the film, the eyes on the dice, the lids. A tenth to a third of a second each, one at a time.
const FLAT := ["hall_camera", "hall_static", "hall_title", "rooms/bodycam", "rooms/crossing", "rooms/eyelids", "rooms/real_eye", "smear_film"]
func _flat() -> void:
	var small := SubViewport.new()
	small.disable_3d = true
	small.size = Vector2i(16, 16)
	add_child(small)
	var lids := Shader.new()
	lids.code = preload("res://scripts/rooms/ui_in.gd").NIGHT
	for shader in FLAT.map(func(n): return load("res://scripts/%s.gdshader" % n))+[lids]:
		var r := ColorRect.new()
		r.size = Vector2(16, 16)
		r.material = ShaderMaterial.new()
		r.material.shader = shader
		small.add_child(r)
		small.render_target_update_mode = SubViewport.UPDATE_ONCE
		for i in 6: await get_tree().process_frame
		r.queue_free()
