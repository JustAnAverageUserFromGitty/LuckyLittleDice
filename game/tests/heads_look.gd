extends SceneTree
## Close pictures of every head in daylight, with the colours the park gives them: from behind, from the side and three quarters.
##   -s tests/heads_look.gd            user://heads.png
const People := preload("res://scripts/rooms/people.gd")
const Town := preload("res://scripts/rooms/scopo_town.gd")
const WHO := ["man_tee","man_shirt","man_still","man_jog","man_coat","man_gown","woman_blouse","woman_dress","woman_scrubs","woman_old","boy","girl"]
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	call_deferred("run")
func run():
	var v := SubViewport.new()
	v.size = Vector2i(300,300)
	v.own_world_3d = true
	v.msaa_3d = Viewport.MSAA_4X
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(v)
	var cam := Camera3D.new()
	cam.fov = 14
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = ProceduralSkyMaterial.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = .8
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	cam.environment = env
	v.add_child(cam)
	cam.current = true
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-.85,.6,0)
	sun.light_energy = 1.7
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 12.
	v.add_child(sun)
	var worn: Dictionary = {}
	var c := (Town as Script).get_script_constant_map()
	for k in c: if c[k] is Dictionary and c[k].has("man_tee"): worn = c[k]
	var sheet := Image.create_empty(300*12,900,false,Image.FORMAT_RGB8)
	for i in WHO.size():
		var p = People.new()
		v.add_child(p)
		var how: Dictionary = worn.get(WHO[i],{}).duplicate()
		how["seed"] = 3
		p.make(WHO[i],how)
		p.play("Idle",0.)
		for k in 20: p.step(1/30.)
		var head: Vector3 = p.head()
		for w in 3:
			var a: float = [PI-.35,PI*.5,.55][w]
			cam.position = head+Vector3(sin(a),.16,cos(a))*1.9
			cam.look_at(head-Vector3(0,.05,0))
			for q in 3: await process_frame
			await RenderingServer.frame_post_draw
			var im := v.get_texture().get_image()
			im.convert(Image.FORMAT_RGB8)
			sheet.blit_rect(im,Rect2i(0,0,300,300),Vector2i(i*300,w*300))
		p.free()
	sheet.save_png("user://heads.png")
	print("PASS heads_look pictures")
	quit()
