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
		if a[0]=="fog":
		print("FINGER at most ",snappedf(off,.01)," from the line over ",drawn," frames")
		assert(drawn>20 and off<1.)
	print("PASS odds")
		quit()
		return
	assert(m.morph.begin_wipe())
	var w=m.morph.wipe
	w.route=a[0]
	if a[0]=="other":w.lines=["Many hands, light work.","Someone taught me that.","...","Both of mine are over here."]
	var began:float=m.t_time
	var k:=0
	var off:=0.
	var drawn:=0
	while is_instance_valid(w) and w.active and k<1200:
		if a[0]=="fog" and not w.arms.is_empty():                       # the fingertip is where the line is being drawn
			var u:float=w.elapsed-1.9-4*w.SWEEP-1.65
			if u>1.4 and u<3.7:
				var ink:Array=w._ink(u)
				if ink[1]<.02:
					off=maxf(off,w.arms[0][1].tip.distance_to(w.spot+w._drawing(ink[0])))
					drawn+=1
		if k>=60 and k%28==0:
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_jpg("user://way_%04d.jpg"%k)
		k+=1
		await process_frame
	assert(not m.morph.busy and m.morph.blood()==0. and m.morph.flood()==0.)
	for b in AudioServer.bus_count:assert(not AudioServer.is_bus_mute(b))
	if a[0]=="fog":
		print("FINGER at most ",snappedf(off,.01)," from the line over ",drawn," frames")
		assert(drawn>20 and off<1.)
	print("PASS ",a[0]," ",snappedf(m.t_time-began,.1)," s")
	quit()
