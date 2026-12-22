extends SceneTree
## Use only under a disposable .wipe-check profile.
var m
var failed:=0
var mode:String
func check(ok:bool,id:String):
	if not ok:
		push_error("FAIL "+id)
		failed+=1

func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	mode=OS.get_cmdline_user_args()[0]
	call_deferred("run")

func board()->Array:
	return [m.cur.duplicate(),m.held.duplicate(),m.score,m.hands,m.rolls,m.round_n,m.coins,m.shop.duplicate(true),m.charms.duplicate()]

func run():
	m=load("res://main.tscn").instantiate()
	m.save_path="user://test_save.json"
	m.skip_menu=true
	root.add_child(m)
	await process_frame
	m.menus.outside_ok=false
	m.mic.allowed=false
	m.tut=-1
	m.seen_shop=true
	check(not m.clock.enabled and not m.clock.marco and not m.clock.dive and not m.builds.enabled,"defaults")
	match mode:
		"play":await progression()
		"calm":await calm()
		"fx":await effects()
		"shop":await shop()
		"entry":await entry()
		"later":await later()
		_:check(false,"mode")
	print("CORE ",mode," failures ",failed)
	await preload("res://tests/finish_audio.gd").drain(m)
	quit(int(failed>0))

func progression():
	m.runs=2
	m.hz.answers={"played":2,"losses":1,"story":.75}
	m.round_n=26
	check(m.arc_stage()==2 and not m.morph.due(),"old Run 2 Round 26")
	m._save()
	m._load()
	m.clock.focused=true
	var control:CheckButton
	for option in m.menus.dev_panel.find_children("*","CheckButton",true,false):
		if option.text=="Story clock":control=option
	check(is_instance_valid(control) and not control.button_pressed,"F9 clock control")
	if not is_instance_valid(control):return
	control.button_pressed=true
	var d:Dictionary=m.hz.answers.m013
	check(d.story==3 and m.played_runs()==2,"migrate")
	for k in 25:m.clock.score(d,true)
	m.flashes.quiet_until=1e12
	var start:=float(d.seconds)
	m.menus.pause_panel.show()
	m.clock.tick(m,.2)
	m.menus.pause_panel.hide()
	m.clock.focused=false
	m.clock.tick(m,.2)
	m.clock.focused=true
	m.clock.tick(m,8.)
	check(d.seconds==start,"pause focus suspend")
	m.busy=true
	for n in 110:m.clock.tick(m,.25)
	check(d.seconds>=start+27. and not m.hz.answers.has("group_photo"),"roll time counts but cannot launch a scene")
	m.busy=false
	m.cur=[0,1,2,3,4]
	m.held=[false,true,false,true,false]
	m.hz.answers.rip_stage=5 # legacy first change interrupted before application
	m.refresh()
	var snapshot:=board()
	for i in 7200:
		m.clock.focused=true
		await process_frame
		if m.morph.wounds()==1 and not m.morph.busy:break
	print("Run 2/26 ",d," photo ",m.hz.answers.get("group_photo",false)," admitted ",m.hz.meta.has("admitted")," face ",m.morph.wounds())
	check(m.hz.answers.get("group_photo",false) and m.hz.meta.has("admitted"),"prerequisites")
	check(m.morph.wounds()==1 and m.hz.answers.rip_stage==5,"essential change")
	check(snapshot==board(),"story interrupted hand")
	m._save()
	m._load()
	check(m.morph.wounds()==1 and m.hz.answers.m013.story==d.story and not m.morph.due(),"resume once")
	var before:=float(m.hz.answers.m013.credit)
	m._end_run("Test","%d %d")
	m._end_run("Test","%d %d")
	check(is_equal_approx(float(m.hz.answers.m013.credit),before+m.clock.LOSS),"exactly one loss")
	control.button_pressed=false
	check(m.srun()==m.legacy_story(),"legacy clock")
	control.button_pressed=true
	check(m.clock.enabled and is_equal_approx(float(m.hz.answers.m013.credit),before+m.clock.LOSS),"toggle preserves credit")

func calm():
	m.hz.answers.played=4
	m.menus._experiment(true,"enabled")
	m.clock.focused=true
	var d:Dictionary=m.hz.answers.m013
	d.story=3
	for i in 11:m.clock.score(d,true)
	for n in 100:m.clock.tick(m,.25)
	check(m.flashes.calm and not m.arc.busy and not m.hz.answers.has("group_photo"),"calm at 11 clears")
	m.clock.score(d,true)
	m.clock.tick(m,.25)
	check(not m.flashes.calm and d.gap==m.clock.GAP and not m.arc.busy,"end calm with breathing room")
	for n in 55:m.clock.tick(m,.25)
	check(m.arc.busy or m.hz.answers.get("group_photo",false),"discovery resumes")
	for i in 1500:
		if not m.arc.busy:break
		await process_frame

