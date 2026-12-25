extends SceneTree
## The packing from tools/pack_holes.py as an Image.   -s tests/bake_holes.gd -- C:/.../pack.bin C:/.../relief.bin      headless
func _init():
	var raw:=FileAccess.get_file_as_bytes(OS.get_cmdline_user_args()[0])
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://assets/holes"))
	var im:=Image.create_from_data(128,224,false,Image.FORMAT_RGBAH,raw)
	print("BAKED ",error_string(ResourceSaver.save(im,"res://assets/holes/pack.res",ResourceSaver.FLAG_COMPRESS))," ",im.get_pixel(5,5))
	if OS.get_cmdline_user_args().size()>1:
		var z:=FileAccess.get_file_as_bytes(OS.get_cmdline_user_args()[1])
		print("BAKED ",error_string(ResourceSaver.save(Image.create_from_data(115,z.size()/4/115,false,Image.FORMAT_RF,z),"res://assets/holes/relief.res",ResourceSaver.FLAG_COMPRESS)))
	quit()
