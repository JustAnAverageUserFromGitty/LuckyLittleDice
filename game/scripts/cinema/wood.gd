extends RefCounted
## Lays real wood, paint and cloth over the boat. tools/m032_stage.py names every part after its colour; tools/boat_wood.py tells
## each piece which way its grain runs. Parts that are neither keep the plain material they came with.
const WOOD:=["oak_805331","684634","644132","74513b","442c22","frame_442c22","6b4f31","8a7f62","866744"]
const PAINT:=["a79b7e","bulkhead_a79b7e","b6b49f","ad9b77"]
const PH:="res://assets/ph/"
static var made:={}

static func dress(root:Node3D):
	for mesh in root.find_children("*","MeshInstance3D",true,false):
		var m=mesh.get_active_material(0)
		if not m is StandardMaterial3D:continue
		var key:String=m.resource_name.get_slice(".",0)
		var kind:=0 if key in WOOD else (1 if key in PAINT else (2 if key in ["30424a","4a4f2b","a4501f","5b2723","b9a271","b8652c","131311","f2dab9","5b6f74"] else -1))
		if kind<0 or mesh.material_override!=null:continue
		if not made.has(key):
			var paint:=ShaderMaterial.new()
			paint.shader=preload("res://scripts/cinema/boat_wood.gdshader")
			var scan:String="rough_linen" if kind==2 else "rough_wood"
			paint.set_shader_parameter("grain",load(PH+scan+"/"+scan+"_diff_2k.jpg"))
			paint.set_shader_parameter("relief",load(PH+scan+"/"+scan+"_nor_gl_2k.jpg"))
			paint.set_shader_parameter("tone",m.albedo_color)
			paint.set_shader_parameter("kind",kind)
			made[key]=paint
		mesh.material_override=made[key]
