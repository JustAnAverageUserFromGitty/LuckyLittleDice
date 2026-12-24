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
		assert(n.get("smash",0)>5 and n.get("smash",0)<30)                # rare: one cleaning in eighteen or so
		print("PASS odds")
		quit()
		return
	if "late" in a:                                                    # as the user had it: the last stage, every piece of him off, just lost
		m.hz.answers.merge({"wounds":6,"sewn":5,"blood":.9,"flood":.8,"rip_stage":10},true)
		m.hz.answers.merge({"story":80.,"group_photo":true,"fake_end":true},true)
		m.hz.meta.append_array(["admitted","fakeend","devlog"])
		m.clock.data(m.hz.answers,20).merge({"story":80,"credit":80.},true)
		assert(m.arc_stage()==10)
		m._rebuild_faces()
		for k in 40: await process_frame
	if "junk" in a: await junk()
	await process_frame                                                # the moment the button is pressed: before the nodes of this frame run
	assert(m.morph.begin_wipe())
	var w=m.morph.wipe
	if "junk" in a:
		for k in 6: await process_frame
		await RenderingServer.frame_post_draw
		var film:Image=w.smudge.view.get_texture().get_image()
		var full:=0
		for y in range(0,720,12):
			for x in range(0,1280,12): full+=int(film.get_pixel(x,y).a>.02)
		print("FILM before the first stroke: ",full," of 6420 spots are not empty")
		print("PASS junk" if full==0 else "FAIL somebody else's memory is in the picture")
		quit(int(full>0))
		return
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

## What an hour of playing leaves behind on the graphics card: used pictures of the same size, given back.
func junk():
	var all:=[]
	for k in 24:
		var v:=SubViewport.new()
		v.size=Vector2i(1280,720)
		v.transparent_bg=true
		v.disable_3d=true
		v.render_target_update_mode=SubViewport.UPDATE_ALWAYS
		var c:=ColorRect.new()
		c.size=Vector2(1280,720)
		c.color=Color(1,1,1,.8)
		v.add_child(c)
		root.add_child(v)
		all.append(v)
	for k in 5: await process_frame
	for v in all: v.free()
	for k in 5: await process_frame
