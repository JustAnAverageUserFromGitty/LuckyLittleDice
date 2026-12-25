extends "res://tests/scopo_play.gd"
## The chase (SCOPO), with the front door broken open again after he has shut it: can he still shut it and get to the end?
##   -s tests/scopo_shut.gd
func run():
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	check(m.fears.open_room("SCOPO",true),"opens")
	r=m.meta.hall
	while not r.visible:await process_frame
	while r.t<1.5:await process_frame
	r.title_out=-9.
	r.lid.position.y=2000.
	var front:Dictionary=r.doors.filter(func(q):return q.name=="mine front")[0]
	r.stage="chase"
	r.at_=r.t
	r.unlocked=true
	r.hunt={"mode":"run","seen":Vector3.ZERO,"lost":0.,"path":[],"next":0.,"wait":0.,"run":0.,"hid":true}
	r.town.stranger.global_position=Vector3(0,0,-70.)
	r.cam.position=Vector3(r.DOOR.x-1.6,r.eye,r.DOOR.z+.9)
	# He has shut it, and somebody opens it from outside while he is further in.
	r.home_shut=true
	r._move_door(front,true,2.2)
	for i in 90:
		r.town.stranger.global_position=Vector3(0,0,-70.)
		await process_frame
	check(front.open>.9,"it was broken open")
	check(not r.home_shut,"the room knows that")
	check(r.goal().get("at",Vector3.ZERO)==r.DOOR,"and he is sent to the door")
	r.cam.position=Vector3(r.DOOR.x-1.25,r.eye,r.DOOR.z)
	r.yaw=-PI*.5
	r.pitch=0.
	r.last_view=Vector2(r.pitch,r.yaw)
	r.cam.rotation=Vector3(0,r.yaw,0)
	for i in 40:
		r.yaw=-PI*.5
		r.pitch=0.
		await process_frame
	check(r.offered=="Shut the door","it can be shut: "+r.offered)
	r._press(KEY_E)
	var by:float=r.t+6.
	while r.stage=="chase" and r.t<by:
		r.town.stranger.global_position=Vector3(0,0,-70.)
		await process_frame
	check(r.stage=="home","and then he is home: "+r.stage)
	print("PASS scopo_shut")
	quit()
