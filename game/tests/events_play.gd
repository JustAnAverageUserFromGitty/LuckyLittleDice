extends SceneTree
## Plays the big sequences through the real table. -- [ids|all] [gentle] [more|silent] [film] [shots]
## Checks: starts only when the table is quiet, the board comes back exactly, pause really pauses, leaving works.
var m
var args:=[]
var ended:=[]

func key(code:Key):
	var k:=InputEventKey.new()
	k.keycode=code
	k.pressed=true
	root.push_input(k,true)

func point(at:Vector2):
	var e:=InputEventMouseMotion.new()
	e.position=at
	root.push_input(e,true)

func check(ok:bool,what:String):
	if not ok:
		print("FAIL ",what)
		quit(1)

func board()->String:
	var d:={}
	for k in m.events.KEEP:d[k]=m.get(k)
	return JSON.stringify(d)

func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	args=Array(OS.get_cmdline_user_args())
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.text_speed=45.
	await create_timer(1.).timeout
	m.do_roll()
	while m.busy:await process_frame
	await create_timer(.6).timeout
	m.events.finished.connect(func(id,how,data):ended.append([id,how,data]))
	var ids:Array=m.events.list()
	if not args.has("all") and not args.is_empty() and ids.has(args[0]):ids=[args[0]]
	for id in ids:await one(id)
	check(root.get_children().size()>0,"tree")
	print("PASS events ",ended)
	await preload("res://tests/finish_audio.gd").drain(m)
	quit()

func one(id:String):
	var was:=board()
	var film:=args.has("film")
	if not film:
		# Opened and left at once, then cancelled: nothing may be left behind.
		check(m.events.ready_for(id),"ready "+id)
		check(m.events.play(id),"play "+id)
		check(not m.events.play(id),"only one at a time")
		check(m.scene(),"counts as a scene")
		for i in 40:await process_frame
		key(KEY_ESCAPE)
		var at:float=m.events.now.t
		for i in 20:await process_frame
		check(m.events.now.held and m.events.now.t==at,"pause stops the clock")
		key(KEY_ESCAPE)
		for i in 5:await process_frame
		check(m.events.now.t>at,"and goes on")
		m.events.now.finish("left")
		await process_frame
		check(not m.scene() and board()==was and m.pip_rect.self_modulate.a==1.,"left clean "+id)
	var slow:=0.
	var n:=0
	var gap:=0.
	check(m.events.play(id,{"gentle":args.has("gentle")}),"play again "+id)
	var ev=m.events.now
	var start:=Time.get_ticks_usec()
	while is_instance_valid(ev) and not ev.over:
		n+=1
		if id=="happier" and not args.has("silent") and ev.asking and ev.buttons.visible and ev.said>=ev.speaking.length():
			if gap==0.:gap=ev.t+1.6
			elif ev.t>gap:
				key(KEY_1 if args.has("more") or ev.take<5 else KEY_2)
				gap=0.
		if id=="closer":point(Vector2(320+150*sin(ev.t*.5),170+60*sin(ev.t*.83)))
		if args.has("shots") and n%45==0:root.get_texture().get_image().save_png("user://%s_%04d.png"%[id,n])
		await process_frame
		if n>30*140:
			check(false,id+" never ends")
			return
	var took:=(Time.get_ticks_usec()-start)/1000./n
	print("TIME %s: %.1f s of scene, %.2f ms a frame"%[id,n/30.,took])
	await process_frame
	check(not m.scene() and m.events.active=="","ended "+id)
	check(board()==was,"board back "+id)
	check(m.goal_lbl.text==("%d / %d points"%[m.score,m.target]) and m.sfx.change_gain==1.,"table back "+id)
	await create_timer(3. if film else .5).timeout
