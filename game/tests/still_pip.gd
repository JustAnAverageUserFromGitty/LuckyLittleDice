extends SceneTree
## Is any Pip at the table a still picture? Every state of the story and every feeling: -s tests/still_pip.gd -- shots x
## For each it asks pip_alive which face it can move, and takes a picture (user://still.png). "plain" and "" are faces that do not move.
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	var m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	var states:=[["new",{}]]
	for d in [1.2,2.2,3.2]:states.append(["dist %d"%int(d),{"dist":d}])
	for w in [[1,0],[1,1],[2,1],[2,2],[3,2],[3,3],[4,4],[5,5],[6,6]]:states.append(["torn %d sewn %d"%w,{"wounds":w[0],"sewn":w[1]}])
	states.append(["calm again",{"wounds":3,"sewn":3,"false_normal":30.}])
	states.append(["wrapped",{"wounds":2,"sewn":2,"wrapped":true}])
	var ex:=["normal","blank","happy","worried","sad"]
	var still:=[]
	var sheet:=Image.create_empty(ex.size()*150,states.size()*150,false,Image.FORMAT_RGB8)
	for y in states.size():
		var q:Dictionary=states[y][1]
		m.hz.dist=q.get("dist",0.)
		m.hz.answers.wounds=q.get("wounds",0)
		m.hz.answers.sewn=q.get("sewn",0)
		m.hz.answers.wrapped=q.get("wrapped",false)
		m.hz.answers.wrap_at=[m.runs,m.round_n]
		m.morph.wrap_at=[m.runs,m.round_n]
		m.arc.false_normal=q.get("false_normal",0.)
		m._rebuild_faces()
		for x in ex.size():
			m.pip_expr=ex[x]
			m.pip_rect.texture=m.pip_tex[ex[x]]
			for k in 12:await process_frame
			var f:String=m.alive.form
			if f in ["","plain"] and not ("wrapped" in q):still.append("%s, %s: %s, %d px"%[states[y][0],ex[x],"nothing" if f=="" else f,m.pip_rect.texture.get_width()])
			if DisplayServer.get_name()!="headless":
				await RenderingServer.frame_post_draw
				var im:=root.get_texture().get_image()
				var z:=im.get_width()/640.
				im.convert(Image.FORMAT_RGB8)
				im=im.get_region(Rect2i(int(6*z),int(12*z),int(76*z),int(76*z)))
				im.resize(150,150,Image.INTERPOLATE_NEAREST)
				sheet.blit_rect(im,Rect2i(0,0,150,150),Vector2i(x*150,y*150))
	sheet.save_png("user://still.png")
	# The start screen: the numbers have to reach the picture there, and leave it again.
	m.hz.answers.wrapped=false
	m.menus.title.show()
	await create_timer(1.).timeout
	var q=m.menus.title_pip
	var seen:={}
	for k in 90:
		await process_frame
		if q.material:seen[[snappedf(q.material.get_shader_parameter("squash").y,.001),q.material.get_shader_parameter("gaze_l")]]=true
	if q.material==null or m.alive.form!="drawn" or seen.size()<20:still.append("start screen: %s, %d different"%[m.alive.form,seen.size()])
	var t2=preload("res://scripts/title_portrait.gd").face({"horror":{"answers":{"wounds":1,"sewn":1}}})
	q.texture=t2
	await create_timer(.3).timeout
	if m.alive.form!="eyes":still.append("start screen, sewn eyes: "+m.alive.form)
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://title.png")
	m.menus.title.hide()
	await create_timer(.3).timeout
	if q.material!=null or m.pip_rect.material==null:still.append("back at the table")
	for s in still:print("STILL ",s)
	print("FAIL %d faces do not move"%still.size() if not still.is_empty() else "PASS every face moves")
	quit(1 if not still.is_empty() else 0)