func later():
	m.clock.focused=true
	m.hz.meta.append("admitted")
	m.hz.answers.merge({"group_photo":true,"rip_stage":5,"wounds":1,"sewn":1},true)
	m.menus._experiment(true,"enabled")
	var d:Dictionary=m.hz.answers.m013
	d.story=15
	d.credit=15
	for i in 3600:
		if m.hz.meta.has("fakeend"):break
		m.endings._go=true
		await process_frame
	check(m.hz.meta.has("fakeend") and m.hz.answers.get("fake_end",false),"credits return")
	m.hz.answers.rip_stage=7
	d.story=28
	d.credit=28
	for i in 1400:
		if m.meta.archive_visible():break
		await process_frame
	check(m.meta.archive_visible() and m.hz.meta.has("devlog"),"Maker archive")
	m.meta._close_console()
	m._load()
	check(m.hz.meta.has("fakeend") and m.hz.meta.has("devlog"),"later checkpoint reload")

func effects():
	m.cur=[0,1,2,3,4]
	m.held=[true,false,true,false,true]
	m.refresh()
	var before:=board()
	for reduced in [false,true]:
		m.menus.flashes_ok=not reduced
		for id in m.spiral.KINDS:
			print("FX ",id," reduced ",reduced)
			m.say(("Reduced" if reduced else "Standard")+" / "+id.capitalize(),"normal")
			m.bubble_lbl.visible_characters=-1
			await create_timer(.55).timeout
			m.spiral.signal_change(id)
			check(m.spiral.glitch_rect.visible and (not reduced or m.spiral.glitch_amt==0),"distortion")
			await create_timer(.61).timeout
			check(not m.spiral.glitch_rect.visible and board()==before and m.sfx.change_gain==1.,"effect state "+id)
	m.spiral.signal_change("face")
	m.menus.pause_panel.show()
	await process_frame
	await process_frame
	check(not m.spiral.glitch_rect.visible,"cancel on pause")
	m.menus.pause_panel.hide()
	m.phase="shop"
	m.spiral.signal_change("stage")
	check(not m.spiral.glitch_rect.visible,"shop safe")

func shop():
	m.menus._experiment(true,"builds")
	m.phase="shop"
	m.coins=40
	m._gen_shop()
	for price in [2,3,4,6,8,10]:
		var before:int=m.coins
		check(m.reroll_button.text=="Reroll %d"%price,"label")
		m.reroll_shop()
		check(m.coins==before-price,"charge")
	var snap:=board()
	m.reroll_shop()
	check(board()==snap and m.builds.refreshes==6,"insufficient coins")
	m.coins=100
	m.pending="plus"
	m.reroll_shop()
	check(m.coins==100 and m.builds.refreshes==6,"sticker")
	m.pending=""
	m.next_round()
	m.cur=[0,0,1,2,4]
	m.charms=["recipe","receipt","carry"]
	m.rolls=1
	m.target=1
	var prediction:int=m._evaluate(m._cur_faces()).total
	m.do_score()
	check(m.score==prediction and m.builds.spent==0 and m.builds.cost()==2,"preview and reset")
	m.next_round()
	check(m.rolls==4,"carry once")
	m.new_hand()
	check(m.rolls==3,"carry expires")
	for card in m.builds.CARDS:
		check(m._item({"k":"c","id":card.id}).n==card.n and m.sell_price(card.id)>0,"catalog "+card.id)
	await create_timer(.6).timeout

func send_key(code:Key):
	var ev:=InputEventKey.new()
	ev.keycode=code
	ev.pressed=true
	root.push_input(ev,true)
	ev.pressed=false
	root.push_input(ev,true)

func return_from_room(room,result:bool):
	room.leave(result)
	for frame in 150:
		await process_frame
		if not is_instance_valid(room):return
	check(false,"return transition stalled")

func entry():
	m.round_n=12
	m.phase="shop"
	m._gen_shop()
	m.hz.answers.water_break_seen=true
	m.hz.meta.append("admitted")
	m.hz.answers.group_photo=true
	var before:=board()
	m._dive_shop(3.)
	check(not is_instance_valid(m.dive_room),"natural dive off")
	m.menus._experiment(true,"dive")
	check(not m.clock.marco,"independent")
	m.pending="plus"
	m._dive_shop(3.)
	check(not is_instance_valid(m.dive_room),"sticker protects shop")
	m.pending=""
	m._dive_shop(3.)
	for i in 12:await process_frame
	var room=m.dive_room
	check(is_instance_valid(room) and room.entry=="Shop","shop connection")
	if not is_instance_valid(room):return
	if "sequence" in room:
		send_key(KEY_ESCAPE)
		await process_frame
		check(room.sequence.held and room.exiting<0,"cinematic Escape")
		send_key(KEY_ENTER)
		await process_frame
		check(room.sequence.held and room.exiting<0,"paused Enter")
		send_key(KEY_ESCAPE)
		await process_frame
		check(not room.sequence.held,"cinematic resume")
	await return_from_room(room,false)
	check(board()==before and not m.hz.answers.has("m008_complete"),"cancel")
	m.dive_seen=false
	m._dive_shop(3.)
	for i in 12:await process_frame
	await return_from_room(m.dive_room,true)
	m._load()
	check(board()==before and m.hz.answers.get("m008_complete",false),"completion signal and persistence")
	m.phase="play"
	m.offer.hands=[false,false]
	check(not m.offer.due(),"Marco off")
	m.menus._experiment(true,"marco")
	check(m.offer.due(),"Marco on")
	m.round_n=10
	check(not m.offer.due(),"workshop reserved")
	m.round_n=12
	m.fears.taste().set_limit("pursuit","avoid")
	check(not m.offer.due(),"avoid")
