extends SceneTree
## Plays real hands while Pip's eyes turn real and go back. -- [film] [gentle] [unseen] [shots]
var m
var how:=[]
func check(ok:bool,what:String):
	if not ok:
		print("FAIL ",what)
		quit(1)
func point(at:Vector2):
	var e:=InputEventMouseMotion.new()
	e.position=at
	root.push_input(e,true)
func roll():
	m.do_roll()
	var n:=0
	while m.busy and n<200:
		n+=1
		await process_frame
func _corner()->Image:
	var im:=root.get_texture().get_image()
	var k:=im.get_width()/640.
	var top:float=m.pip_rect.position.y
	return im.get_region(Rect2i(Vector2i(Vector2(22,top+20)*k),Vector2i(Vector2(48,26)*k)))
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	var args:=Array(OS.get_cmdline_user_args())
	var film:=args.has("film")
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	await create_timer(1.5).timeout
	var live=m.events.live
	check(live.ready_for(),"ready")
	live.left.connect(func(x):how.append(x))
	var sprite:PackedByteArray=m.pip_tex["normal"].get_image().get_data()
	check(live.start({"arrive":26. if film else 6.,"stay":14. if film else 5.,"gentle":args.has("gentle")}),"start")
	check(not m.scene(),"the game goes on")
	point(Vector2(260,300))
	# The first eyes are the sprite's own: compare Pip's corner before and after they take over, both open.
	if not film and not args.has("gentle") and not args.has("unseen"):
		while live.waiting:await process_frame
		for i in 12:await process_frame
		live.face.blinking=false
		m.say("...","normal")
		m.blink_t=9.
		for i in 10:await process_frame
		live.face.eyes=0.
		live.t=0.
		await process_frame
		var with_:=_corner()
		live.face.visible=false
		live.on=false
		for i in 2:await process_frame
		var off:=0
		var without:=_corner()
		for y in with_.get_height():for x in with_.get_width():
			if with_.get_pixel(x,y).is_equal_approx(without.get_pixel(x,y)):continue
			off+=1
		print("pixels that differ at the start: ",off," of ",with_.get_width()*with_.get_height())
		live.on=true
		live.face.blinking=true
	var n:=0
	var hands:=0
	var most:=0.
	while live.on and n<30*120:
		n+=1
		if live.on:most=maxf(most,live.face.eyes)
		if args.has("shots") and n%20==0:root.get_texture().get_image().save_png("user://live_%04d.png"%n)
		# An ordinary player: roll, keep a few, roll, score, read.
		if n%84==10 and m.phase=="play":m.do_roll()
		elif n%84==52 and m.cur[0]>=0 and m.phase=="play" and not m.busy:
			m.hold(n%5)
		elif n%252==240 and m.cur[0]>=0 and not m.busy and m.phase=="play":
			m.score=0
			m.target=9999
			m.hands=4
			m.do_score()
			hands+=1
		if live.on and live.t>live.plan.arrive+(5. if film else 1.) and not args.has("unseen"):
			point(Vector2(260,300).lerp(Vector2(60,64),smoothstep(0.,1.,live.t-live.plan.arrive-(5. if film else 1.))))
		await process_frame
	check(how==["unnoticed" if args.has("unseen") else "noticed"],"how it ended "+str(how))
	check(most<.45 if args.has("gentle") else most>.97,"how far it went %.2f"%most)
	check(m.pip_tex["normal"].get_image().get_data()==sprite and m.pip_rect.self_modulate.a==1. and m.sfx.change_gain==1.,"nothing left behind")
	check(hands>0 or not film,"hands were played")
	# A big sequence takes over cleanly.
	while m.busy:await process_frame
	await create_timer(.4).timeout
	check(live.start({"arrive":1.,"stay":60.}),"again")
	for i in 20:await process_frame
	if m.events.ready_for("count"):
		m.events.play("count")
		await process_frame
		check(not live.on,"hands over to a sequence")
		m.events.cancel()
		await process_frame
	live.stop()
	print("PASS live ",how," hands ",hands," most %.2f"%most)
	if film:await create_timer(3.).timeout
	await preload("res://tests/finish_audio.gd").drain(m)
	quit()
