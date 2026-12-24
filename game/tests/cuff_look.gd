extends SceneTree
## Does skin show through his cuff? The wrist is bent as far as any grip bends it, the hidden skin painted pink: user://cuff.png
## -s tests/cuff_look.gd            words: left = the other arm, big = every fault as a picture of its own
const H:=preload("res://scripts/rooms/hands.gd")
const BENDS:=[[0,0],[35,0],[60,0],[-35,0],[-60,0],[0,30],[0,-30],[45,30],[45,-30],[-45,25],[-45,-25],[60,-40]]

func _init():go()

func go():
	root.size=Vector2i(1200,1200)
	var world:=Node3D.new()
	root.add_child(world)
	var e:=WorldEnvironment.new()
	e.environment=Environment.new()
	e.environment.background_mode=Environment.BG_COLOR
	e.environment.background_color=Color(.2,.22,.24)
	e.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	e.environment.ambient_light_color=Color.WHITE
	e.environment.ambient_light_energy=.8
	world.add_child(e)
	var cam:=Camera3D.new()
	cam.fov=16
	cam.near=.01
	world.add_child(cam)
	cam.make_current()
	var arm=H.new().make(-1 if OS.get_cmdline_user_args().has("left") else 1)
	world.add_child(arm)
	var pink:=Shader.new()
	# Pink is the end of the hand, which no bend of the wrist may ever show. The rest is green.
	var sleeve:MeshInstance3D
	var skin:MeshInstance3D
	for m in arm.find_children("*","MeshInstance3D",true,false):
		if str(m.name).begins_with("Hand"):skin=m
		else:sleeve=m
	var mesh:ArrayMesh=skin.mesh
	var arrays:=mesh.surface_get_arrays(0)
	var v:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
	var c:PackedColorArray=arrays[Mesh.ARRAY_COLOR]
	for i in v.size():c[i]=Color(1,0,1) if v[i].z>.0850 else Color(.35,.35,.35)
	arrays[Mesh.ARRAY_COLOR]=c
	var bare:=ArrayMesh.new()
	bare.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	skin.mesh=bare
	pink.code="shader_type spatial;render_mode unshaded;void fragment(){ALBEDO=step(vec3(.8),COLOR.rgb)*.999+vec3(.0,.3,.0)*(1.-step(.8,COLOR.r));}"
	var paint:=ShaderMaterial.new()
	paint.shader=pink
	skin.material_override=paint
	var sheet:=Image.create(12*160,6*160,false,Image.FORMAT_RGB8)
	var all:=0
	for k in BENDS.size():
		# The forearm lies along +z from the wrist, the hand is turned against it.
		var turn:=Basis(Vector3.RIGHT,deg_to_rad(BENDS[k][0]))*Basis(Vector3.UP,deg_to_rad(BENDS[k][1]))
		var wrist:=Vector3(0,.002,.059)
		var palm:=Transform3D(turn,wrist-turn*wrist)
		arm.reach(palm,wrist+Vector3(0,-.12,.52),Vector3(0,-1,0))
		var some:=0
		for q in 6:
			var way:=Basis(Vector3.BACK,TAU*q/6.)*Vector3.UP
			cam.look_at_from_position(wrist+Vector3(0,0,.012)+way*.55+Vector3(0,0,-.12),wrist+Vector3(0,0,.012),Vector3.BACK)
			for i in 2:await process_frame
			await RenderingServer.frame_post_draw
			var im:=root.get_texture().get_image()
			im.convert(Image.FORMAT_RGB8)
			var n:=0
			for y in range(0,im.get_height(),2):for x in range(0,im.get_width(),2):
				var p:=im.get_pixel(x,y)
				if p.r>.85 and p.b>.85 and p.g<.2:n+=1
			some+=n
			if OS.get_cmdline_user_args().has("big") and n>0:im.save_png("user://big_%d_%d.png"%[k,q])
			im.resize(160,160,Image.INTERPOLATE_LANCZOS)
			sheet.blit_rect(im,Rect2i(0,0,160,160),Vector2i(k*160,q*160))
		print("CUFF bent ",BENDS[k]," pink ",some)
		all+=some
	sheet.save_png("user://cuff.png")
	print("PASS cuff" if all==0 else "FAIL skin through the cuff, %d pixels"%all)
	quit()
