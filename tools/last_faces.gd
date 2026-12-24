extends SceneTree
## Still pictures of Pip healed and of its last three faces (scripts/pip_alive.gdshader, pip_head.gdshader), one for every expression, for the scenes that only have a picture:
## game/assets/pip/last/<face>_<expression>.png. Run with a window: godot --path game -s ../tools/last_faces.gd -- FOLDER
func _init():
	var to:String=OS.get_cmdline_user_args()[0]
	var m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	for n in [m.arc,m.flashes,m.hiccup,m.props,m.spiral,m.friends,m.memory,m.campaign,m.clock,m.morph]:
		if n is Node:n.set_process(false)
	m.do_roll()
	while m.busy:await process_frame
	var V=m.alive
	for d in 4:
		V.preview={"final":true,"design":d-1,"after":false} if d>0 else {"wounds":6,"sewn":6}
		for k in ["normal","blank","happy","worried","sad","blink"]:
			V.held="normal" if k=="blink" else k
			V.blink_at=V.t+9.
			for i in 50:await process_frame
			assert(V.form==("final" if d>0 else "portrait"))
			var from:ShaderMaterial=m.pip_rect.material
			var look:=ShaderMaterial.new()
			look.shader=from.shader
			for u in from.shader.get_shader_uniform_list():
				var is_now=from.get_shader_parameter(u.name)
				if is_now!=null:look.set_shader_parameter(u.name,is_now)
			for q in [["shift",Vector2.ZERO],["squash",Vector2.ONE],["lean",0.],["breath",0.],["turn",Vector2.ZERO],["roll",0.],["live",1.],["gaze_l",Vector2.ZERO],["gaze_r",Vector2.ZERO],["tear",0.]]:look.set_shader_parameter(q[0],q[1])
			for q in ["lid_l","lid_r"]:look.set_shader_parameter(q,0. if k=="blink" else 1.)
			var v:=SubViewport.new()
			v.size=Vector2i(136,136)
			v.size_2d_override=Vector2i(m.pip_rect.size)
			v.size_2d_override_stretch=true
			v.transparent_bg=true
			v.disable_3d=true
			v.render_target_update_mode=SubViewport.UPDATE_ALWAYS
			var r:=TextureRect.new()
			r.texture=m.pip_tex["normal"]
			r.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
			r.size=m.pip_rect.size
			r.material=look
			v.add_child(r)
			root.add_child(v)
			for i in 5:await process_frame
			await RenderingServer.frame_post_draw
			if d==0 and k=="normal":print("LOOK ",look.shader," live ",look.get_shader_parameter("live")," smile ",look.get_shader_parameter("smile")," from ",from==m.pip_rect.material)
			var im:=v.get_texture().get_image()
			im.convert(Image.FORMAT_RGBA8)
			im.save_png(to.path_join("%s_%s.png"%[["healed","smile","hollow","portrait"][d],k]))
			v.free()
	print("PASS last faces")
	quit()
