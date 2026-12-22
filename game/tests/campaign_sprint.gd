extends SceneTree
var m
var c
func _init():
	if not OS.get_user_data_dir().replace("\\","/").contains("/.wipe-check/core/"):
		quit(2)
		return
	call_deferred("run")

func board()->Array:
	return [m.cur.duplicate(),m.held.duplicate(),m.score,m.hands,m.rolls,m.round_n,m.coins,m.shop.duplicate(true),m.charms.duplicate(),m.phase]

func run():
	preload("res://scripts/rooms/room.gd").leave_mouse=true
	m=load("res://main.tscn").instantiate()
	m.save_path="user://test_save.json"
	m.skip_menu=true
	root.add_child(m)
	await process_frame
	m.menus.outside_ok=false
	m.mic.allowed=false
	m.tut=-1
	m.seen_shop=true
	c=m.campaign
	assert(not c.enabled and not m.hz.answers.has(c.KEY))
	m.menus.toggle_dev()
	m.menus.campaign_checks.back().button_pressed=true
	m.menus.toggle_dev()
	m.clock.focused=true
	m.bubble_lbl.visible_characters=-1
	assert(c.live() and m.clock.enabled and c.candidate()=="")
	if "rooms" in OS.get_cmdline_user_args():await rooms()
	else:
		pacing()
		for profile in [[2,4],[6,3],[26,2],[999,2]]:simulate(profile[0],profile[1])
	await preload("res://tests/finish_audio.gd").drain(m)
	quit()

func pacing():
	var d:Dictionary=c.data()
	assert(d.due>=1200 and d.due<=1800)
	c.rng.seed=39502
	var windows:=[]
	for i in 100:
		c.reserve("test")
		var seconds:float=d.due-d.seconds
		assert(seconds>=1200 and seconds<=1800)
		windows.append(seconds)
	windows.sort()
	assert(windows[99]-windows[0]>500)
	print("M039 seconds min, median, max ",[windows[0],windows[49],windows[-1]])
	var ledger:Dictionary=m.hz.answers.m013
	ledger.story=3
	ledger.gap=0.
	c.survey.blocked("roll")
	assert(d.held_story.get("photo/roll",0)==1)
	m.hz.answers.group_photo=true
	c.sync()
	c.quiet=10.
	d.seconds=d.due-1
	assert(not m.flashes.big_ok())
	c.opportunity()
	assert(c.pending=="")
	d.seconds+=1
	m.tut=0
	c.opportunity()
	m.tut=-1
	m.busy=true
	c.opportunity()
	m.busy=false
	m.bubble_lbl.visible_characters=1
	c.opportunity()
	m.bubble_lbl.visible_characters=-1
	m.menus.toggle_pause()
	c._process(.2)
	c.opportunity()
	assert(c.pending=="" and d.seconds==d.due)
	m.menus.toggle_pause()
	assert(c.safe() and not m.flashes.big_ok())
	ledger.hands=12
	m.hz.meta.append_array(["love_0","love_1"])
	m.flashes.calm=true
	c.opportunity()
	assert(c.pending=="")
	m.flashes.calm=false
	ledger.gap=2.
	c.opportunity()
	assert(c.pending=="")
	ledger.gap=0.
	c.opportunity()
	assert(c.pending=="F001" and m.meta.asking)
	m.meta._answer(1)
	assert(not d.resolved.has("F001") and d.due>d.seconds)
	m.bubble_lbl.visible_characters=-1
	m.menus.toggle_pause()
	assert(m.menus.memory_btn.visible)
	m.menus.memory_btn.pressed.emit()
	c.quiet=10.
	c.opportunity()
	assert(c.pending=="F001")
	m.meta._answer(2)
	assert(d.resolved.F001=="skipped" and not m.fears.owed("F001"))
	m.hz.meta.append("admitted")
	c.sync()
	assert(c.candidate()=="MARCO")
	m.fears.taste().set_limit("pursuit","avoid")
	assert(c.candidate()=="")
	m.phase="shop"
	assert(c.candidate()=="M008")
	m.phase="play"
	c.started("M008",m)
	var deadline:float=d.due
	m.hz=m.Horror.new()
	m._load()
	c.bind_slot()
	# JSON float round trips can change the final decimal of a sampled deadline.
	assert(absf(c.data().due-deadline)<.00001 and c.data().resolved.F001=="skipped")
	assert(c.data().log.back()[2]=="interrupted")
	m.hz.pname="DO_NOT_EXPORT"
	var form=c.survey
	assert(not form.enabled and not form.visible)
	form.enabled=true
	form.offer("MARCO")
	assert(form.visible and paused)
	form.comment.text="discard"
	var esc:=InputEventKey.new()
	esc.keycode=KEY_ESCAPE
	esc.pressed=true
	form._input(esc)
	assert(not paused and not c.data().has("feedback"))
	form.offer("F014")
	for group in form.ratings:group.get_buttons()[7].button_pressed=true
	form.comment.text="test note"
	form.close(true)
	assert(not paused and c.data().feedback[0].Fear==7)
	form.offer("F001")
	for group in form.ratings:assert(not group.get_pressed_button())
	form.close(false)
	m.menus.toggle_dev()
	for b in m.menus.dev_panel.find_children("*","Button",true,false):
		if b.text=="Export playtest report":b.pressed.emit()
	var raw:=FileAccess.get_file_as_string(c.REPORT)
	assert(JSON.parse_string(raw).major_events.size()>=100)
	assert(raw.contains("test note") and not raw.contains("discard") and raw.contains("transitions"))
	assert(not raw.contains(m.hz.pname) and JSON.parse_string(raw).started.M008==1)
	m.menus.toggle_dev()
	c.configure(false)
	assert(not m.clock.enabled and not c.live())
	print("PASS F9, protected boundaries, Later, voluntary Skip, avoid, reload, interruption and export")

