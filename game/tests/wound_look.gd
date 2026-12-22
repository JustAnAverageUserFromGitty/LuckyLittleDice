extends SceneTree
## Every open wound, large: the picture itself and the living face on the table. -- shots
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	var m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await create_timer(.6).timeout
	m.tut=-1
	m.hz.answers.merge({"group_photo":true,"fake_end":true,"story":0.},true)
	for k in ["admitted","devlog","fakeend"]:m.hz.meta.append(k)
	m.morph.set_process(false)
	m.runs=14
	for n in 6:
		var a:=Time.get_ticks_msec()
		m.morph.PipWound.patch(n,m.morph.PARTS[n][0],m.morph.PARTS[n][3],m.morph.PARTS[n][1]*136.,m.morph.PARTS[n][2]*136.*1.3)
		print("PATCH ",n," ",Time.get_ticks_msec()-a," ms")
		m.alive.preview={"wounds":n+1,"sewn":n}
		m._rebuild_faces()
		await create_timer(.5).timeout
		await RenderingServer.frame_post_draw
		var im:=root.get_texture().get_image()
		var s:=im.get_width()/640.
		im.get_region(Rect2i(Vector2i(m.pip_rect.get_global_rect().position*s),Vector2i(Vector2(68,68)*s))).save_png("user://wound_%d.png"%n)
	print("PASS")
	quit()
