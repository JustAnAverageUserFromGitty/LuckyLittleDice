extends SceneTree
## Does anybody's body come through their clothes? Everybody walks, stands and sits, with the skin bright pink and the clothes grey.
##   -s tests/skin_check.gd [-- plain]          Pictures: user://skin_<who>.png: three ways round, six moments.  plain: in their own colours
const WHO := ["man_tee","man_shirt","man_still","man_jog","man_coat","man_gown","woman_blouse","woman_dress","woman_scrubs","woman_old","boy","girl", "june", "dad"]
const People := preload("res://scripts/rooms/people.gd")
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	call_deferred("run")
func run():
	var plain := "plain" in OS.get_cmdline_user_args()
	var v := SubViewport.new()
	v.size = Vector2i(300,400)
	v.own_world_3d = true
	v.msaa_3d = Viewport.MSAA_4X
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(v)
	var cam := Camera3D.new()
	cam.fov = 28
	cam.environment = Environment.new()
	cam.environment.background_mode = Environment.BG_COLOR
	cam.environment.background_color = Color("dfe6ea")
	cam.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	cam.environment.ambient_light_color = Color.WHITE
	cam.environment.ambient_light_energy = .55
	v.add_child(cam)
	cam.current = true
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-.8,.5,0)
	v.add_child(sun)
	for who in WHO:
		var p = People.new()
		v.add_child(p)
		p.make(who,{"seed":3})
		if not plain:
			for part in p.find_children("*","MeshInstance3D",true,false):
				var s := StandardMaterial3D.new()
				var skin: bool = part.mesh.surface_get_material(0) and part.mesh.surface_get_material(0).resource_name == "skin"
				s.albedo_color = Color("ff00c8") if skin else Color("8f959b")
				s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED if skin else BaseMaterial3D.SHADING_MODE_PER_PIXEL
				s.cull_mode = BaseMaterial3D.CULL_DISABLED
				part.material_override = s
		var sheet := Image.create_empty(1800,1200,false,Image.FORMAT_RGB8)
		p.global_position = Vector3.ZERO
		p.walk_to(Vector3(0,0,30),1.25)
		for k in 30: p.step(1/30.)
		for k in 6:
			if k == 4:                                  # stands
				p.there = true
				p.velocity = 0.
				p.play("Idle",0.)
				for i in 40: p.step(1/30.)
			elif k == 5:
				p.sit("chair",p.global_position+Vector3(0,.50,0),0.)
				for i in 30: p.step(1/30.)
			else:
				for i in 5: p.step(1/30.)
			for w in 3:
				var a: float = [PI,PI*.5,0.][w]         # from behind, from the side, from the front
				var at: Vector3 = p.global_position+Vector3(0,.80,0)
				cam.position = at+Vector3(sin(a),.12,cos(a))*(3.7 if who not in ["boy","girl","june"] else 3.0)
				cam.look_at(at-Vector3(0,.02 if who not in ["boy","girl","june"] else .18,0))
				await process_frame
				await RenderingServer.frame_post_draw
				var im := v.get_texture().get_image()
				im.convert(Image.FORMAT_RGB8)
				sheet.blit_rect(im,Rect2i(0,0,300,400),Vector2i(k*300,w*400))
		sheet.save_png("user://skin_%s.png"%who)
		p.free()
	print("PASS skin_check pictures")
	quit()