func simulate(length:int,hands:int):
	var clock=preload("res://scripts/core/story_clock.gd").new()
	var a:={}
	var d:Dictionary=clock.data(a,1)
	var seen:=[]
	var attempt:=1
	clock.start(d,attempt)
	for h in range(1,301):
		var loss:=h%(length*hands)==0
		clock.score(d,not loss and h%hands==0)
		d.credit=maxf(d.credit,c.hand_floor(h))
		if loss:
			clock.loss(d)
			attempt+=1
			clock.start(d,attempt)
		for frame in 18:
			clock.active(d,.4)
			if d.relief and d.run_clears<clock.CALM_CLEARS:continue
			var event:String=clock.pending(d,a,"admitted" in seen,seen)
			match event:
				"advance":clock.advance(d,"admitted" in seen)
				"photo":a.group_photo=true
				"admit":seen.append("admitted")
				"face":
					a.rip_stage=clock.unlocked_stage(d.story,a,true,seen)
					a.wounds=int(a.get("wounds",0))+1
				"fakeend","devlog":seen.append(event)
			if event not in ["","advance"]:d.gap=clock.GAP
		if d.story>=38:
			assert(a.group_photo and seen==["admitted","fakeend","devlog"])
			print("SIM limit=",length," hands=",h," attempts=",attempt," stage=",d.story)
			return
	assert(false)

func rooms():
	var cancel:bool="cancel" in OS.get_cmdline_user_args()
	c.survey.enabled=true
	m.menus.flashes_ok=false
	m.hz.answers.merge({"door_asked":true,"group_photo":true,"fake_end":true},true)
	m.hz.meta.append_array(["admitted","fakeend","devlog"])
	c.sync()
	m.hz.meta.append_array(["love_0","love_1"])
	m.hz.answers.m013.hands=12
	for id in c.ROUTES:
		c.quiet=10.
		m.phase="shop" if id=="M008" else "play"
		if m.phase=="shop":m._gen_shop()
		m.clock.focused=true
		m.bubble_lbl.visible_characters=-1
		var before:=board()
		c.manual=true
		c.opportunity()
		assert(c.pending==id)
		m.meta._answer(0)
		assert(c.current==id)
		var room=c.scene_node
		while not room.visible:await process_frame
		for i in 12:await process_frame
		assert(room._walk_motion()==0.)
		if id=="M008":assert(room.reduced)
		if id=="F014":assert(room.still_mode)
		if id=="F095":assert(room.soft)
		m.clock.focused=true
		var key:=InputEventKey.new()
		key.keycode=KEY_ESCAPE
		key.pressed=true
		room._input(key)
		await process_frame
		assert(room.sequence.held if id=="M008" else room.room_paused)
		var frozen:float=c.data().spent.get(id,0.)
		assert(frozen>0)
		for i in 4:await process_frame
		assert(frozen==c.data().spent.get(id,0.))
		if cancel:
			if id=="M008":
				for b in room.sequence.panel.find_children("*","Button",true,false):
					if b.text=="Leave encounter":b.pressed.emit()
			else:
				key.keycode=KEY_L
				room._input(key)
		else:
			room._input(key)
			await process_frame
			room.leave(true)
		for i in 180:
			await process_frame
			if not is_instance_valid(room):break
		assert(c.current=="")
		assert(c.survey.visible==(not cancel))
		if not cancel:c.survey.close(false)
		if cancel:
			assert(not c.data().resolved.has(id) and c.candidate()==id)
			c.quiet=10.
			m.clock.focused=true
			m.bubble_lbl.visible_characters=-1
			c.manual=true
			c.opportunity()
			assert(c.pending==id)
			m.meta._answer(2)
		assert(c.data().resolved.get(id)==("skipped" if cancel else "completed"))
		assert(before==board())
		print("PASS ",id," pause, timed return and board")
		m.fears.abort()
	m.hz=m.Horror.new()
	m._load()
	c.bind_slot()
	assert(c.data().resolved.size()==5)
	assert(m.hz.meta.has("devlog") and m.hz.meta.has("admitted"))
	print("PASS five outcomes after reload")
