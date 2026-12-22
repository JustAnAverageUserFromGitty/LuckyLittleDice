extends "res://tests/alpha_test.gd"
## Deterministic camera study. Stage a single approach in the arcade, then
## let the actual seeker, collisions, gaze, captions and audio do the work.
func turn(to:float):
	var start:float=r.yaw
	for i in 24:
		r.yaw=lerpf(start,to,smoothstep(0.,1.,float(i+1)/24.))
		await process_frame

func run():
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	assert(m.fears.open_room("MARCO",true))
	r=m.meta.hall
	while not r.visible:await process_frame
	await frames(40)
	key(KEY_E)
	while not r.intro.ended or r.t<r.controls_at+4.8:await process_frame
	r.hinted=true
	r.cam.position=Vector3(0,1.38,-1.2)
	r.yaw=1.65
	var s=r.seeker
	s.ear.seed=716
	s.at=Vector2(0,-7.5)
	s.from=s.at
	s.to=s.at
	s.lurch=1.
	s.gap=0.
	s.facing=Vector2(0,1)
	s.go(Vector2(0,-1.5))
	await frames(3)
	assert(not r.observed)
	print("Start frame ",Engine.get_process_frames())
	key(KEY_M)
	await frames(54)
	await turn(0.)
	assert(r.observed and r.heard.size()==1)
	var far:Vector2=s.at
	await frames(62)
	assert(s.at==far)
	await turn(-1.7)
	await frames(51)
	await turn(0.)
	var near:Vector2=s.at
	print("Frozen at ",far," then ",near)
	assert(r.observed and near.distance_to(far)>.45)
	key(KEY_M)
	await frames(75)
	assert(r.heard.size()==2 and s.at==near)
	print("PASS arcade camera study at ",Engine.get_process_frames())
	key(KEY_ESCAPE)
	key(KEY_L)
	await frames(55)
	await preload("res://tests/finish_audio.gd").drain(m)
	quit()
