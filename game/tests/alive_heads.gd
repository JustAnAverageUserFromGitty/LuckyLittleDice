extends SceneTree
## Pictures of the three proposed last Pips, large. -- shots
const POSES:=[{"smile":.3,"cat":.9},{"smile":1.5,"stretch":.6,"lid":1.05},{"smile":1.9,"stretch":1.,"brow":1.2,"lid":1.2,"tear":.4},{"smile":-.7,"brow":1.,"lid":.75,"tear":.45},
	{"smile":.2,"jaw":.8,"stretch":-.4,"lid":1.2,"lift":Vector2(1,1)},{"smile":1.2,"jaw":.6,"stretch":.3,"squint":.8},{"smile":.4,"cat":.6,"turn":Vector2(.9,.1),"g":Vector2(0,0)},{"smile":.3,"cat":.8,"g":Vector2(1,-.4)},{"smile":.6,"lid":.0},{"smile":1.3,"smile_side":.8,"stretch":.5,"brow_side":-.6,"turn":Vector2(-.5,-.2),"roll":.2}]
func _init():
	var bg:=ColorRect.new()
	bg.color=Color("f6e6d2")
	bg.size=Vector2(1280,720)
	root.add_child(bg)
	var base:=ImageTexture.create_from_image(Image.create_empty(34,34,false,Image.FORMAT_RGBA8))
	var tiny:="table" in OS.get_cmdline_user_args()
	for d in 3:for x in POSES.size():
		var r:=TextureRect.new()
		r.texture=base
		r.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		r.size=Vector2(68,68)
		r.scale=Vector2.ONE*((128. if not tiny else 128.)/68.*.98)
		r.position=Vector2(x%5*128,x/5*128+20)
		var mat:=ShaderMaterial.new()
		mat.shader=load("res://scripts/pip_head.gdshader")
		var p:Dictionary=POSES[x]
		for k in p:if k not in ["g","lid"]:mat.set_shader_parameter(k,p[k])
		mat.set_shader_parameter("design",d)
		if not tiny:mat.set_shader_parameter("res",192.)
		for e in ["l","r"]:
			mat.set_shader_parameter("gaze_"+e,p.get("g",Vector2.ZERO))
			mat.set_shader_parameter("lid_"+e,p.get("lid",1.))
		r.material=mat
		r.set_meta("d",d)
		root.add_child(r)
	for d in 3:
		for c in root.get_children():if c.has_meta("d"):c.visible=c.get_meta("d")==d
		for i in 4:await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://head%d.png"%d)
	print("PASS heads")
	quit()
