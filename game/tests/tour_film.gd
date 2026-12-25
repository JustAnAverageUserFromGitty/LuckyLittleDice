extends SceneTree
## Somebody plays a room at a person's pace, to be filmed or looked at.  -s tests/tour_film.gd -- F051|MARCO [film]
var m
var r
var result=""
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	preload("res://scripts/rooms/room.gd").leave_mouse=true
	call_deferred("run")
func alive()->bool:return is_instance_valid(r)
func wait(s:float):
	var to:float=r.t+s
	while alive() and r.t<to:await process_frame
func hold(k:Key,down:bool):
	var e:=InputEventKey.new()
	e.keycode=k
	e.physical_keycode=k
	e.pressed=down
	Input.parse_input_event(e)
func press(k:Key):
	var e:=InputEventKey.new()
	e.keycode=k
	e.pressed=true
	r._input(e)
func turn(yaw:float,pitch:=0.,quick:=.07):
	for i in 90:
		if not alive():return
		r.yaw=lerp_angle(r.yaw,yaw,quick)
		r.pitch=lerpf(r.pitch,pitch,quick)
		await process_frame
		if absf(angle_difference(r.yaw,yaw))<.015 and absf(r.pitch-pitch)<.015:return
func look(p:Vector3,quick:=.07):
	var d:Vector3=p-r.cam.position
	await turn(atan2(-d.x,-d.z),atan2(d.y,Vector2(d.x,d.z).length()),quick)
func go(p:Vector2,near:=.35,limit:=14.):
	hold(KEY_W,true)
	var to:float=r.t+limit
	while alive() and r.t<to:
		var d:=p-Vector2(r.cam.position.x,r.cam.position.z)
		if d.length()<near:break
		r.yaw=lerp_angle(r.yaw,atan2(-d.x,-d.y),.09)
		r.pitch=lerpf(r.pitch,-.03,.05)
		await process_frame
	hold(KEY_W,false)
func run():
	var id:=OS.get_cmdline_user_args()[0]
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	assert(m.fears.open_room(id,true))
	r=m.meta.hall
	r.done.connect(func(v):result=str(v))
	while not r.visible:await process_frame
	await call("tour_"+id)
	for i in 900:
		if not alive():break
		await process_frame
	await create_timer(1.5).timeout
	print("PASS tour ",id," ",result)
	quit()

## He looks at every landing before he decides, and turns round when he is told to.
func tour_F051():
	var looked:=0.
	var floors:=-1
	while alive() and not r.opening:
		await process_frame
		if not alive():return
		if r.floors_!=floors:
			floors=r.floors_
			looked=0.
		if not r.held_at.is_empty() or r.offered=="Open the door":
			hold(KEY_W,false)
			if r.offered=="Open the door":
				await turn(PI,0.)
				await wait(.6)
				press(KEY_E)
				await wait(1.)
			continue
		var to:float=.08
		if r.stage=="count" and r.change!="" and r.deepest>.36:to=-.08
		if r.stage in ["nought","open"]:to=0.-r.at_ if absf(r.at_)<.12 else (.08 if r.at_>.35 else -.08)
		if r.stage=="run" and r.ran>=2:
			hold(KEY_W,false)
			to=-.12
		elif r.stage in ["first","count"] and r.at_>.33 and looked<2.4:
			looked+=1./30.
			hold(KEY_W,false)
			r.yaw=lerp_angle(r.yaw,.35*sin(looked*2.2),.06)
			r.pitch=lerpf(r.pitch,-.12,.06)
			continue
		else:hold(KEY_W,true)
		var d:Vector3=r.Place.on_path(r.at_+to)-r.cam.position
		if r.stage in ["nought","open"] and absf(r.at_)<.05:
			hold(KEY_W,false)
			d=Vector3(0,0,1)
		r.yaw=lerp_angle(r.yaw,atan2(-d.x,-d.z),.14)
		r.pitch=lerpf(r.pitch,-.14,.08)

func tour_MARCO():
	while not r.intro.ended or r.t<r.controls_at:await process_frame
	r.seeker.config.sight=0.
	await wait(2.5)
	await go(Vector2(-4,-3.6))
	await go(Vector2(-4,-7.5))
	await look(Vector3(-5.2,1.3,-10.))
	press(KEY_M)
	await wait(3.6)
	await look(Vector3(-3.,1.3,-8.4))
	await wait(1.6)
	await go(Vector2(-4,-7.7))
	await go(Vector2(-7.3,-7.7))
	await look(Vector3(-8.72,1.4,-10.6))
	await wait(1.4)
	await go(Vector2(-7.45,-5.2))
	await look(Vector3(-8.5,1.6,-4.4))
	await wait(.6)
	press(KEY_E)
	await wait(3.4)
	await go(Vector2(-7.4,-7.6))
	await go(Vector2(-4.1,-7.6))
	await go(Vector2(-4.,-13.9))
	await look(Vector3(0,1.4,-12.))
	await wait(1.2)
	press(KEY_M)
	await wait(3.)
	await go(Vector2(-4.4,-17.))
	await look(Vector3(-5.1,1.45,-18.9))
	await wait(1.8)
	await go(Vector2(-7.3,-16.9))
	await look(Vector3(-8.5,1.75,-16.6))
	press(KEY_E)
	await wait(4.)
	print("LEFT ",r.tasks.left())
	r.leave("completed")
