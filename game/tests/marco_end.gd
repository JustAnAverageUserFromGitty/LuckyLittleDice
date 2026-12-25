extends "res://tests/scopo_play.gd"
## The two ends of the arcade (MARCO), and what one sees of them.   -s tests/marco_end.gd -- won|caught [shots] [gentle]
func _process(_dt:float)->bool:return false

func run():
	var gentle:=args.has("gentle")
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	if gentle:m.menus.flashes_ok=false
	check(m.fears.open_room("MARCO",true),"opens")
	r=m.meta.hall
	while not r.visible:await process_frame
	while r.t<1.1:await process_frame
	key(KEY_E)
	while r.t<r.controls_at+.4 or not r.intro.ended:await process_frame
	r.title_out=-9.
	if args.has("caught"):
		r.seeker.at=Vector2(.6,-3.4)
		r.cam.position=Vector3(0,r.eye,-3.)
		r.yaw=PI                           # his back to it
		r.seeker.sure=1.
		r.seeker.gap=0
	else:
		for item in r.tasks.list:
			r.tasks.finish(item.id)
		r.cam.position=Vector3(.3,r.eye,-1.3)
		r.yaw=PI*.9
		for i in 3:await process_frame
		check(r.offered=="Leave","he can leave")
		key(KEY_E)
		if gentle:check(r.closing_<0.,"the gentle one just lets him go")
		else:
			check(r.closing_>=0.,"the door sticks")
			for s in [.6,1.3,2.4,2.9,3.6,4.2,4.7,5.4,5.95,6.6]:
				while alive() and r.closing_>=0. and r.closing_<s:await process_frame
				await shot("door%03d"%int(s*100))
	if not gentle:
		var ms:=Time.get_ticks_msec()+9000
		while alive() and r.seized<0. and Time.get_ticks_msec()<ms:await process_frame
		var shown:=0.
		var seen_:=0.
		var next:=0.
		while alive() and r.seized>=0.:
			var d:Vector3=r.clown.head.global_position-r.cam.global_position
			shown=r.seized
			if r.seized>.14 and d.normalized().dot(-r.cam.global_basis.z)>.86 and r.veil.modulate.a<.1:seen_+=1./30.
			if r.seized>=next:
				await shot("seized%03d"%int(r.seized*100))
				next+=.16
			else:await process_frame
		print("FACE shown %.2f s, in the middle of the picture %.2f s"%[shown,seen_])
		check(seen_>.9,"he sees its face for long enough")
	var to:=Time.get_ticks_msec()+15000
	while alive() and Time.get_ticks_msec()<to:await process_frame
	check(not alive(),"and that is the end")
	print("ANSWER ",m.hz.answers.get("marco","-"))
	print("PASS marco end ",args)
	quit()
