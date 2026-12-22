extends "res://tests/film_changes.gd"
## A film of the new things on the table: a dare, the cups, the box, and a late dare. Only for --write-movie: -s tests/film_table.gd
func click(down:bool):
	var e:=InputEventMouseButton.new()
	e.button_index=MOUSE_BUTTON_LEFT
	e.pressed=down
	e.position=m.touch.mouse
	e.global_position=e.position
	root.push_input(e,true)
func rest(s:float):
	var to:float=m.t_time+s
	while m.t_time<to:
		show_arrow()
		await secs(.01)
func over(what:Control):
	await glide(what.get_global_rect().get_center(),.7)
	show_arrow()
	await rest(.35)
func tap():
	click(true)
	await secs(.08)
	click(false)
func dice(v:Array):
	for i in 5:
		for j in 6:m.dice[i][j]={"v":j+1,"mod":""}
		m.cur[i]=v[i]-1
	m.refresh()
func _init():
	seed(77)
	m=load("res://main.tscn").instantiate()
	m.skip_menu=true
	m.save_path="user://test_save.json"
	root.add_child(m)
	await process_frame
	m.tut=-1
	m.menus.outside_ok=false
	m.mic.allowed=false
	m.morph.next_at=9999.
	m.cursor_grab.leave_mouse=true
	for n in [m.arc,m.hiccup,m.props,m.spiral,m.friends,m.memory,m.campaign,m.clock]:
		if n is Node:n.set_process(false)
	var top:=CanvasLayer.new()
	top.layer=120
	root.add_child(top)
	arrow.mouse_filter=Control.MOUSE_FILTER_IGNORE
	top.add_child(arrow)
	m.round_n=3
	m.coins=12
	m.charms=["middle","bookends","ladder"]
	m.start_round()
	m.dares.clear()
	m.refresh()
	point(Vector2(320,250))
	await rest(1.5)
	# a dare
	m.dares.begin("full")
	await rest(1.6)
	await over(m.dares.slip)
	await tap()
	await rest(2.6)
	dice([2,2,3,3,3])
	m.rolls=0
	m.refresh()
	await rest(1.2)
	m.target=99999
	m.do_score()
	await rest(5.)
	# the cups
	m.dares.clear()
	m.phase="shop"
	m._gen_shop()
	m.shop[-1]={"k":"b","id":"box"}
	m._build_shop()
	m.refresh()
	await rest(2.)
	m.cups.played=false
	await over(m.cups.door)
	await tap()
	if not m.cups.open:m.cups.start()
	while m.cups.phase_!="ask":
		show_arrow()
		await secs(.05)
	await rest(.6)
	await glide(Vector2(12,100)+m.cups.cups[m.cups.win].at-Vector2(0,20),.8)
	await tap()
	while m.cups.open:
		show_arrow()
		await secs(.05)
	await rest(2.)
	# the box
	m.buy(m.shop.size()-1)
	await rest(3.)
	m.next_round()
	m.dares.clear()
	await rest(1.5)
	m.box._stir()
	await rest(2.5)
	m.box._stir()
	await rest(2.)
	await over(m.box)
	click(true)
	await rest(5.6)
	click(false)
	await rest(3.5)
	# much later in the story
	m.runs=40
	m.start_round()
	m.dares.begin("eyes")
	await rest(1.6)
	await over(m.dares.slip)
	await tap()
	await secs(17.)
	await rest(1.)
	print("PASS film")
	quit()
