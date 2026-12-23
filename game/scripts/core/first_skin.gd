extends SubViewport
## The first real skin in a picture makes the graphics card build a second set of its programs: one to two seconds, once on every
## computer. This shows it a piece of skin while the game starts, so that it doesn't stand still later, in the middle of a roll.
var left:=4
static func show_to_card(under:Node):
	if DisplayServer.get_name()!="headless":under.add_child(new())

func _ready():
	size=Vector2i(64,36)
	own_world_3d=true
	gui_disable_input=true
	process_mode=Node.PROCESS_MODE_ALWAYS
	var skin:=StandardMaterial3D.new()
	skin.subsurf_scatter_enabled=true
	skin.subsurf_scatter_strength=.2
	var bit:=MeshInstance3D.new()
	bit.mesh=QuadMesh.new()
	bit.mesh.material=skin
	bit.position.z=-1.5
	var eye:=Camera3D.new()
	add_child(eye)
	add_child(bit)
	eye.current=true
	render_target_update_mode=SubViewport.UPDATE_ALWAYS

func _process(_dt):
	left-=1
	if left<0:queue_free()
