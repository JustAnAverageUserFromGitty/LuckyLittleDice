extends SceneTree
## Pictures only: every Pip the story can show on the table, stage by wounds. -- shots
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	var m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await create_timer(1.).timeout
	m.tut=-1
	m.hz.answers.merge({"group_photo":true,"fake_end":true,"story":0.},true)
	m.hz.answers.erase("m013")
	for k in ["admitted","devlog","fakeend"]:m.hz.meta.append(k)
	m.morph.set_process(false)
	var rows:=[[2,0,0,0,0],[9,1,0,0,2],[10,2,1,0,3],[12,3,2,0,3],[14,4,3,0,4],[16,5,4,0,4],[18,0,0,0,4],[18,6,5,0,5],[18,6,6,0,5],[18,9,9,0,5],[18,6,5,1,5]]
	var all:=Image.create_empty(6*150,rows.size()*150,false,Image.FORMAT_RGBA8)
	for y in rows.size():
		var R=rows[y]
		m.runs=R[0]
		m.hz.answers.wounds=R[1]
		m.hz.answers.sewn=R[2]
		m.hz.answers["wrapped"]=R[3]==1
		for i in 5:m.hz.fade[i]=3 if i<R[4] else 0
		m._rebuild_faces()
		print("ROW ",y," run ",R[0]," stage ",m.arc_stage()," wounds ",m.morph.wounds()," sewn ",m.morph.sewn()," wrapped ",m.morph.wrapped()," size ",m.pip_tex.normal.get_size())
		var x:=0
		for k in ["normal","blink","happy","worried","blank","sad"]:
			var im:Image=m.pip_tex[k].get_image().duplicate()
			im.convert(Image.FORMAT_RGBA8)
			im.resize(148,148,Image.INTERPOLATE_NEAREST)
			all.blit_rect(im,Rect2i(0,0,148,148),Vector2i(x*150,y*150))
			x+=1
	all.save_png("user://sheet.png")
	quit()
