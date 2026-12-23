extends SubViewport
## The first person anybody sees in 3D used to cost two seconds in the middle of the game: the card's programs are made then. The demo pays that
## while its logo is still up (demo.gd), with a stamp-sized scene that has the same sky, sun, lamps, shadows and materials as the rooms.
const Kit := preload("res://scripts/rooms/scopo_kit.gd")
const Graphics := preload("res://scripts/core/graphics.gd")
var seen := 0

static func strike(host: Node) -> void:
	if DisplayServer.get_name() == "headless": return
	host.add_child(new())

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
	var plain := StandardMaterial3D.new()
	var x := -1.2
	# Skin above all: the first material that light goes into makes the card redo every program it has (1.5 of the 2 seconds).
	var skins := []
	for path in ["res://scripts/rooms/people_skin.gdshader", "res://scripts/rooms/skin.gdshader"]:
		var skin := ShaderMaterial.new()
		skin.shader = load(path)
		skins.append(skin)
	for mat in [kit.mat("asphalt", "4a4a4c"), kit.mat("slabs", "aaa69c"), plain]+skins:
		var box := MeshInstance3D.new()
		box.mesh = BoxMesh.new()
		box.material_override = mat
		box.position.x = x
		x += .6
		add_child(box)
	for l in [OmniLight3D.new(), SpotLight3D.new()]:
		l.shadow_enabled = true
		l.position = Vector3(.4, 1.6, 2.)
		add_child(l)

func _process(_dt: float) -> void:
	seen += 1
	if seen > 3: queue_free()
