extends "res://tests/room_speed.gd"
## He looks down at himself in the sunny streets of Scopophobia: -s tests/own_street_look.gd -- shots x   Pictures: user://street_*.png
func run():
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	m.fears.open_room("SCOPO",true)
	r=m.meta.hall
	while not r.visible:await process_frame
	var n:=0
	var body:=0
	var far:=0.
	for s in (SPOTS.SCOPO if not SPOTS.SCOPO.is_empty() else r.SPOTS):
		r.speed_spot({"at":s[1],"to":s[2],"stage":s[3]})
		r.scare=-1.
		r.controls_at=0.
		r.t=maxf(r.t,1.)
		await create_timer(.1).timeout
		for way in [0.,PI]:
			r.yaw+=way
			for k in 12:
				r.pitch=-.80
				r.controls_at=0.
				r.scare=-1.
				r.exiting=-1.
				await process_frame
				if r.figure_below.visible:
					for f in r.figure_below.man.feet:
						var d:=Vector2(f.at.x-r.cam.position.x/r.figure_below.size,f.at.z-r.cam.position.z/r.figure_below.size).length()
						if d>.6:print("FAR ",s[0],int(way>0.)," ",k," ",snappedf(d,.01)," foot ",f.at," u ",snappedf(f.u,.01)," cam ",r.cam.position," since ",r.figure_below.since," size ",r.figure_below.size," speed ",r.figure_below.man._speed.length())
						far=maxf(far,Vector2(f.at.x-r.cam.position.x/r.figure_below.size,f.at.z-r.cam.position.z/r.figure_below.size).length())
			r.view.get_texture().get_image().save_png("user://street_%s_%d.png"%[s[0],int(way>0.)])
			n+=1
			if r.figure_below.visible:body+=1
			else:print("no body: ",s[0]," t ",r.t," controls ",r.controls_at," scare ",r.scare," exiting ",r.exiting," paused ",r.room_paused)
	assert(body>=n-2,"his body is missing")
	assert(far<.6,"a foot %.2f m away from him"%far)      # a jump and a half turn: his legs stay under him
	print("PASS street ",n,", feet at most ",snappedf(far,.01)," m away")
	quit()
