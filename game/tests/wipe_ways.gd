extends SceneTree
## Each way Pip can clean the glass, start to end: -s tests/wipe_ways.gd -- ROUTE [shots]
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	var a:=OS.get_cmdline_user_args()
	var m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.menus.outside_ok=false
	m.tut=-1
	m.hz.answers.merge({"blood":.5,"flood":.3,"wounds":1,"sewn":1},true)
	if a[0]=="odds":
		var n:={}
		for i in 400:
			m.hz.answers.blood=.4
			m.morph.begin_wipe()
			var r:String=m.morph.wipe.route
			n[r]=int(n.get(r,0))+1
			if r=="smash":m.hz.answers["lcd_wash"]=int(m.hz.answers.get("cleanups",0))
			m.morph.wipe.stop()
			m.morph.wipe.free()
			m.morph.finish_wipe()
		print("ODDS ",n)
		assert(n.smash>50)
		print("PASS odds")
		quit()
		return
	assert(m.morph.begin_wipe())
	var w=m.morph.wipe
	w.route=a[0]
	if a[0]=="other":w.lines=["Many hands, light work.","Someone taught me that.","...","Both of mine are over here."]
	var began:float=m.t_time
	var k:=0
	while is_instance_valid(w) and w.active and k<1200:
		if k>=60 and k%28==0:
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_jpg("user://way_%04d.jpg"%k)
		k+=1
		await process_frame
	assert(not m.morph.busy and m.morph.blood()==0. and m.morph.flood()==0.)
	for b in AudioServer.bus_count:assert(not AudioServer.is_bus_mute(b))
	print("PASS ",a[0]," ",snappedf(m.t_time-began,.1)," s")
	quit()
